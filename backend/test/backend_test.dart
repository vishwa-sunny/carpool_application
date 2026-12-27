import 'dart:io';

import '../lib/commute_time.dart';
import '../lib/models.dart';
import '../lib/store.dart';

void _expect(bool condition, String message) {
  if (!condition) {
    stderr.writeln('FAIL: $message');
    exit(1);
  }
}

void main() {
  final tmpFile = File('${Directory.systemTemp.path}${Platform.pathSeparator}commute_iq_smoke_${DateTime.now().microsecondsSinceEpoch}.json');
  try {
    final store = CommuteStore(dbFile: tmpFile)..loadOrSeed();

    // 1. Seed counts
    _expect(store.campuses.length == 2, 'Expected 2 campuses');
    _expect(store.profiles.length == 6, 'Expected 6 profiles');
    _expect(store.rides.length == 5, 'Expected 5 rides');

    // 2. Exact / partial-route match
    final exact = store.findRides(RideSearchQuery(
      campusId: 1,
      filterByCampus: true,
      pickupStop: 'Kompally',
      dropStop: 'Demo College',
      preferredStartMinutes: 480,
      preferredEndMinutes: 500,
      rideType: RideType.car,
      travelDays: ['monday', 'wednesday'],
    ));
    _expect(exact['hasExactMatches'] == true, 'Expected exact matches');
    final exactList = exact['exactMatches'] as List;
    _expect((exactList.first['ride']['ride']['driverName']) == 'Meghana', 'Expected Meghana first');

    // 3. Make My Match time alternative (+5 min Arjun)
    final alt = store.makeMyMatch(RideSearchQuery(
      campusId: 1,
      filterByCampus: true,
      pickupStop: 'Kompally',
      dropStop: 'Demo College',
      preferredStartMinutes: 480,
      preferredEndMinutes: 490,
      rideType: RideType.car,
      travelDays: ['tuesday'],
    ));
    _expect(alt['hasAlternatives'] == true, 'Expected alternatives');
    _expect((alt['alternatives'] as List).first['minutesDelta'] == 5, 'Expected +5 min delta');

    // 4. Nearby sample stop (Suchitra -> Alwal Cross)
    final nearby = store.makeMyMatch(RideSearchQuery(
      campusId: 1,
      filterByCampus: true,
      pickupStop: 'Suchitra',
      dropStop: 'Demo College',
      preferredStartMinutes: 495,
      preferredEndMinutes: 510,
      rideType: RideType.car,
      travelDays: ['tuesday'],
    ));
    _expect(
      (nearby['alternatives'] as List).any((a) => a['usesNearbyStop'] == true && a['pickupStop'] == 'Alwal Cross'),
      'Expected Alwal Cross nearby stop suggestion',
    );

    // 5. Dual-confirmation completion + idempotent +10 pts
    final req = store.createRideRequest({
      'rideId': 1,
      'riderProfileId': 2,
      'pickupStop': 'Kompally',
      'dropStop': 'Demo College',
      'travelDay': 'wednesday',
    });
    store.respondToRideRequest({'requestId': req.id, 'driverProfileId': 1, 'accept': true});
    store.markRideCompleted({'requestId': req.id, 'profileId': 2});
    _expect(store.getStreakAndRewards(2).totalPoints == 10, 'No points before both confirm');
    store.markRideCompleted({'requestId': req.id, 'profileId': 1});
    _expect(store.getStreakAndRewards(2).totalPoints == 20, 'Ananya should have 20 pts');
    _expect(store.getStreakAndRewards(1).totalPoints == 20, 'Meghana should have 20 pts');
    store.markRideCompleted({'requestId': req.id, 'profileId': 1});
    _expect(store.getStreakAndRewards(1).totalPoints == 20, 'No duplicate points');

    // 6. Weekly planner & area demand
    final planner = store.getWeeklyPlanner({
      'riderProfileId': 5,
      'campusId': 1,
      'pickupStop': 'Kompally',
      'dropStop': 'Demo College',
      'preferredStartMinutes': 480,
      'preferredEndMinutes': 500,
      'rideType': 'car',
      'selectedDays': ['monday', 'tuesday', 'wednesday', 'thursday', 'friday'],
    });
    _expect(planner.length == 7, 'Planner must return 7 days');
    _expect(planner.firstWhere((e) => e.day == 'thursday').status == PlannerDayStatus.confirmed, 'Kavya Thu confirmed');
    _expect(planner.firstWhere((e) => e.day == 'friday').status == PlannerDayStatus.pending, 'Kavya Fri pending');
    _expect(store.getAreaDemandSummary(1).first.requestCount == 3, 'Kompally demand should be 3');

    // 7. JSON persistence round-trip
    final reloaded = CommuteStore(dbFile: tmpFile)..loadOrSeed();
    _expect(reloaded.getStreakAndRewards(2).totalPoints == 20, 'Persisted points must survive reload');
    _expect(CommuteTime.allDays.length == 7, 'Expected 7 days');

    stdout.writeln('ALL DART BACKEND TESTS PASSED');
  } finally {
    if (tmpFile.existsSync()) tmpFile.deleteSync();
  }
}
