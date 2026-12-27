import 'dart:convert';
import 'dart:io';

import '../lib/models.dart';
import '../lib/store.dart';

/// Pure-Dart HTTP server for Commute IQ (Axiom).
/// - Exposes the full REST API under /api/*
/// - Serves the compiled Flutter Web app from ../frontend/build/web
/// - Persists all changes locally in data/commute_iq_db.json
/// - Uses PORT env var for easy cloud hosting (Render, Railway, Fly.io, etc.)
Future<void> main(List<String> args) async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final host = Platform.environment['HOST'] ?? '0.0.0.0';

  final scriptDir = File.fromUri(Platform.script).parent.parent;
  final dbFilePath = Platform.environment['DB_FILE'] ??
      '${scriptDir.path}${Platform.pathSeparator}data${Platform.pathSeparator}commute_iq_db.json';
  final dbFile = File(dbFilePath);

  final envWebDir = Platform.environment['WEB_DIR'];
  final webCandidates = [
    if (envWebDir != null && envWebDir.isNotEmpty) envWebDir,
    '${Directory.current.path}${Platform.pathSeparator}frontend${Platform.pathSeparator}build${Platform.pathSeparator}web',
    '${scriptDir.parent.path}${Platform.pathSeparator}frontend${Platform.pathSeparator}build${Platform.pathSeparator}web',
    '${File.fromUri(Platform.script).parent.path}${Platform.pathSeparator}..${Platform.pathSeparator}frontend${Platform.pathSeparator}build${Platform.pathSeparator}web',
  ];
  Directory webDir = Directory(webCandidates.first);
  for (final candidate in webCandidates) {
    final d = Directory(candidate);
    if (d.existsSync()) {
      webDir = d;
      break;
    }
  }

  final store = CommuteStore(dbFile: dbFile)..loadOrSeed();

  final server = await HttpServer.bind(host, port);
  final displayHost = host == '0.0.0.0' ? 'localhost' : host;
  stdout.writeln('COMMUTE IQ Dart backend running on http://$displayHost:$port');
  stdout.writeln('REST API base: http://$displayHost:$port/api');
  stdout.writeln('Database file: ${dbFile.path}');
  stdout.writeln(
    webDir.existsSync()
        ? 'Serving Flutter web app from: ${webDir.path}'
        : 'Flutter web build not found yet at ${webDir.path} (run: flutter build web)',
  );

  await for (final request in server) {
    _addCors(request.response);
    if (request.method == 'OPTIONS') {
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
      continue;
    }

    try {
      final path = request.uri.path;
      if (path.startsWith('/api/')) {
        await _handleApi(request, store);
      } else {
        await _handleStatic(request, webDir);
      }
    } on CommuteApiException catch (e) {
      await _sendJson(request.response, {'error': e.message, 'code': e.code}, statusCode: e.statusCode);
    } catch (e, st) {
      stderr.writeln('Unhandled error: $e\n$st');
      await _sendJson(
        request.response,
        {'error': e.toString(), 'code': 'INTERNAL_ERROR'},
        statusCode: HttpStatus.internalServerError,
      );
    }
  }
}

void _addCors(HttpResponse res) {
  res.headers.set('Access-Control-Allow-Origin', '*');
  res.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.headers.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

Future<Map<String, dynamic>> _readJsonBody(HttpRequest req) async {
  final raw = await utf8.decoder.bind(req).join();
  if (raw.trim().isEmpty) return {};
  return jsonDecode(raw) as Map<String, dynamic>;
}

Future<void> _sendJson(
  HttpResponse res,
  Object data, {
  int statusCode = HttpStatus.ok,
}) async {
  res.statusCode = statusCode;
  res.headers.contentType = ContentType.json;
  res.write(jsonEncode(data));
  await res.close();
}

Future<void> _handleApi(HttpRequest req, CommuteStore store) async {
  final path = req.uri.path;
  final method = req.method;
  final q = req.uri.queryParameters;

  if (method == 'GET' && path == '/api/health') {
    await _sendJson(req.response, {
      'status': 'ok',
      'service': 'commute-iq-dart-backend',
      'timestamp': DateTime.now().toUtc().toIso8601String(),
    });
    return;
  }

  if (method == 'POST' && path == '/api/seed') {
    store.save();
    await _sendJson(req.response, {'ok': true});
    return;
  }

  if (method == 'POST' && path == '/api/reset') {
    store.resetToSeed();
    await _sendJson(req.response, {'ok': true});
    return;
  }

  if (method == 'GET' && path == '/api/campuses') {
    await _sendJson(req.response, store.campuses.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/profiles') {
    await _sendJson(req.response, store.profiles.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/campus-stops') {
    final campusId = int.parse(q['campusId']!);
    final list = store.campusStops.where((s) => s.campusId == campusId).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    await _sendJson(req.response, list.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/nearby-pairs') {
    final campusId = int.parse(q['campusId']!);
    final list = store.nearbyStopPairs.where((s) => s.campusId == campusId).toList();
    await _sendJson(req.response, list.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/rides/campus') {
    final campusId = int.parse(q['campusId']!);
    await _sendJson(req.response, store.hydrateRides(campusId: campusId).map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/rides/driver') {
    final driverProfileId = int.parse(q['driverProfileId']!);
    await _sendJson(req.response, store.hydrateRides(driverProfileId: driverProfileId).map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'POST' && path == '/api/rides/offer') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.offerRide(body).toJson(), statusCode: HttpStatus.created);
    return;
  }

  if (method == 'POST' && path == '/api/rides/find') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.findRides(RideSearchQuery.fromJson(body)));
    return;
  }

  if (method == 'POST' && path == '/api/rides/make-my-match') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.makeMyMatch(RideSearchQuery.fromJson(body)));
    return;
  }

  if (method == 'GET' && path == '/api/requests/rider') {
    final riderProfileId = int.parse(q['riderProfileId']!);
    final list = store.rideRequests.where((r) => r.riderProfileId == riderProfileId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await _sendJson(req.response, list.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/requests/driver') {
    final driverProfileId = int.parse(q['driverProfileId']!);
    final list = store.rideRequests.where((r) => r.driverProfileId == driverProfileId).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    await _sendJson(req.response, list.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'POST' && path == '/api/requests/create') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.createRideRequest(body).toJson(), statusCode: HttpStatus.created);
    return;
  }

  if (method == 'POST' && path == '/api/requests/respond') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.respondToRideRequest(body).toJson());
    return;
  }

  if (method == 'POST' && path == '/api/requests/complete') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.markRideCompleted(body).toJson());
    return;
  }

  if (method == 'POST' && path == '/api/planner') {
    final body = await _readJsonBody(req);
    final entries = store.getWeeklyPlanner(body);
    await _sendJson(req.response, entries.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/saved-requests') {
    final riderProfileId = int.parse(q['riderProfileId']!);
    final list = store.savedRequests.where((r) => r.riderProfileId == riderProfileId).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    await _sendJson(req.response, list.map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'POST' && path == '/api/saved-requests') {
    final body = await _readJsonBody(req);
    await _sendJson(req.response, store.saveUnmatchedRequest(body).toJson(), statusCode: HttpStatus.created);
    return;
  }

  if (method == 'GET' && path == '/api/area-demand') {
    final campusId = int.parse(q['campusId']!);
    await _sendJson(req.response, store.getAreaDemandSummary(campusId).map((e) => e.toJson()).toList());
    return;
  }

  if (method == 'GET' && path == '/api/rewards') {
    final profileId = int.parse(q['profileId']!);
    await _sendJson(req.response, store.getStreakAndRewards(profileId).toJson());
    return;
  }

  await _sendJson(
    req.response,
    {'error': 'Endpoint not found: $method $path', 'code': 'NOT_FOUND'},
    statusCode: HttpStatus.notFound,
  );
}

Future<void> _handleStatic(HttpRequest req, Directory webDir) async {
  if (!webDir.existsSync()) {
    req.response.statusCode = HttpStatus.ok;
    req.response.headers.contentType = ContentType.html;
    req.response.write(
      '<html><body style="font-family:sans-serif;padding:40px">'
      '<h2>COMMUTE IQ Dart backend is running!</h2>'
      '<p>API is live at <a href="/api/health">/api/health</a>.</p>'
      '<p>Build the Flutter frontend with <code>flutter build web</code> inside <code>frontend/</code>.</p>'
      '</body></html>',
    );
    await req.response.close();
    return;
  }

  var relPath = req.uri.path == '/' ? 'index.html' : req.uri.path.replaceFirst(RegExp(r'^/+'), '');
  if (relPath.contains('..')) {
    req.response.statusCode = HttpStatus.forbidden;
    await req.response.close();
    return;
  }

  var file = File('${webDir.path}${Platform.pathSeparator}${relPath.replaceAll('/', Platform.pathSeparator)}');
  if (!file.existsSync() || FileSystemEntity.isDirectorySync(file.path)) {
    file = File('${webDir.path}${Platform.pathSeparator}index.html');
  }

  req.response.headers.contentType = _contentTypeFor(file.path);
  req.response.statusCode = HttpStatus.ok;
  await file.openRead().pipe(req.response);
}

ContentType _contentTypeFor(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.html')) return ContentType.html;
  if (lower.endsWith('.js') || lower.endsWith('.mjs')) return ContentType('application', 'javascript', charset: 'utf-8');
  if (lower.endsWith('.css')) return ContentType('text', 'css', charset: 'utf-8');
  if (lower.endsWith('.json')) return ContentType.json;
  if (lower.endsWith('.svg')) return ContentType('image', 'svg+xml');
  if (lower.endsWith('.png')) return ContentType('image', 'png');
  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return ContentType('image', 'jpeg');
  if (lower.endsWith('.ico')) return ContentType('image', 'x-icon');
  if (lower.endsWith('.wasm')) return ContentType('application', 'wasm');
  if (lower.endsWith('.ttf')) return ContentType('font', 'ttf');
  if (lower.endsWith('.otf')) return ContentType('font', 'otf');
  if (lower.endsWith('.woff2')) return ContentType('font', 'woff2');
  return ContentType.binary;
}
