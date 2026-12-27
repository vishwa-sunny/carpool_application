import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/api_models.dart';

/// Pure HTTP client talking to the Commute IQ Dart backend (`/api/*`).
///
/// Automatically picks the right base URL:
/// - `--dart-define=API_BASE_URL=https://your-host.com/api` overrides everything.
/// - On web served by the Dart backend itself (e.g. http://localhost:8080 or cloud),
///   uses same-origin `/api` automatically!
/// - When running on a separate Flutter dev port or mobile/desktop, defaults to
///   `http://localhost:8080/api`.
class CommuteApiClient {
  CommuteApiClient({String? baseUrl}) : baseUrl = baseUrl ?? _resolveBaseUrl();

  final String baseUrl;

  static String _resolveBaseUrl() {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl.replaceAll(RegExp(r'/+$'), '');
    if (kIsWeb) {
      final base = Uri.base;
      // Same-origin when served directly by the Dart backend (port 8080 or production)
      if (base.scheme.startsWith('http') && base.port == 8080) {
        return '${base.origin}/api';
      }
      if (base.scheme.startsWith('https')) {
        return '${base.origin}/api';
      }
    }
    return 'http://localhost:8080/api';
  }

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$baseUrl$path').replace(queryParameters: query);

  Future<dynamic> _get(String path, [Map<String, String>? query]) async {
    final res = await http.get(_uri(path, query));
    return _decode(res);
  }

  Future<dynamic> _post(String path, Map<String, dynamic> body) async {
    final res = await http.post(
      _uri(path),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decode(res);
  }

  dynamic _decode(http.Response res) {
    final decoded = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return decoded;
    if (decoded is Map<String, dynamic> && decoded['error'] != null) {
      throw CommuteException(
        message: decoded['error'].toString(),
        code: decoded['code']?.toString() ?? 'HTTP_${res.statusCode}',
      );
    }
    throw CommuteException(
      message: 'Server returned HTTP ${res.statusCode}',
      code: 'HTTP_${res.statusCode}',
    );
  }

  Future<void> ensureDemoSeeded() async => _post('/seed', {});
  Future<void> resetDemoData() async => _post('/reset', {});

  Future<List<Campus>> getCampuses() async {
    final list = await _get('/campuses') as List;
    return list.map((e) => Campus.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<DemoProfile>> getDemoProfiles() async {
    final list = await _get('/profiles') as List;
    return list.map((e) => DemoProfile.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<CampusStop>> getCampusStops(int campusId) async {
    final list = await _get('/campus-stops', {'campusId': '$campusId'}) as List;
    return list.map((e) => CampusStop.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<NearbyStopPair>> getNearbyStopPairs(int campusId) async {
    final list = await _get('/nearby-pairs', {'campusId': '$campusId'}) as List;
    return list.map((e) => NearbyStopPair.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<RideWithStops>> getRidesForCampus(int campusId) async {
    final list = await _get('/rides/campus', {'campusId': '$campusId'}) as List;
    return list.map((e) => RideWithStops.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<RideWithStops>> getRidesForDriver(int driverProfileId) async {
    final list = await _get('/rides/driver', {'driverProfileId': '$driverProfileId'}) as List;
    return list.map((e) => RideWithStops.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<RideWithStops> offerRide(OfferRideInput input) async {
    final map = await _post('/rides/offer', input.toJson()) as Map<String, dynamic>;
    return RideWithStops.fromJson(map);
  }

  Future<RideSearchResponse> findRides(RideSearchQuery query) async {
    final map = await _post('/rides/find', query.toJson()) as Map<String, dynamic>;
    return RideSearchResponse.fromJson(map);
  }

  Future<MakeMyMatchResponse> makeMyMatch(RideSearchQuery query) async {
    final map = await _post('/rides/make-my-match', query.toJson()) as Map<String, dynamic>;
    return MakeMyMatchResponse.fromJson(map);
  }

  Future<List<RideRequest>> getRiderRequests(int riderProfileId) async {
    final list = await _get('/requests/rider', {'riderProfileId': '$riderProfileId'}) as List;
    return list.map((e) => RideRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<RideRequest>> getDriverIncomingRequests(int driverProfileId) async {
    final list = await _get('/requests/driver', {'driverProfileId': '$driverProfileId'}) as List;
    return list.map((e) => RideRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<RideRequest> createRideRequest({
    required int rideId,
    required int riderProfileId,
    required String pickupStop,
    required String dropStop,
    required String travelDay,
    bool isAlternative = false,
    String? alternativeNote,
  }) async {
    final map = await _post('/requests/create', {
      'rideId': rideId,
      'riderProfileId': riderProfileId,
      'pickupStop': pickupStop,
      'dropStop': dropStop,
      'travelDay': travelDay,
      'isAlternative': isAlternative,
      'alternativeNote': alternativeNote,
    }) as Map<String, dynamic>;
    return RideRequest.fromJson(map);
  }

  Future<RideRequest> respondToRideRequest({
    required int requestId,
    required int driverProfileId,
    required bool accept,
  }) async {
    final map = await _post('/requests/respond', {
      'requestId': requestId,
      'driverProfileId': driverProfileId,
      'accept': accept,
    }) as Map<String, dynamic>;
    return RideRequest.fromJson(map);
  }

  Future<RideRequest> markRideCompleted({
    required int requestId,
    required int profileId,
  }) async {
    final map = await _post('/requests/complete', {
      'requestId': requestId,
      'profileId': profileId,
    }) as Map<String, dynamic>;
    return RideRequest.fromJson(map);
  }

  Future<List<PlannerDayEntry>> getWeeklyPlanner({
    required int riderProfileId,
    required int campusId,
    required String pickupStop,
    required String dropStop,
    required int preferredStartMinutes,
    required int preferredEndMinutes,
    required RideType rideType,
    required List<String> selectedDays,
  }) async {
    final list = await _post('/planner', {
      'riderProfileId': riderProfileId,
      'campusId': campusId,
      'pickupStop': pickupStop,
      'dropStop': dropStop,
      'preferredStartMinutes': preferredStartMinutes,
      'preferredEndMinutes': preferredEndMinutes,
      'rideType': rideType.name,
      'selectedDays': selectedDays,
    }) as List;
    return list.map((e) => PlannerDayEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SavedUnmatchedRequest> saveUnmatchedRequest({
    required int riderProfileId,
    required int campusId,
    required String pickupArea,
    required String dropStop,
    required int preferredStartMinutes,
    required int preferredEndMinutes,
    required RideType rideType,
    required List<String> travelDays,
  }) async {
    final map = await _post('/saved-requests', {
      'riderProfileId': riderProfileId,
      'campusId': campusId,
      'pickupArea': pickupArea,
      'dropStop': dropStop,
      'preferredStartMinutes': preferredStartMinutes,
      'preferredEndMinutes': preferredEndMinutes,
      'rideType': rideType.name,
      'travelDays': travelDays,
    }) as Map<String, dynamic>;
    return SavedUnmatchedRequest.fromJson(map);
  }

  Future<List<SavedUnmatchedRequest>> getSavedRequestsForRider(int riderProfileId) async {
    final list = await _get('/saved-requests', {'riderProfileId': '$riderProfileId'}) as List;
    return list.map((e) => SavedUnmatchedRequest.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<AreaDemandSummary>> getAreaDemandSummary(int campusId) async {
    final list = await _get('/area-demand', {'campusId': '$campusId'}) as List;
    return list.map((e) => AreaDemandSummary.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<StreakRewardSummary> getStreakAndRewards(int profileId) async {
    final map = await _get('/rewards', {'profileId': '$profileId'}) as Map<String, dynamic>;
    return StreakRewardSummary.fromJson(map);
  }
}
