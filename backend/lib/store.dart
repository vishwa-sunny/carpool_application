import 'dart:convert';
import 'dart:io';

import 'commute_time.dart';
import 'matching_engine.dart';
import 'models.dart';

/// Pure-Dart JSON-file-backed store for Commute IQ.
/// Replaces the Docker/PostgreSQL dependency so the Dart backend runs anywhere.
class CommuteStore {
  CommuteStore({required this.dbFile});

  final File dbFile;

  int _nextRideId = 1;
  int _nextStopId = 1;
  int _nextRequestId = 1;
  int _nextLedgerId = 1;
  int _nextSavedId = 1;

  List<Campus> campuses = [];
  List<CampusStop> campusStops = [];
  List<NearbyStopPair> nearbyStopPairs = [];
  List<DemoProfile> profiles = [];
  List<Ride> rides = [];
  List<RideStop> rideStops = [];
  List<RideRequest> rideRequests = [];
  List<RewardLedgerEntry> rewardLedger = [];
  List<SavedUnmatchedRequest> savedRequests = [];

  void loadOrSeed() {
    if (dbFile.existsSync()) {
      try {
        final raw = jsonDecode(dbFile.readAsStringSync()) as Map<String, dynamic>;
        _nextRideId = raw['nextRideId'] as int;
        _nextStopId = raw['nextStopId'] as int;
        _nextRequestId = raw['nextRequestId'] as int;
        _nextLedgerId = raw['nextLedgerId'] as int;
        _nextSavedId = raw['nextSavedId'] as int;
        campuses = (raw['campuses'] as List)
            .map((e) => Campus.fromJson(e as Map<String, dynamic>))
            .toList();
        campusStops = (raw['campusStops'] as List)
            .map((e) => CampusStop.fromJson(e as Map<String, dynamic>))
            .toList();
        nearbyStopPairs = (raw['nearbyStopPairs'] as List)
            .map((e) => NearbyStopPair.fromJson(e as Map<String, dynamic>))
            .toList();
        profiles = (raw['profiles'] as List)
            .map((e) => DemoProfile.fromJson(e as Map<String, dynamic>))
            .toList();
        rides = (raw['rides'] as List)
            .map((e) => Ride.fromJson(e as Map<String, dynamic>))
            .toList();
        rideStops = (raw['rideStops'] as List)
            .map((e) => RideStop.fromJson(e as Map<String, dynamic>))
            .toList();
        rideRequests = (raw['rideRequests'] as List)
            .map((e) => RideRequest.fromJson(e as Map<String, dynamic>))
            .toList();
        rewardLedger = (raw['rewardLedger'] as List)
            .map((e) => RewardLedgerEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        savedRequests = (raw['savedRequests'] as List)
            .map((e) => SavedUnmatchedRequest.fromJson(e as Map<String, dynamic>))
            .toList();
        return;
      } catch (_) {
        // Corrupt file -> reseed cleanly
      }
    }
    resetToSeed();
  }

  void save() {
    if (!dbFile.parent.existsSync()) {
      dbFile.parent.createSync(recursive: true);
    }
    final payload = {
      'nextRideId': _nextRideId,
      'nextStopId': _nextStopId,
      'nextRequestId': _nextRequestId,
      'nextLedgerId': _nextLedgerId,
      'nextSavedId': _nextSavedId,
      'campuses': campuses.map((e) => e.toJson()).toList(),
      'campusStops': campusStops.map((e) => e.toJson()).toList(),
      'nearbyStopPairs': nearbyStopPairs.map((e) => e.toJson()).toList(),
      'profiles': profiles.map((e) => e.toJson()).toList(),
      'rides': rides.map((e) => e.toJson()).toList(),
      'rideStops': rideStops.map((e) => e.toJson()).toList(),
      'rideRequests': rideRequests.map((e) => e.toJson()).toList(),
      'rewardLedger': rewardLedger.map((e) => e.toJson()).toList(),
      'savedRequests': savedRequests.map((e) => e.toJson()).toList(),
    };
    dbFile.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(payload));
  }

  void resetToSeed() {
    final yesterdayIso = CommuteTime.daysAgoIstDateString(1);
    final yesterdayTs = DateTime.now().toUtc().subtract(const Duration(days: 1));

    campuses = [
      Campus(
        id: 1,
        code: 'demo-college',
        name: 'Demo College',
        city: 'Hyderabad (Demo Corridor)',
      ),
      Campus(
        id: 2,
        code: 'horizon-tech',
        name: 'Horizon Tech Campus',
        city: 'Hyderabad (Demo Corridor)',
      ),
    ];

    campusStops = [
      CampusStop(id: 1, campusId: 1, stopName: 'Medchal', areaGroup: 'Medchal', sortOrder: 0),
      CampusStop(id: 2, campusId: 1, stopName: 'Kompally', areaGroup: 'Kompally', sortOrder: 1),
      CampusStop(id: 3, campusId: 1, stopName: 'Suchitra', areaGroup: 'Suchitra / Alwal', sortOrder: 2),
      CampusStop(id: 4, campusId: 1, stopName: 'Alwal Cross', areaGroup: 'Suchitra / Alwal', sortOrder: 3),
      CampusStop(id: 5, campusId: 1, stopName: 'Bowenpally', areaGroup: 'Bowenpally', sortOrder: 4),
      CampusStop(id: 6, campusId: 1, stopName: 'Demo College', areaGroup: 'Campus', sortOrder: 5),
      CampusStop(id: 7, campusId: 2, stopName: 'Gachibowli', areaGroup: 'Gachibowli', sortOrder: 0),
      CampusStop(id: 8, campusId: 2, stopName: 'Madhapur', areaGroup: 'Madhapur', sortOrder: 1),
      CampusStop(id: 9, campusId: 2, stopName: 'Hitech City', areaGroup: 'Hitech City', sortOrder: 2),
      CampusStop(id: 10, campusId: 2, stopName: 'Horizon Tech Campus', areaGroup: 'Campus', sortOrder: 3),
    ];

    nearbyStopPairs = [
      NearbyStopPair(
        id: 1,
        campusId: 1,
        stopName: 'Suchitra',
        nearbyStopName: 'Alwal Cross',
        note: 'Nearby sample stop in the same corridor (illustrative data only).',
      ),
    ];

    profiles = [
      DemoProfile(
        id: 1,
        demoKey: 'driver-meghana',
        displayName: 'Meghana',
        roleMode: UserRoleMode.driver,
        campusId: 1,
        campusName: 'Demo College',
        departmentLabel: 'CSE • Demo Driver',
        vehiclePreference: RideType.car,
        avatarInitials: 'MG',
        accentHex: '#14B8A6',
        bioNote: 'Demo driver commuting Mon, Wed, Fri from Medchal corridor.',
      ),
      DemoProfile(
        id: 2,
        demoKey: 'rider-ananya',
        displayName: 'Ananya',
        roleMode: UserRoleMode.rider,
        campusId: 1,
        campusName: 'Demo College',
        departmentLabel: 'ECE • Demo Rider',
        vehiclePreference: RideType.car,
        avatarInitials: 'AN',
        accentHex: '#F59E0B',
        bioNote: 'Demo rider looking for Kompally to Demo College carpools.',
      ),
      DemoProfile(
        id: 3,
        demoKey: 'driver-vikram',
        displayName: 'Vikram',
        roleMode: UserRoleMode.driver,
        campusId: 1,
        campusName: 'Demo College',
        departmentLabel: 'ME • Demo Driver',
        vehiclePreference: RideType.bike,
        avatarInitials: 'VK',
        accentHex: '#38BDF8',
        bioNote: 'Demo bike commuter riding Mon, Wed, Fri via Bowenpally.',
      ),
      DemoProfile(
        id: 4,
        demoKey: 'driver-arjun',
        displayName: 'Arjun',
        roleMode: UserRoleMode.driver,
        campusId: 1,
        campusName: 'Demo College',
        departmentLabel: 'IT • Demo Driver',
        vehiclePreference: RideType.car,
        avatarInitials: 'AR',
        accentHex: '#818CF8',
        bioNote: 'Demo driver covering flexible morning times and Alwal Cross.',
      ),
      DemoProfile(
        id: 5,
        demoKey: 'rider-kavya',
        displayName: 'Kavya',
        roleMode: UserRoleMode.rider,
        campusId: 1,
        campusName: 'Demo College',
        departmentLabel: 'CSE • Demo Rider',
        vehiclePreference: RideType.car,
        avatarInitials: 'KV',
        accentHex: '#FB7185',
        bioNote: 'Demo rider commuting on Thursday and Friday.',
      ),
      DemoProfile(
        id: 6,
        demoKey: 'driver-rohan',
        displayName: 'Rohan',
        roleMode: UserRoleMode.driver,
        campusId: 2,
        campusName: 'Horizon Tech Campus',
        departmentLabel: 'AI • Demo Driver',
        vehiclePreference: RideType.car,
        avatarInitials: 'RH',
        accentHex: '#34D399',
        bioNote: 'Demo driver serving Horizon Tech Campus (separate campus demo).',
      ),
    ];

    rides = [
      Ride(
        id: 1,
        rideKey: 'demo-ride-meghana-car',
        driverProfileId: 1,
        campusId: 1,
        driverName: 'Meghana',
        campusName: 'Demo College',
        rideType: RideType.car,
        totalSeats: 2,
        recurringDays: ['monday', 'wednesday', 'friday'],
        notes: 'Morning campus commute (illustrative sample timings).',
        createdAt: yesterdayTs,
      ),
      Ride(
        id: 2,
        rideKey: 'demo-ride-arjun-flex',
        driverProfileId: 4,
        campusId: 1,
        driverName: 'Arjun',
        campusName: 'Demo College',
        rideType: RideType.car,
        totalSeats: 3,
        recurringDays: ['monday', 'tuesday', 'thursday'],
        notes: 'Slightly later departure via Alwal Cross (illustrative sample timings).',
        createdAt: yesterdayTs,
      ),
      Ride(
        id: 3,
        rideKey: 'demo-ride-arjun-full-thu',
        driverProfileId: 4,
        campusId: 1,
        driverName: 'Arjun',
        campusName: 'Demo College',
        rideType: RideType.car,
        totalSeats: 1,
        recurringDays: ['thursday'],
        notes: '1-seat carpool demo (already booked on Thursday).',
        createdAt: yesterdayTs,
      ),
      Ride(
        id: 4,
        rideKey: 'demo-ride-vikram-bike',
        driverProfileId: 3,
        campusId: 1,
        driverName: 'Vikram',
        campusName: 'Demo College',
        rideType: RideType.bike,
        totalSeats: 1,
        recurringDays: ['monday', 'wednesday', 'friday'],
        notes: 'Demo bike pool via Bowenpally (1 pillion seat).',
        createdAt: yesterdayTs,
      ),
      Ride(
        id: 5,
        rideKey: 'demo-ride-rohan-horizon',
        driverProfileId: 6,
        campusId: 2,
        driverName: 'Rohan',
        campusName: 'Horizon Tech Campus',
        rideType: RideType.car,
        totalSeats: 3,
        recurringDays: ['monday', 'wednesday', 'friday'],
        notes: 'Horizon Tech Campus sample carpool.',
        createdAt: yesterdayTs,
      ),
    ];

    rideStops = [
      RideStop(id: 1, rideId: 1, stopName: 'Medchal', stopOrder: 0, pickupMinutes: 7 * 60 + 50),
      RideStop(id: 2, rideId: 1, stopName: 'Kompally', stopOrder: 1, pickupMinutes: 8 * 60 + 10),
      RideStop(id: 3, rideId: 1, stopName: 'Suchitra', stopOrder: 2, pickupMinutes: 8 * 60 + 22),
      RideStop(id: 4, rideId: 1, stopName: 'Demo College', stopOrder: 3, pickupMinutes: 8 * 60 + 45),
      RideStop(id: 5, rideId: 2, stopName: 'Medchal', stopOrder: 0, pickupMinutes: 7 * 60 + 55),
      RideStop(id: 6, rideId: 2, stopName: 'Kompally', stopOrder: 1, pickupMinutes: 8 * 60 + 15),
      RideStop(id: 7, rideId: 2, stopName: 'Alwal Cross', stopOrder: 2, pickupMinutes: 8 * 60 + 25),
      RideStop(id: 8, rideId: 2, stopName: 'Demo College', stopOrder: 3, pickupMinutes: 8 * 60 + 48),
      RideStop(id: 9, rideId: 3, stopName: 'Kompally', stopOrder: 0, pickupMinutes: 8 * 60 + 5),
      RideStop(id: 10, rideId: 3, stopName: 'Suchitra', stopOrder: 1, pickupMinutes: 8 * 60 + 18),
      RideStop(id: 11, rideId: 3, stopName: 'Demo College', stopOrder: 2, pickupMinutes: 8 * 60 + 40),
      RideStop(id: 12, rideId: 4, stopName: 'Medchal', stopOrder: 0, pickupMinutes: 8 * 60),
      RideStop(id: 13, rideId: 4, stopName: 'Kompally', stopOrder: 1, pickupMinutes: 8 * 60 + 12),
      RideStop(id: 14, rideId: 4, stopName: 'Bowenpally', stopOrder: 2, pickupMinutes: 8 * 60 + 30),
      RideStop(id: 15, rideId: 4, stopName: 'Demo College', stopOrder: 3, pickupMinutes: 8 * 60 + 50),
      RideStop(id: 16, rideId: 5, stopName: 'Gachibowli', stopOrder: 0, pickupMinutes: 8 * 60),
      RideStop(id: 17, rideId: 5, stopName: 'Madhapur', stopOrder: 1, pickupMinutes: 8 * 60 + 15),
      RideStop(id: 18, rideId: 5, stopName: 'Horizon Tech Campus', stopOrder: 2, pickupMinutes: 8 * 60 + 40),
    ];

    rideRequests = [
      RideRequest(
        id: 1,
        requestKey: 'demo-req-kavya-thu-full',
        rideId: 3,
        riderProfileId: 5,
        driverProfileId: 4,
        riderName: 'Kavya',
        driverName: 'Arjun',
        campusId: 1,
        pickupStop: 'Kompally',
        dropStop: 'Demo College',
        pickupMinutes: 8 * 60 + 5,
        travelDay: 'thursday',
        tripDate: CommuteTime.upcomingDateForDay('thursday'),
        rideType: RideType.car,
        status: RideRequestStatus.confirmed,
        isAlternative: false,
        driverMarkedComplete: false,
        riderMarkedComplete: false,
        pointsAwarded: false,
        updatedAt: yesterdayTs,
      ),
      RideRequest(
        id: 2,
        requestKey: 'demo-req-kavya-fri-pending',
        rideId: 1,
        riderProfileId: 5,
        driverProfileId: 1,
        riderName: 'Kavya',
        driverName: 'Meghana',
        campusId: 1,
        pickupStop: 'Kompally',
        dropStop: 'Demo College',
        pickupMinutes: 8 * 60 + 10,
        travelDay: 'friday',
        tripDate: CommuteTime.upcomingDateForDay('friday'),
        rideType: RideType.car,
        status: RideRequestStatus.pending,
        isAlternative: false,
        driverMarkedComplete: false,
        riderMarkedComplete: false,
        pointsAwarded: false,
        updatedAt: yesterdayTs,
      ),
      RideRequest(
        id: 3,
        requestKey: 'demo-req-ananya-completed-yesterday',
        rideId: 1,
        riderProfileId: 2,
        driverProfileId: 1,
        riderName: 'Ananya',
        driverName: 'Meghana',
        campusId: 1,
        pickupStop: 'Kompally',
        dropStop: 'Demo College',
        pickupMinutes: 8 * 60 + 10,
        travelDay: 'monday',
        tripDate: yesterdayIso,
        rideType: RideType.car,
        status: RideRequestStatus.completed,
        isAlternative: false,
        driverMarkedComplete: true,
        riderMarkedComplete: true,
        pointsAwarded: true,
        completedAt: yesterdayTs,
        updatedAt: yesterdayTs,
      ),
    ];

    rewardLedger = [
      RewardLedgerEntry(
        id: 1,
        profileId: 2,
        rideRequestId: 3,
        points: RideMatchingEngine.pointsPerCompletedRide,
        tripDate: yesterdayIso,
        reason: 'Completed demo ride: Kompally → Demo College (Meghana)',
        awardedAt: yesterdayTs,
      ),
      RewardLedgerEntry(
        id: 2,
        profileId: 1,
        rideRequestId: 3,
        points: RideMatchingEngine.pointsPerCompletedRide,
        tripDate: yesterdayIso,
        reason: 'Completed demo ride: Kompally → Demo College (Ananya)',
        awardedAt: yesterdayTs,
      ),
    ];

    savedRequests = [
      SavedUnmatchedRequest(
        id: 1,
        requestKey: 'demo-saved-kompally-1',
        riderProfileId: 2,
        riderName: 'Ananya',
        campusId: 1,
        campusName: 'Demo College',
        pickupArea: 'Kompally',
        dropStop: 'Demo College',
        preferredStartMinutes: 7 * 60 + 30,
        preferredEndMinutes: 7 * 60 + 45,
        rideType: RideType.car,
        travelDays: ['wednesday'],
        createdAt: yesterdayTs,
      ),
      SavedUnmatchedRequest(
        id: 2,
        requestKey: 'demo-saved-kompally-2',
        riderProfileId: 5,
        riderName: 'Kavya',
        campusId: 1,
        campusName: 'Demo College',
        pickupArea: 'Kompally',
        dropStop: 'Demo College',
        preferredStartMinutes: 9 * 60,
        preferredEndMinutes: 9 * 60 + 20,
        rideType: RideType.car,
        travelDays: ['wednesday'],
        createdAt: yesterdayTs,
      ),
      SavedUnmatchedRequest(
        id: 3,
        requestKey: 'demo-saved-kompally-3',
        riderProfileId: 3,
        riderName: 'Vikram',
        campusId: 1,
        campusName: 'Demo College',
        pickupArea: 'Kompally',
        dropStop: 'Demo College',
        preferredStartMinutes: 7 * 60 + 15,
        preferredEndMinutes: 7 * 60 + 30,
        rideType: RideType.car,
        travelDays: ['wednesday'],
        createdAt: yesterdayTs,
      ),
      SavedUnmatchedRequest(
        id: 4,
        requestKey: 'demo-saved-bowenpally-1',
        riderProfileId: 5,
        riderName: 'Kavya',
        campusId: 1,
        campusName: 'Demo College',
        pickupArea: 'Bowenpally',
        dropStop: 'Demo College',
        preferredStartMinutes: 8 * 60,
        preferredEndMinutes: 8 * 60 + 20,
        rideType: RideType.car,
        travelDays: ['tuesday'],
        createdAt: yesterdayTs,
      ),
    ];

    _nextRideId = 6;
    _nextStopId = 19;
    _nextRequestId = 4;
    _nextLedgerId = 3;
    _nextSavedId = 5;
    save();
  }

  List<RideWithStops> hydrateRides({int? campusId, int? driverProfileId}) {
    final filtered = rides.where((r) {
      if (driverProfileId != null) return r.driverProfileId == driverProfileId;
      if (!r.isActive) return false;
      if (campusId != null && r.campusId != campusId) return false;
      return true;
    }).toList();

    return filtered.map((ride) {
      final stops = rideStops.where((s) => s.rideId == ride.id).toList()
        ..sort((a, b) => a.stopOrder.compareTo(b.stopOrder));
      final availableByDay = <String, int>{};
      final confirmedByDay = <String, int>{};
      for (final day in CommuteTime.normalizeDays(ride.recurringDays)) {
        final confirmed = rideRequests
            .where(
              (req) =>
                  req.rideId == ride.id &&
                  CommuteTime.normalizeDay(req.travelDay) == day &&
                  req.status == RideRequestStatus.confirmed,
            )
            .length;
        confirmedByDay[day] = confirmed;
        final rem = ride.totalSeats - confirmed;
        availableByDay[day] = rem < 0 ? 0 : rem;
      }
      return RideWithStops(
        ride: ride,
        stops: stops,
        availableSeatsByDay: availableByDay,
        confirmedCountByDay: confirmedByDay,
      );
    }).toList();
  }

  RideWithStops offerRide(Map<String, dynamic> body) {
    final driverId = body['driverProfileId'] as int;
    final campusId = body['campusId'] as int;
    final rideType = parseRideType(body['rideType']);
    final totalSeats = body['totalSeats'] as int;
    final days = CommuteTime.normalizeDays((body['recurringDays'] as List).cast<String>());
    final notes = (body['notes'] as String?)?.trim();
    final rawStops = (body['stops'] as List).cast<Map<String, dynamic>>();

    final driver = profiles.where((p) => p.id == driverId).firstOrNull;
    if (driver == null) {
      throw CommuteApiException('Selected demo driver profile was not found.', code: 'PROFILE_NOT_FOUND', statusCode: 404);
    }
    final campus = campuses.where((c) => c.id == campusId).firstOrNull;
    if (campus == null) {
      throw CommuteApiException('Selected campus was not found.', code: 'CAMPUS_NOT_FOUND', statusCode: 404);
    }
    if (rideType == RideType.bike && (totalSeats < 1 || totalSeats > 2)) {
      throw CommuteApiException('Bike rides must offer between 1 and 2 seats.', code: 'INVALID_BIKE_SEATS');
    }
    if (totalSeats < 1 || totalSeats > 6) {
      throw CommuteApiException('Please enter between 1 and 6 available seats.', code: 'INVALID_SEAT_COUNT');
    }
    if (days.isEmpty) {
      throw CommuteApiException('Please select at least one recurring travel day.', code: 'MISSING_DAYS');
    }
    if (rawStops.length < 2) {
      throw CommuteApiException('Please add at least a pickup stop and a drop stop.', code: 'INSUFFICIENT_STOPS');
    }

    final seenNames = <String>{};
    for (var i = 0; i < rawStops.length; i++) {
      final name = (rawStops[i]['stopName'] as String).trim();
      final mins = rawStops[i]['pickupMinutes'] as int;
      if (name.isEmpty) throw CommuteApiException('Stop #${i + 1} cannot be blank.', code: 'EMPTY_STOP');
      if (!seenNames.add(name.toLowerCase())) {
        throw CommuteApiException('Duplicate stop "$name". Each stop must be unique.', code: 'DUPLICATE_STOP');
      }
      if (mins < 0 || mins > 1439) {
        throw CommuteApiException('Pickup time for "$name" is invalid.', code: 'INVALID_TIME');
      }
      if (i > 0 && mins <= (rawStops[i - 1]['pickupMinutes'] as int)) {
        throw CommuteApiException(
          'Pickup time at "$name" must be later than "${rawStops[i - 1]['stopName']}".',
          code: 'NON_INCREASING_TIME',
        );
      }
    }

    final ride = Ride(
      id: _nextRideId++,
      rideKey: 'ride-${DateTime.now().microsecondsSinceEpoch}',
      driverProfileId: driver.id,
      campusId: campus.id,
      driverName: driver.displayName,
      campusName: campus.name,
      rideType: rideType,
      totalSeats: totalSeats,
      recurringDays: days,
      notes: (notes == null || notes.isEmpty) ? null : notes,
      createdAt: DateTime.now().toUtc(),
    );
    rides.insert(0, ride);

    final addedStops = <RideStop>[];
    for (var i = 0; i < rawStops.length; i++) {
      final stop = RideStop(
        id: _nextStopId++,
        rideId: ride.id,
        stopName: (rawStops[i]['stopName'] as String).trim(),
        stopOrder: i,
        pickupMinutes: rawStops[i]['pickupMinutes'] as int,
      );
      rideStops.add(stop);
      addedStops.add(stop);
    }
    save();

    return RideWithStops(
      ride: ride,
      stops: addedStops,
      availableSeatsByDay: {for (final d in days) d: ride.totalSeats},
      confirmedCountByDay: {for (final d in days) d: 0},
    );
  }

  Map<String, dynamic> findRides(RideSearchQuery query) {
    _validateQuery(query);
    final candidates = hydrateRides(campusId: query.filterByCampus ? query.campusId : null);
    final pairs = nearbyStopPairs
        .where((p) => !query.filterByCampus || p.campusId == query.campusId)
        .toList();

    final exactMatches = RideMatchingEngine.findExactMatches(
      query: query,
      candidateRides: candidates,
    );
    final alternatives = RideMatchingEngine.findAlternatives(
      query: query,
      candidateRides: candidates,
      nearbyStopPairs: pairs,
      exactMatches: exactMatches,
    );

    final message = exactMatches.isNotEmpty
        ? 'Found ${exactMatches.length} exact ${exactMatches.length == 1 ? 'match' : 'matches'} based on route order, pickup time, vehicle type, day overlap, and seat availability.'
        : "No exact ride found. Let's explore alternatives.";

    return {
      'exactMatches': exactMatches.map((m) => m.toJson()).toList(),
      'hasExactMatches': exactMatches.isNotEmpty,
      'alternativeCount': alternatives.length,
      'message': message,
    };
  }

  Map<String, dynamic> makeMyMatch(RideSearchQuery query) {
    _validateQuery(query);
    final candidates = hydrateRides(campusId: query.filterByCampus ? query.campusId : null);
    final pairs = nearbyStopPairs
        .where((p) => !query.filterByCampus || p.campusId == query.campusId)
        .toList();

    final exactMatches = RideMatchingEngine.findExactMatches(
      query: query,
      candidateRides: candidates,
    );
    final alternatives = RideMatchingEngine.findAlternatives(
      query: query,
      candidateRides: candidates,
      nearbyStopPairs: pairs,
      exactMatches: exactMatches,
    );

    final message = alternatives.isNotEmpty
        ? 'Showing ${alternatives.length} ${alternatives.length == 1 ? 'alternative' : 'alternatives'}. Review what would change before requesting.'
        : 'No suitable ride is available right now.';

    return {
      'alternatives': alternatives.map((m) => m.toJson()).toList(),
      'hasAlternatives': alternatives.isNotEmpty,
      'message': message,
    };
  }

  RideRequest createRideRequest(Map<String, dynamic> body) {
    final rideId = body['rideId'] as int;
    final riderProfileId = body['riderProfileId'] as int;
    final pickupStop = body['pickupStop'] as String;
    final dropStop = body['dropStop'] as String;
    final normDay = CommuteTime.normalizeDay(body['travelDay'] as String);
    final isAlternative = (body['isAlternative'] as bool?) ?? false;
    final altNote = (body['alternativeNote'] as String?)?.trim();

    if (!CommuteTime.allDays.contains(normDay)) {
      throw CommuteApiException('Invalid travel day selected.', code: 'INVALID_DAY');
    }
    final ride = rides.where((r) => r.id == rideId && r.isActive).firstOrNull;
    if (ride == null) {
      throw CommuteApiException('This ride is no longer available.', code: 'RIDE_NOT_FOUND', statusCode: 404);
    }
    final rider = profiles.where((p) => p.id == riderProfileId).firstOrNull;
    if (rider == null) {
      throw CommuteApiException('Rider demo profile not found.', code: 'PROFILE_NOT_FOUND', statusCode: 404);
    }
    if (ride.driverProfileId == riderProfileId) {
      throw CommuteApiException('You cannot request a seat on your own ride.', code: 'SELF_REQUEST');
    }
    if (!CommuteTime.normalizeDays(ride.recurringDays).contains(normDay)) {
      throw CommuteApiException('This ride does not operate on ${CommuteTime.displayDay(normDay)}.', code: 'DAY_NOT_OFFERED');
    }

    final stops = rideStops.where((s) => s.rideId == rideId).toList();
    final stopMatch = RideMatchingEngine.findOrderedStops(stops, pickupStop, dropStop);
    if (stopMatch == null) {
      throw CommuteApiException('Selected stops do not appear in valid order on this ride.', code: 'INVALID_ROUTE_STOPS');
    }

    final duplicate = rideRequests.where(
      (r) =>
          r.rideId == rideId &&
          r.riderProfileId == riderProfileId &&
          r.travelDay == normDay &&
          (r.status == RideRequestStatus.pending || r.status == RideRequestStatus.confirmed),
    ).firstOrNull;
    if (duplicate != null) {
      throw CommuteApiException(
        'You already have a ${duplicate.status.name} request for this ride on ${CommuteTime.displayDay(normDay)}.',
        code: 'DUPLICATE_REQUEST',
      );
    }

    final confirmedCount = rideRequests
        .where((r) => r.rideId == rideId && r.travelDay == normDay && r.status == RideRequestStatus.confirmed)
        .length;
    if (confirmedCount >= ride.totalSeats) {
      throw CommuteApiException('No seat is available on ${CommuteTime.displayDay(normDay)} for this ride.', code: 'NO_SEAT_AVAILABLE');
    }

    final req = RideRequest(
      id: _nextRequestId++,
      requestKey: 'req-${DateTime.now().microsecondsSinceEpoch}',
      rideId: ride.id,
      riderProfileId: rider.id,
      driverProfileId: ride.driverProfileId,
      riderName: rider.displayName,
      driverName: ride.driverName,
      campusId: ride.campusId,
      pickupStop: stopMatch.pickup.stopName,
      dropStop: stopMatch.drop.stopName,
      pickupMinutes: stopMatch.pickup.pickupMinutes,
      travelDay: normDay,
      tripDate: CommuteTime.upcomingDateForDay(normDay),
      rideType: ride.rideType,
      status: RideRequestStatus.pending,
      isAlternative: isAlternative,
      alternativeNote: (altNote == null || altNote.isEmpty) ? null : altNote,
      driverMarkedComplete: false,
      riderMarkedComplete: false,
      pointsAwarded: false,
      updatedAt: DateTime.now().toUtc(),
    );
    rideRequests.insert(0, req);
    save();
    return req;
  }

  RideRequest respondToRideRequest(Map<String, dynamic> body) {
    final requestId = body['requestId'] as int;
    final driverProfileId = body['driverProfileId'] as int;
    final accept = body['accept'] as bool;

    final req = rideRequests.where((r) => r.id == requestId).firstOrNull;
    if (req == null) {
      throw CommuteApiException('Ride request not found.', code: 'REQUEST_NOT_FOUND', statusCode: 404);
    }
    if (req.driverProfileId != driverProfileId) {
      throw CommuteApiException('Only the driver of this ride can respond.', code: 'UNAUTHORIZED_DRIVER', statusCode: 403);
    }
    if (req.status != RideRequestStatus.pending) {
      throw CommuteApiException('This request has already been marked ${req.status.name}.', code: 'REQUEST_NOT_PENDING');
    }

    if (!accept) {
      req.status = RideRequestStatus.declined;
      req.updatedAt = DateTime.now().toUtc();
      save();
      return req;
    }

    final ride = rides.where((r) => r.id == req.rideId && r.isActive).firstOrNull;
    if (ride == null) {
      throw CommuteApiException('This ride is no longer active.', code: 'RIDE_NOT_FOUND', statusCode: 404);
    }
    final confirmedCount = rideRequests
        .where((r) => r.rideId == ride.id && r.travelDay == req.travelDay && r.status == RideRequestStatus.confirmed)
        .length;
    if (confirmedCount >= ride.totalSeats) {
      throw CommuteApiException('No seat is left on ${CommuteTime.displayDay(req.travelDay)} for this ride.', code: 'NO_SEAT_AVAILABLE');
    }

    req.status = RideRequestStatus.confirmed;
    req.updatedAt = DateTime.now().toUtc();
    save();
    return req;
  }

  RideRequest markRideCompleted(Map<String, dynamic> body) {
    final requestId = body['requestId'] as int;
    final profileId = body['profileId'] as int;

    final req = rideRequests.where((r) => r.id == requestId).firstOrNull;
    if (req == null) {
      throw CommuteApiException('Ride request not found.', code: 'REQUEST_NOT_FOUND', statusCode: 404);
    }
    final isDriver = req.driverProfileId == profileId;
    final isRider = req.riderProfileId == profileId;
    if (!isDriver && !isRider) {
      throw CommuteApiException('Only participants can confirm completion.', code: 'UNAUTHORIZED_PARTICIPANT', statusCode: 403);
    }
    if (req.status == RideRequestStatus.pending || req.status == RideRequestStatus.declined) {
      throw CommuteApiException('Only confirmed rides can be marked completed.', code: 'RIDE_NOT_CONFIRMED');
    }
    if (req.status == RideRequestStatus.completed && req.pointsAwarded) return req;

    if (isDriver) req.driverMarkedComplete = true;
    if (isRider) req.riderMarkedComplete = true;
    final now = DateTime.now().toUtc();
    req.updatedAt = now;

    if (req.driverMarkedComplete && req.riderMarkedComplete) {
      req.status = RideRequestStatus.completed;
      req.completedAt ??= now;
      if (!req.pointsAwarded) {
        _awardPointsOnce(
          profileId: req.riderProfileId,
          rideRequestId: req.id,
          tripDate: req.tripDate,
          reason: 'Completed ride: ${req.pickupStop} → ${req.dropStop} (${req.driverName})',
        );
        _awardPointsOnce(
          profileId: req.driverProfileId,
          rideRequestId: req.id,
          tripDate: req.tripDate,
          reason: 'Completed ride: ${req.pickupStop} → ${req.dropStop} (${req.riderName})',
        );
        req.pointsAwarded = true;
      }
    }
    save();
    return req;
  }

  List<PlannerDayEntry> getWeeklyPlanner(Map<String, dynamic> body) {
    final riderProfileId = body['riderProfileId'] as int;
    final campusId = body['campusId'] as int;
    final pickupStop = body['pickupStop'] as String;
    final dropStop = body['dropStop'] as String;
    final startMins = body['preferredStartMinutes'] as int;
    final endMins = body['preferredEndMinutes'] as int;
    final rideType = parseRideType(body['rideType']);
    final normSelected = CommuteTime.normalizeDays((body['selectedDays'] as List).cast<String>()).toSet();

    final riderReqs = rideRequests.where((r) => r.riderProfileId == riderProfileId).toList();
    final candidates = hydrateRides(campusId: campusId);
    final pairs = nearbyStopPairs.where((p) => p.campusId == campusId).toList();

    return CommuteTime.allDays.map((day) {
      final dayLabel = CommuteTime.displayDay(day);
      final dayReqs = riderReqs.where((r) => CommuteTime.normalizeDay(r.travelDay) == day).toList();
      final confirmed = dayReqs.where((r) => r.status == RideRequestStatus.confirmed).toList();
      final pending = dayReqs.where((r) => r.status == RideRequestStatus.pending).toList();

      if (confirmed.isNotEmpty) {
        final req = confirmed.first;
        return PlannerDayEntry(
          day: day,
          status: PlannerDayStatus.confirmed,
          statusLabel: 'Confirmed',
          summary: '${req.driverName} • ${req.pickupStop} → ${req.dropStop} at ${CommuteTime.formatMinutes(req.pickupMinutes)}',
          matchingRideCount: 0,
          pendingCount: pending.length,
          confirmedCount: confirmed.length,
          activeRequestId: req.id,
          pickupStop: req.pickupStop,
          dropStop: req.dropStop,
          pickupMinutes: req.pickupMinutes,
        );
      }

      if (pending.isNotEmpty) {
        final req = pending.first;
        return PlannerDayEntry(
          day: day,
          status: PlannerDayStatus.pending,
          statusLabel: 'Pending request',
          summary: 'Waiting for ${req.driverName} • ${req.pickupStop} → ${req.dropStop}',
          matchingRideCount: 0,
          pendingCount: pending.length,
          confirmedCount: 0,
          activeRequestId: req.id,
          pickupStop: req.pickupStop,
          dropStop: req.dropStop,
          pickupMinutes: req.pickupMinutes,
        );
      }

      if (!normSelected.contains(day)) {
        return PlannerDayEntry(
          day: day,
          status: PlannerDayStatus.unselected,
          statusLabel: 'No trip selected',
          summary: 'Select $dayLabel in your commute schedule to check rides.',
          matchingRideCount: 0,
          pendingCount: 0,
          confirmedCount: 0,
        );
      }

      if (pickupStop.trim().isEmpty ||
          dropStop.trim().isEmpty ||
          pickupStop.trim().toLowerCase() == dropStop.trim().toLowerCase()) {
        return PlannerDayEntry(
          day: day,
          status: PlannerDayStatus.noMatch,
          statusLabel: 'No ride found',
          summary: 'Set valid pickup and drop stops to search $dayLabel.',
          matchingRideCount: 0,
          pendingCount: 0,
          confirmedCount: 0,
        );
      }

      final dayQuery = RideSearchQuery(
        campusId: campusId,
        filterByCampus: true,
        pickupStop: pickupStop,
        dropStop: dropStop,
        preferredStartMinutes: startMins,
        preferredEndMinutes: endMins,
        rideType: rideType,
        travelDays: [day],
      );

      final exact = RideMatchingEngine.findExactMatches(query: dayQuery, candidateRides: candidates);
      if (exact.isNotEmpty) {
        final top = exact.first;
        return PlannerDayEntry(
          day: day,
          status: PlannerDayStatus.available,
          statusLabel: 'Match available',
          summary: '${exact.length} exact ${exact.length == 1 ? 'match' : 'matches'} (e.g. ${top.ride.ride.driverName} at ${CommuteTime.formatMinutes(top.pickupMinutes)})',
          matchingRideCount: exact.length,
          pendingCount: 0,
          confirmedCount: 0,
          pickupStop: top.pickupStop,
          dropStop: top.dropStop,
          pickupMinutes: top.pickupMinutes,
        );
      }

      final alts = RideMatchingEngine.findAlternatives(
        query: dayQuery,
        candidateRides: candidates,
        nearbyStopPairs: pairs,
      );
      if (alts.isNotEmpty) {
        final topAlt = alts.first;
        return PlannerDayEntry(
          day: day,
          status: PlannerDayStatus.alternative,
          statusLabel: 'Alternative suggested',
          summary: '${alts.length} Make My Match ${alts.length == 1 ? 'option' : 'options'} (e.g. ${topAlt.ride.ride.driverName} at ${CommuteTime.formatMinutes(topAlt.pickupMinutes)})',
          matchingRideCount: alts.length,
          pendingCount: 0,
          confirmedCount: 0,
          pickupStop: topAlt.pickupStop,
          dropStop: topAlt.dropStop,
          pickupMinutes: topAlt.pickupMinutes,
        );
      }

      return PlannerDayEntry(
        day: day,
        status: PlannerDayStatus.noMatch,
        statusLabel: 'No ride found',
        summary: 'No exact ride or nearby alternative found for $dayLabel.',
        matchingRideCount: 0,
        pendingCount: 0,
        confirmedCount: 0,
      );
    }).toList();
  }

  SavedUnmatchedRequest saveUnmatchedRequest(Map<String, dynamic> body) {
    final riderProfileId = body['riderProfileId'] as int;
    final campusId = body['campusId'] as int;
    final pickupArea = (body['pickupArea'] as String).trim();
    final dropStop = (body['dropStop'] as String).trim();
    final startMins = body['preferredStartMinutes'] as int;
    final endMins = body['preferredEndMinutes'] as int;
    final rideType = parseRideType(body['rideType']);
    final days = CommuteTime.normalizeDays((body['travelDays'] as List).cast<String>());

    final rider = profiles.where((p) => p.id == riderProfileId).firstOrNull;
    if (rider == null) throw CommuteApiException('Rider demo profile not found.', code: 'PROFILE_NOT_FOUND', statusCode: 404);
    final campus = campuses.where((c) => c.id == campusId).firstOrNull;
    if (campus == null) throw CommuteApiException('Campus not found.', code: 'CAMPUS_NOT_FOUND', statusCode: 404);
    if (days.isEmpty) throw CommuteApiException('Please select at least one travel day.', code: 'MISSING_DAYS');
    if (pickupArea.isEmpty || dropStop.isEmpty) throw CommuteApiException('Pickup area and drop stop are required.', code: 'MISSING_STOPS');
    if (startMins > endMins) throw CommuteApiException('Start time must be before or equal to end time.', code: 'INVALID_TIME_WINDOW');

    final entry = SavedUnmatchedRequest(
      id: _nextSavedId++,
      requestKey: 'saved-${DateTime.now().microsecondsSinceEpoch}',
      riderProfileId: rider.id,
      riderName: rider.displayName,
      campusId: campus.id,
      campusName: campus.name,
      pickupArea: pickupArea,
      dropStop: dropStop,
      preferredStartMinutes: startMins,
      preferredEndMinutes: endMins,
      rideType: rideType,
      travelDays: days,
      createdAt: DateTime.now().toUtc(),
    );
    savedRequests.insert(0, entry);
    save();
    return entry;
  }

  List<AreaDemandSummary> getAreaDemandSummary(int campusId) {
    final counts = <String, int>{};
    for (final req in savedRequests.where((r) => r.campusId == campusId)) {
      for (final day in CommuteTime.normalizeDays(req.travelDays)) {
        final key = '${req.pickupArea.trim()}||$day';
        counts[key] = (counts[key] ?? 0) + 1;
      }
    }

    final list = counts.entries.map((entry) {
      final parts = entry.key.split('||');
      final area = parts[0];
      final day = parts[1];
      final count = entry.value;
      final noun = count == 1 ? 'demo user is' : 'demo users are';
      return AreaDemandSummary(
        campusId: campusId,
        pickupArea: area,
        travelDay: day,
        requestCount: count,
        summaryText: '$count $noun looking for a ride from $area on ${CommuteTime.displayDay(day)}.',
      );
    }).toList();

    list.sort((a, b) {
      final cmp = b.requestCount.compareTo(a.requestCount);
      return cmp != 0 ? cmp : a.pickupArea.compareTo(b.pickupArea);
    });
    return list;
  }

  StreakRewardSummary getStreakAndRewards(int profileId) {
    final reqs = rideRequests
        .where((r) => r.riderProfileId == profileId || r.driverProfileId == profileId)
        .toList();
    final ledger = rewardLedger.where((e) => e.profileId == profileId).toList();
    return RideMatchingEngine.computeStreakAndRewards(
      profileId: profileId,
      profileRequests: reqs,
      ledgerEntries: ledger,
    );
  }

  void _validateQuery(RideSearchQuery query) {
    if (query.pickupStop.trim().isEmpty || query.dropStop.trim().isEmpty) {
      throw CommuteApiException('Please select both a pickup stop and a drop stop.', code: 'MISSING_STOPS');
    }
    if (query.pickupStop.trim().toLowerCase() == query.dropStop.trim().toLowerCase()) {
      throw CommuteApiException('Pickup stop and drop stop cannot be identical.', code: 'IDENTICAL_STOPS');
    }
    if (query.preferredStartMinutes > query.preferredEndMinutes) {
      throw CommuteApiException('Preferred start time must be earlier than or equal to end time.', code: 'INVALID_TIME_WINDOW');
    }
    if (CommuteTime.normalizeDays(query.travelDays).isEmpty) {
      throw CommuteApiException('Please select at least one travel day.', code: 'MISSING_DAYS');
    }
  }

  void _awardPointsOnce({
    required int profileId,
    required int rideRequestId,
    required String tripDate,
    required String reason,
  }) {
    final exists = rewardLedger.any(
      (e) => e.profileId == profileId && e.rideRequestId == rideRequestId,
    );
    if (exists) return;
    rewardLedger.add(
      RewardLedgerEntry(
        id: _nextLedgerId++,
        profileId: profileId,
        rideRequestId: rideRequestId,
        points: RideMatchingEngine.pointsPerCompletedRide,
        tripDate: tripDate,
        reason: reason,
        awardedAt: DateTime.now().toUtc(),
      ),
    );
  }
}
