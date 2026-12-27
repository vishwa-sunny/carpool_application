/// Clean Dart JSON models matching the pure-Dart REST backend at /api/*.
enum RideType { car, bike }
enum UserRoleMode { driver, rider, both }
enum RideRequestStatus { pending, confirmed, declined, completed }
enum MatchKind { exact, alternative }
enum PlannerDayStatus { confirmed, pending, available, alternative, noMatch, unselected }

class CommuteException implements Exception {
  CommuteException({required this.message, this.code = 'ERROR'});
  final String message;
  final String code;
  @override
  String toString() => message;
}

RideType _parseRideType(dynamic v) =>
    v.toString().toLowerCase() == 'bike' ? RideType.bike : RideType.car;

UserRoleMode _parseRoleMode(dynamic v) => switch (v.toString().toLowerCase()) {
      'driver' => UserRoleMode.driver,
      'both' => UserRoleMode.both,
      _ => UserRoleMode.rider,
    };

RideRequestStatus _parseRequestStatus(dynamic v) => switch (v.toString().toLowerCase()) {
      'confirmed' => RideRequestStatus.confirmed,
      'declined' => RideRequestStatus.declined,
      'completed' => RideRequestStatus.completed,
      _ => RideRequestStatus.pending,
    };

MatchKind _parseMatchKind(dynamic v) =>
    v.toString().toLowerCase() == 'alternative' ? MatchKind.alternative : MatchKind.exact;

PlannerDayStatus _parsePlannerStatus(dynamic v) => switch (v.toString().toLowerCase()) {
      'confirmed' => PlannerDayStatus.confirmed,
      'pending' => PlannerDayStatus.pending,
      'available' => PlannerDayStatus.available,
      'alternative' => PlannerDayStatus.alternative,
      'nomatch' => PlannerDayStatus.noMatch,
      _ => PlannerDayStatus.unselected,
    };

class Campus {
  Campus({this.id, required this.code, required this.name, required this.city, this.isDemo = true});
  final int? id;
  final String code;
  final String name;
  final String city;
  final bool isDemo;

  factory Campus.fromJson(Map<String, dynamic> j) => Campus(
        id: j['id'] as int?,
        code: j['code'] as String,
        name: j['name'] as String,
        city: j['city'] as String,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class CampusStop {
  CampusStop({this.id, required this.campusId, required this.stopName, required this.areaGroup, required this.sortOrder, this.isDemo = true});
  final int? id;
  final int campusId;
  final String stopName;
  final String areaGroup;
  final int sortOrder;
  final bool isDemo;

  factory CampusStop.fromJson(Map<String, dynamic> j) => CampusStop(
        id: j['id'] as int?,
        campusId: j['campusId'] as int,
        stopName: j['stopName'] as String,
        areaGroup: j['areaGroup'] as String,
        sortOrder: j['sortOrder'] as int,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class NearbyStopPair {
  NearbyStopPair({this.id, required this.campusId, required this.stopName, required this.nearbyStopName, required this.note});
  final int? id;
  final int campusId;
  final String stopName;
  final String nearbyStopName;
  final String note;

  factory NearbyStopPair.fromJson(Map<String, dynamic> j) => NearbyStopPair(
        id: j['id'] as int?,
        campusId: j['campusId'] as int,
        stopName: j['stopName'] as String,
        nearbyStopName: j['nearbyStopName'] as String,
        note: j['note'] as String,
      );
}

class DemoProfile {
  DemoProfile({
    this.id,
    required this.demoKey,
    required this.displayName,
    required this.roleMode,
    required this.campusId,
    required this.campusName,
    required this.departmentLabel,
    this.vehiclePreference,
    required this.avatarInitials,
    required this.accentHex,
    required this.bioNote,
    this.isDemo = true,
  });

  final int? id;
  final String demoKey;
  final String displayName;
  final UserRoleMode roleMode;
  final int campusId;
  final String campusName;
  final String departmentLabel;
  final RideType? vehiclePreference;
  final String avatarInitials;
  final String accentHex;
  final String bioNote;
  final bool isDemo;

  factory DemoProfile.fromJson(Map<String, dynamic> j) => DemoProfile(
        id: j['id'] as int?,
        demoKey: j['demoKey'] as String,
        displayName: j['displayName'] as String,
        roleMode: _parseRoleMode(j['roleMode']),
        campusId: j['campusId'] as int,
        campusName: j['campusName'] as String,
        departmentLabel: j['departmentLabel'] as String,
        vehiclePreference: j['vehiclePreference'] == null ? null : _parseRideType(j['vehiclePreference']),
        avatarInitials: j['avatarInitials'] as String,
        accentHex: j['accentHex'] as String,
        bioNote: j['bioNote'] as String,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class Ride {
  Ride({
    this.id,
    required this.rideKey,
    required this.driverProfileId,
    required this.campusId,
    required this.driverName,
    required this.campusName,
    required this.rideType,
    required this.totalSeats,
    required this.recurringDays,
    this.notes,
    this.isDemo = true,
    this.isActive = true,
  });

  final int? id;
  final String rideKey;
  final int driverProfileId;
  final int campusId;
  final String driverName;
  final String campusName;
  final RideType rideType;
  final int totalSeats;
  final List<String> recurringDays;
  final String? notes;
  final bool isDemo;
  final bool isActive;

  factory Ride.fromJson(Map<String, dynamic> j) => Ride(
        id: j['id'] as int?,
        rideKey: j['rideKey'] as String,
        driverProfileId: j['driverProfileId'] as int,
        campusId: j['campusId'] as int,
        driverName: j['driverName'] as String,
        campusName: j['campusName'] as String,
        rideType: _parseRideType(j['rideType']),
        totalSeats: j['totalSeats'] as int,
        recurringDays: (j['recurringDays'] as List).cast<String>(),
        notes: j['notes'] as String?,
        isDemo: (j['isDemo'] as bool?) ?? true,
        isActive: (j['isActive'] as bool?) ?? true,
      );
}

class RideStop {
  RideStop({this.id, required this.rideId, required this.stopName, required this.stopOrder, required this.pickupMinutes});
  final int? id;
  final int rideId;
  final String stopName;
  final int stopOrder;
  final int pickupMinutes;

  factory RideStop.fromJson(Map<String, dynamic> j) => RideStop(
        id: j['id'] as int?,
        rideId: j['rideId'] as int,
        stopName: j['stopName'] as String,
        stopOrder: j['stopOrder'] as int,
        pickupMinutes: j['pickupMinutes'] as int,
      );
}

class RideStopInput {
  RideStopInput({required this.stopName, required this.pickupMinutes});
  final String stopName;
  final int pickupMinutes;

  Map<String, dynamic> toJson() => {'stopName': stopName, 'pickupMinutes': pickupMinutes};
}

class OfferRideInput {
  OfferRideInput({
    required this.driverProfileId,
    required this.campusId,
    required this.rideType,
    required this.totalSeats,
    required this.recurringDays,
    this.notes,
    required this.stops,
  });

  final int driverProfileId;
  final int campusId;
  final RideType rideType;
  final int totalSeats;
  final List<String> recurringDays;
  final String? notes;
  final List<RideStopInput> stops;

  Map<String, dynamic> toJson() => {
        'driverProfileId': driverProfileId,
        'campusId': campusId,
        'rideType': rideType.name,
        'totalSeats': totalSeats,
        'recurringDays': recurringDays,
        'notes': notes,
        'stops': stops.map((s) => s.toJson()).toList(),
      };
}

class RideWithStops {
  RideWithStops({required this.ride, required this.stops, required this.availableSeatsByDay, required this.confirmedCountByDay});
  final Ride ride;
  final List<RideStop> stops;
  final Map<String, int> availableSeatsByDay;
  final Map<String, int> confirmedCountByDay;

  factory RideWithStops.fromJson(Map<String, dynamic> j) => RideWithStops(
        ride: Ride.fromJson(j['ride'] as Map<String, dynamic>),
        stops: (j['stops'] as List).map((e) => RideStop.fromJson(e as Map<String, dynamic>)).toList(),
        availableSeatsByDay: (j['availableSeatsByDay'] as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        confirmedCountByDay: (j['confirmedCountByDay'] as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
      );
}

class RideSearchQuery {
  RideSearchQuery({
    required this.campusId,
    required this.filterByCampus,
    required this.pickupStop,
    required this.dropStop,
    required this.preferredStartMinutes,
    required this.preferredEndMinutes,
    required this.rideType,
    required this.travelDays,
    this.alternativeWindowMinutes = 15,
  });

  final int campusId;
  final bool filterByCampus;
  final String pickupStop;
  final String dropStop;
  final int preferredStartMinutes;
  final int preferredEndMinutes;
  final RideType rideType;
  final List<String> travelDays;
  final int alternativeWindowMinutes;

  Map<String, dynamic> toJson() => {
        'campusId': campusId,
        'filterByCampus': filterByCampus,
        'pickupStop': pickupStop,
        'dropStop': dropStop,
        'preferredStartMinutes': preferredStartMinutes,
        'preferredEndMinutes': preferredEndMinutes,
        'rideType': rideType.name,
        'travelDays': travelDays,
        'alternativeWindowMinutes': alternativeWindowMinutes,
      };
}

class MatchResult {
  MatchResult({
    required this.kind,
    required this.ride,
    required this.pickupStop,
    required this.dropStop,
    required this.pickupMinutes,
    required this.matchingDays,
    required this.unmatchedDays,
    required this.availableSeatsByDay,
    required this.explanations,
    required this.adjustmentNotes,
    required this.usesNearbyStop,
    required this.requestedOriginalPickup,
    required this.minutesDelta,
  });

  final MatchKind kind;
  final RideWithStops ride;
  final String pickupStop;
  final String dropStop;
  final int pickupMinutes;
  final List<String> matchingDays;
  final List<String> unmatchedDays;
  final Map<String, int> availableSeatsByDay;
  final List<String> explanations;
  final List<String> adjustmentNotes;
  final bool usesNearbyStop;
  final String requestedOriginalPickup;
  final int minutesDelta;

  factory MatchResult.fromJson(Map<String, dynamic> j) => MatchResult(
        kind: _parseMatchKind(j['kind']),
        ride: RideWithStops.fromJson(j['ride'] as Map<String, dynamic>),
        pickupStop: j['pickupStop'] as String,
        dropStop: j['dropStop'] as String,
        pickupMinutes: j['pickupMinutes'] as int,
        matchingDays: (j['matchingDays'] as List).cast<String>(),
        unmatchedDays: (j['unmatchedDays'] as List).cast<String>(),
        availableSeatsByDay: (j['availableSeatsByDay'] as Map).map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
        explanations: (j['explanations'] as List).cast<String>(),
        adjustmentNotes: (j['adjustmentNotes'] as List).cast<String>(),
        usesNearbyStop: (j['usesNearbyStop'] as bool?) ?? false,
        requestedOriginalPickup: j['requestedOriginalPickup'] as String,
        minutesDelta: j['minutesDelta'] as int,
      );
}

class RideSearchResponse {
  RideSearchResponse({required this.exactMatches, required this.hasExactMatches, required this.alternativeCount, required this.message});
  final List<MatchResult> exactMatches;
  final bool hasExactMatches;
  final int alternativeCount;
  final String message;

  factory RideSearchResponse.fromJson(Map<String, dynamic> j) => RideSearchResponse(
        exactMatches: (j['exactMatches'] as List).map((e) => MatchResult.fromJson(e as Map<String, dynamic>)).toList(),
        hasExactMatches: (j['hasExactMatches'] as bool?) ?? false,
        alternativeCount: (j['alternativeCount'] as int?) ?? 0,
        message: j['message'] as String,
      );
}

class MakeMyMatchResponse {
  MakeMyMatchResponse({required this.alternatives, required this.hasAlternatives, required this.message});
  final List<MatchResult> alternatives;
  final bool hasAlternatives;
  final String message;

  factory MakeMyMatchResponse.fromJson(Map<String, dynamic> j) => MakeMyMatchResponse(
        alternatives: (j['alternatives'] as List).map((e) => MatchResult.fromJson(e as Map<String, dynamic>)).toList(),
        hasAlternatives: (j['hasAlternatives'] as bool?) ?? false,
        message: j['message'] as String,
      );
}

class RideRequest {
  RideRequest({
    this.id,
    required this.rideId,
    required this.riderProfileId,
    required this.driverProfileId,
    required this.riderName,
    required this.driverName,
    required this.campusId,
    required this.pickupStop,
    required this.dropStop,
    required this.pickupMinutes,
    required this.travelDay,
    required this.tripDate,
    required this.rideType,
    required this.status,
    required this.isAlternative,
    this.alternativeNote,
    required this.driverMarkedComplete,
    required this.riderMarkedComplete,
    required this.pointsAwarded,
    required this.updatedAt,
  });

  final int? id;
  final int rideId;
  final int riderProfileId;
  final int driverProfileId;
  final String riderName;
  final String driverName;
  final int campusId;
  final String pickupStop;
  final String dropStop;
  final int pickupMinutes;
  final String travelDay;
  final String tripDate;
  final RideType rideType;
  final RideRequestStatus status;
  final bool isAlternative;
  final String? alternativeNote;
  final bool driverMarkedComplete;
  final bool riderMarkedComplete;
  final bool pointsAwarded;
  final DateTime updatedAt;

  factory RideRequest.fromJson(Map<String, dynamic> j) => RideRequest(
        id: j['id'] as int?,
        rideId: j['rideId'] as int,
        riderProfileId: j['riderProfileId'] as int,
        driverProfileId: j['driverProfileId'] as int,
        riderName: j['riderName'] as String,
        driverName: j['driverName'] as String,
        campusId: j['campusId'] as int,
        pickupStop: j['pickupStop'] as String,
        dropStop: j['dropStop'] as String,
        pickupMinutes: j['pickupMinutes'] as int,
        travelDay: j['travelDay'] as String,
        tripDate: j['tripDate'] as String,
        rideType: _parseRideType(j['rideType']),
        status: _parseRequestStatus(j['status']),
        isAlternative: (j['isAlternative'] as bool?) ?? false,
        alternativeNote: j['alternativeNote'] as String?,
        driverMarkedComplete: (j['driverMarkedComplete'] as bool?) ?? false,
        riderMarkedComplete: (j['riderMarkedComplete'] as bool?) ?? false,
        pointsAwarded: (j['pointsAwarded'] as bool?) ?? false,
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}

class RewardLedgerEntry {
  RewardLedgerEntry({this.id, required this.profileId, required this.rideRequestId, required this.points, required this.tripDate, required this.reason, required this.awardedAt});
  final int? id;
  final int profileId;
  final int rideRequestId;
  final int points;
  final String tripDate;
  final String reason;
  final DateTime awardedAt;

  factory RewardLedgerEntry.fromJson(Map<String, dynamic> j) => RewardLedgerEntry(
        id: j['id'] as int?,
        profileId: j['profileId'] as int,
        rideRequestId: j['rideRequestId'] as int,
        points: j['points'] as int,
        tripDate: j['tripDate'] as String,
        reason: j['reason'] as String,
        awardedAt: DateTime.parse(j['awardedAt'] as String),
      );
}

class RewardBadgeStatus {
  RewardBadgeStatus({required this.badgeId, required this.title, required this.description, required this.unlocked, required this.currentProgress, required this.targetProgress});
  final String badgeId;
  final String title;
  final String description;
  final bool unlocked;
  final int currentProgress;
  final int targetProgress;

  factory RewardBadgeStatus.fromJson(Map<String, dynamic> j) => RewardBadgeStatus(
        badgeId: j['badgeId'] as String,
        title: j['title'] as String,
        description: j['description'] as String,
        unlocked: (j['unlocked'] as bool?) ?? false,
        currentProgress: j['currentProgress'] as int,
        targetProgress: j['targetProgress'] as int,
      );
}

class StreakRewardSummary {
  StreakRewardSummary({
    required this.profileId,
    required this.currentStreak,
    required this.longestStreak,
    required this.completedRideCount,
    this.mostRecentCompletedDate,
    required this.totalPoints,
    this.nextBadgeTitle,
    required this.nextBadgeCurrent,
    required this.nextBadgeTarget,
    required this.badges,
    required this.recentLedger,
    required this.timezoneLabel,
    required this.disclaimer,
  });

  final int profileId;
  final int currentStreak;
  final int longestStreak;
  final int completedRideCount;
  final String? mostRecentCompletedDate;
  final int totalPoints;
  final String? nextBadgeTitle;
  final int nextBadgeCurrent;
  final int nextBadgeTarget;
  final List<RewardBadgeStatus> badges;
  final List<RewardLedgerEntry> recentLedger;
  final String timezoneLabel;
  final String disclaimer;

  factory StreakRewardSummary.fromJson(Map<String, dynamic> j) => StreakRewardSummary(
        profileId: j['profileId'] as int,
        currentStreak: j['currentStreak'] as int,
        longestStreak: j['longestStreak'] as int,
        completedRideCount: j['completedRideCount'] as int,
        mostRecentCompletedDate: j['mostRecentCompletedDate'] as String?,
        totalPoints: j['totalPoints'] as int,
        nextBadgeTitle: j['nextBadgeTitle'] as String?,
        nextBadgeCurrent: j['nextBadgeCurrent'] as int,
        nextBadgeTarget: j['nextBadgeTarget'] as int,
        badges: (j['badges'] as List).map((e) => RewardBadgeStatus.fromJson(e as Map<String, dynamic>)).toList(),
        recentLedger: (j['recentLedger'] as List).map((e) => RewardLedgerEntry.fromJson(e as Map<String, dynamic>)).toList(),
        timezoneLabel: j['timezoneLabel'] as String,
        disclaimer: j['disclaimer'] as String,
      );
}

class PlannerDayEntry {
  PlannerDayEntry({required this.day, required this.status, required this.statusLabel, required this.summary});
  final String day;
  final PlannerDayStatus status;
  final String statusLabel;
  final String summary;

  factory PlannerDayEntry.fromJson(Map<String, dynamic> j) => PlannerDayEntry(
        day: j['day'] as String,
        status: _parsePlannerStatus(j['status']),
        statusLabel: j['statusLabel'] as String,
        summary: j['summary'] as String,
      );
}

class SavedUnmatchedRequest {
  SavedUnmatchedRequest({
    this.id,
    required this.riderProfileId,
    required this.riderName,
    required this.campusId,
    required this.campusName,
    required this.pickupArea,
    required this.dropStop,
    required this.preferredStartMinutes,
    required this.preferredEndMinutes,
    required this.rideType,
    required this.travelDays,
  });

  final int? id;
  final int riderProfileId;
  final String riderName;
  final int campusId;
  final String campusName;
  final String pickupArea;
  final String dropStop;
  final int preferredStartMinutes;
  final int preferredEndMinutes;
  final RideType rideType;
  final List<String> travelDays;

  factory SavedUnmatchedRequest.fromJson(Map<String, dynamic> j) => SavedUnmatchedRequest(
        id: j['id'] as int?,
        riderProfileId: j['riderProfileId'] as int,
        riderName: j['riderName'] as String,
        campusId: j['campusId'] as int,
        campusName: j['campusName'] as String,
        pickupArea: j['pickupArea'] as String,
        dropStop: j['dropStop'] as String,
        preferredStartMinutes: j['preferredStartMinutes'] as int,
        preferredEndMinutes: j['preferredEndMinutes'] as int,
        rideType: _parseRideType(j['rideType']),
        travelDays: (j['travelDays'] as List).cast<String>(),
      );
}

class AreaDemandSummary {
  AreaDemandSummary({required this.campusId, required this.pickupArea, required this.travelDay, required this.requestCount, required this.summaryText});
  final int campusId;
  final String pickupArea;
  final String travelDay;
  final int requestCount;
  final String summaryText;

  factory AreaDemandSummary.fromJson(Map<String, dynamic> j) => AreaDemandSummary(
        campusId: j['campusId'] as int,
        pickupArea: j['pickupArea'] as String,
        travelDay: j['travelDay'] as String,
        requestCount: j['requestCount'] as int,
        summaryText: j['summaryText'] as String,
      );
}
