/// Pure-Dart JSON models for the Commute IQ REST backend.
enum RideType { car, bike }
enum UserRoleMode { driver, rider, both }
enum RideRequestStatus { pending, confirmed, declined, completed }
enum MatchKind { exact, alternative }
enum PlannerDayStatus { confirmed, pending, available, alternative, noMatch, unselected }

class CommuteApiException implements Exception {
  CommuteApiException(this.message, {this.code = 'BAD_REQUEST', this.statusCode = 400});
  final String message;
  final String code;
  final int statusCode;
  @override
  String toString() => message;
}

RideType parseRideType(dynamic v) =>
    v.toString().toLowerCase() == 'bike' ? RideType.bike : RideType.car;

UserRoleMode parseRoleMode(dynamic v) {
  switch (v.toString().toLowerCase()) {
    case 'driver':
      return UserRoleMode.driver;
    case 'both':
      return UserRoleMode.both;
    default:
      return UserRoleMode.rider;
  }
}

RideRequestStatus parseRequestStatus(dynamic v) {
  switch (v.toString().toLowerCase()) {
    case 'confirmed':
      return RideRequestStatus.confirmed;
    case 'declined':
      return RideRequestStatus.declined;
    case 'completed':
      return RideRequestStatus.completed;
    default:
      return RideRequestStatus.pending;
  }
}

class Campus {
  Campus({
    required this.id,
    required this.code,
    required this.name,
    required this.city,
    this.isDemo = true,
  });

  final int id;
  final String code;
  final String name;
  final String city;
  final bool isDemo;

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'city': city,
        'isDemo': isDemo,
      };

  factory Campus.fromJson(Map<String, dynamic> j) => Campus(
        id: j['id'] as int,
        code: j['code'] as String,
        name: j['name'] as String,
        city: j['city'] as String,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class CampusStop {
  CampusStop({
    required this.id,
    required this.campusId,
    required this.stopName,
    required this.areaGroup,
    required this.sortOrder,
    this.isDemo = true,
  });

  final int id;
  final int campusId;
  final String stopName;
  final String areaGroup;
  final int sortOrder;
  final bool isDemo;

  Map<String, dynamic> toJson() => {
        'id': id,
        'campusId': campusId,
        'stopName': stopName,
        'areaGroup': areaGroup,
        'sortOrder': sortOrder,
        'isDemo': isDemo,
      };

  factory CampusStop.fromJson(Map<String, dynamic> j) => CampusStop(
        id: j['id'] as int,
        campusId: j['campusId'] as int,
        stopName: j['stopName'] as String,
        areaGroup: j['areaGroup'] as String,
        sortOrder: j['sortOrder'] as int,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class NearbyStopPair {
  NearbyStopPair({
    required this.id,
    required this.campusId,
    required this.stopName,
    required this.nearbyStopName,
    required this.note,
    this.isDemo = true,
  });

  final int id;
  final int campusId;
  final String stopName;
  final String nearbyStopName;
  final String note;
  final bool isDemo;

  Map<String, dynamic> toJson() => {
        'id': id,
        'campusId': campusId,
        'stopName': stopName,
        'nearbyStopName': nearbyStopName,
        'note': note,
        'isDemo': isDemo,
      };

  factory NearbyStopPair.fromJson(Map<String, dynamic> j) => NearbyStopPair(
        id: j['id'] as int,
        campusId: j['campusId'] as int,
        stopName: j['stopName'] as String,
        nearbyStopName: j['nearbyStopName'] as String,
        note: j['note'] as String,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class DemoProfile {
  DemoProfile({
    required this.id,
    required this.demoKey,
    required this.displayName,
    required this.roleMode,
    required this.campusId,
    required this.campusName,
    required this.departmentLabel,
    required this.vehiclePreference,
    required this.avatarInitials,
    required this.accentHex,
    required this.bioNote,
    this.isDemo = true,
  });

  final int id;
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

  Map<String, dynamic> toJson() => {
        'id': id,
        'demoKey': demoKey,
        'displayName': displayName,
        'roleMode': roleMode.name,
        'campusId': campusId,
        'campusName': campusName,
        'departmentLabel': departmentLabel,
        'vehiclePreference': vehiclePreference?.name,
        'avatarInitials': avatarInitials,
        'accentHex': accentHex,
        'bioNote': bioNote,
        'isDemo': isDemo,
      };

  factory DemoProfile.fromJson(Map<String, dynamic> j) => DemoProfile(
        id: j['id'] as int,
        demoKey: j['demoKey'] as String,
        displayName: j['displayName'] as String,
        roleMode: parseRoleMode(j['roleMode']),
        campusId: j['campusId'] as int,
        campusName: j['campusName'] as String,
        departmentLabel: j['departmentLabel'] as String,
        vehiclePreference: j['vehiclePreference'] == null
            ? null
            : parseRideType(j['vehiclePreference']),
        avatarInitials: j['avatarInitials'] as String,
        accentHex: j['accentHex'] as String,
        bioNote: j['bioNote'] as String,
        isDemo: (j['isDemo'] as bool?) ?? true,
      );
}

class Ride {
  Ride({
    required this.id,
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
    required this.createdAt,
  });

  final int id;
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
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'rideKey': rideKey,
        'driverProfileId': driverProfileId,
        'campusId': campusId,
        'driverName': driverName,
        'campusName': campusName,
        'rideType': rideType.name,
        'totalSeats': totalSeats,
        'recurringDays': recurringDays,
        'notes': notes,
        'isDemo': isDemo,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Ride.fromJson(Map<String, dynamic> j) => Ride(
        id: j['id'] as int,
        rideKey: j['rideKey'] as String,
        driverProfileId: j['driverProfileId'] as int,
        campusId: j['campusId'] as int,
        driverName: j['driverName'] as String,
        campusName: j['campusName'] as String,
        rideType: parseRideType(j['rideType']),
        totalSeats: j['totalSeats'] as int,
        recurringDays: (j['recurringDays'] as List).cast<String>(),
        notes: j['notes'] as String?,
        isDemo: (j['isDemo'] as bool?) ?? true,
        isActive: (j['isActive'] as bool?) ?? true,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}

class RideStop {
  RideStop({
    required this.id,
    required this.rideId,
    required this.stopName,
    required this.stopOrder,
    required this.pickupMinutes,
  });

  final int id;
  final int rideId;
  final String stopName;
  final int stopOrder;
  final int pickupMinutes;

  Map<String, dynamic> toJson() => {
        'id': id,
        'rideId': rideId,
        'stopName': stopName,
        'stopOrder': stopOrder,
        'pickupMinutes': pickupMinutes,
      };

  factory RideStop.fromJson(Map<String, dynamic> j) => RideStop(
        id: j['id'] as int,
        rideId: j['rideId'] as int,
        stopName: j['stopName'] as String,
        stopOrder: j['stopOrder'] as int,
        pickupMinutes: j['pickupMinutes'] as int,
      );
}

class RideWithStops {
  RideWithStops({
    required this.ride,
    required this.stops,
    required this.availableSeatsByDay,
    required this.confirmedCountByDay,
  });

  final Ride ride;
  final List<RideStop> stops;
  final Map<String, int> availableSeatsByDay;
  final Map<String, int> confirmedCountByDay;

  Map<String, dynamic> toJson() => {
        'ride': ride.toJson(),
        'stops': stops.map((s) => s.toJson()).toList(),
        'availableSeatsByDay': availableSeatsByDay,
        'confirmedCountByDay': confirmedCountByDay,
      };
}

class RideRequest {
  RideRequest({
    required this.id,
    required this.requestKey,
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
    this.completedAt,
    required this.updatedAt,
  });

  final int id;
  final String requestKey;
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
  RideRequestStatus status;
  final bool isAlternative;
  final String? alternativeNote;
  bool driverMarkedComplete;
  bool riderMarkedComplete;
  bool pointsAwarded;
  DateTime? completedAt;
  DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestKey': requestKey,
        'rideId': rideId,
        'riderProfileId': riderProfileId,
        'driverProfileId': driverProfileId,
        'riderName': riderName,
        'driverName': driverName,
        'campusId': campusId,
        'pickupStop': pickupStop,
        'dropStop': dropStop,
        'pickupMinutes': pickupMinutes,
        'travelDay': travelDay,
        'tripDate': tripDate,
        'rideType': rideType.name,
        'status': status.name,
        'isAlternative': isAlternative,
        'alternativeNote': alternativeNote,
        'driverMarkedComplete': driverMarkedComplete,
        'riderMarkedComplete': riderMarkedComplete,
        'pointsAwarded': pointsAwarded,
        'completedAt': completedAt?.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory RideRequest.fromJson(Map<String, dynamic> j) => RideRequest(
        id: j['id'] as int,
        requestKey: j['requestKey'] as String,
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
        rideType: parseRideType(j['rideType']),
        status: parseRequestStatus(j['status']),
        isAlternative: (j['isAlternative'] as bool?) ?? false,
        alternativeNote: j['alternativeNote'] as String?,
        driverMarkedComplete: (j['driverMarkedComplete'] as bool?) ?? false,
        riderMarkedComplete: (j['riderMarkedComplete'] as bool?) ?? false,
        pointsAwarded: (j['pointsAwarded'] as bool?) ?? false,
        completedAt: j['completedAt'] == null ? null : DateTime.parse(j['completedAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
      );
}

class RewardLedgerEntry {
  RewardLedgerEntry({
    required this.id,
    required this.profileId,
    required this.rideRequestId,
    required this.points,
    required this.tripDate,
    required this.reason,
    required this.awardedAt,
  });

  final int id;
  final int profileId;
  final int rideRequestId;
  final int points;
  final String tripDate;
  final String reason;
  final DateTime awardedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'profileId': profileId,
        'rideRequestId': rideRequestId,
        'points': points,
        'tripDate': tripDate,
        'reason': reason,
        'awardedAt': awardedAt.toIso8601String(),
      };

  factory RewardLedgerEntry.fromJson(Map<String, dynamic> j) => RewardLedgerEntry(
        id: j['id'] as int,
        profileId: j['profileId'] as int,
        rideRequestId: j['rideRequestId'] as int,
        points: j['points'] as int,
        tripDate: j['tripDate'] as String,
        reason: j['reason'] as String,
        awardedAt: DateTime.parse(j['awardedAt'] as String),
      );
}

class SavedUnmatchedRequest {
  SavedUnmatchedRequest({
    required this.id,
    required this.requestKey,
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
    required this.createdAt,
  });

  final int id;
  final String requestKey;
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
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'requestKey': requestKey,
        'riderProfileId': riderProfileId,
        'riderName': riderName,
        'campusId': campusId,
        'campusName': campusName,
        'pickupArea': pickupArea,
        'dropStop': dropStop,
        'preferredStartMinutes': preferredStartMinutes,
        'preferredEndMinutes': preferredEndMinutes,
        'rideType': rideType.name,
        'travelDays': travelDays,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SavedUnmatchedRequest.fromJson(Map<String, dynamic> j) => SavedUnmatchedRequest(
        id: j['id'] as int,
        requestKey: j['requestKey'] as String,
        riderProfileId: j['riderProfileId'] as int,
        riderName: j['riderName'] as String,
        campusId: j['campusId'] as int,
        campusName: j['campusName'] as String,
        pickupArea: j['pickupArea'] as String,
        dropStop: j['dropStop'] as String,
        preferredStartMinutes: j['preferredStartMinutes'] as int,
        preferredEndMinutes: j['preferredEndMinutes'] as int,
        rideType: parseRideType(j['rideType']),
        travelDays: (j['travelDays'] as List).cast<String>(),
        createdAt: DateTime.parse(j['createdAt'] as String),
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

  factory RideSearchQuery.fromJson(Map<String, dynamic> j) => RideSearchQuery(
        campusId: j['campusId'] as int,
        filterByCampus: (j['filterByCampus'] as bool?) ?? true,
        pickupStop: j['pickupStop'] as String,
        dropStop: j['dropStop'] as String,
        preferredStartMinutes: j['preferredStartMinutes'] as int,
        preferredEndMinutes: j['preferredEndMinutes'] as int,
        rideType: parseRideType(j['rideType']),
        travelDays: (j['travelDays'] as List).cast<String>(),
        alternativeWindowMinutes: (j['alternativeWindowMinutes'] as int?) ?? 15,
      );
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

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        'ride': ride.toJson(),
        'pickupStop': pickupStop,
        'dropStop': dropStop,
        'pickupMinutes': pickupMinutes,
        'matchingDays': matchingDays,
        'unmatchedDays': unmatchedDays,
        'availableSeatsByDay': availableSeatsByDay,
        'explanations': explanations,
        'adjustmentNotes': adjustmentNotes,
        'usesNearbyStop': usesNearbyStop,
        'requestedOriginalPickup': requestedOriginalPickup,
        'minutesDelta': minutesDelta,
      };
}

class RewardBadgeStatus {
  RewardBadgeStatus({
    required this.badgeId,
    required this.title,
    required this.description,
    required this.unlocked,
    required this.currentProgress,
    required this.targetProgress,
  });

  final String badgeId;
  final String title;
  final String description;
  final bool unlocked;
  final int currentProgress;
  final int targetProgress;

  Map<String, dynamic> toJson() => {
        'badgeId': badgeId,
        'title': title,
        'description': description,
        'unlocked': unlocked,
        'currentProgress': currentProgress,
        'targetProgress': targetProgress,
      };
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

  Map<String, dynamic> toJson() => {
        'profileId': profileId,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'completedRideCount': completedRideCount,
        'mostRecentCompletedDate': mostRecentCompletedDate,
        'totalPoints': totalPoints,
        'nextBadgeTitle': nextBadgeTitle,
        'nextBadgeCurrent': nextBadgeCurrent,
        'nextBadgeTarget': nextBadgeTarget,
        'badges': badges.map((b) => b.toJson()).toList(),
        'recentLedger': recentLedger.map((l) => l.toJson()).toList(),
        'timezoneLabel': timezoneLabel,
        'disclaimer': disclaimer,
      };
}

class PlannerDayEntry {
  PlannerDayEntry({
    required this.day,
    required this.status,
    required this.statusLabel,
    required this.summary,
    required this.matchingRideCount,
    required this.pendingCount,
    required this.confirmedCount,
    this.activeRequestId,
    this.pickupStop,
    this.dropStop,
    this.pickupMinutes,
  });

  final String day;
  final PlannerDayStatus status;
  final String statusLabel;
  final String summary;
  final int matchingRideCount;
  final int pendingCount;
  final int confirmedCount;
  final int? activeRequestId;
  final String? pickupStop;
  final String? dropStop;
  final int? pickupMinutes;

  Map<String, dynamic> toJson() => {
        'day': day,
        'status': status.name,
        'statusLabel': statusLabel,
        'summary': summary,
        'matchingRideCount': matchingRideCount,
        'pendingCount': pendingCount,
        'confirmedCount': confirmedCount,
        'activeRequestId': activeRequestId,
        'pickupStop': pickupStop,
        'dropStop': dropStop,
        'pickupMinutes': pickupMinutes,
      };
}

class AreaDemandSummary {
  AreaDemandSummary({
    required this.campusId,
    required this.pickupArea,
    required this.travelDay,
    required this.requestCount,
    required this.summaryText,
  });

  final int campusId;
  final String pickupArea;
  final String travelDay;
  final int requestCount;
  final String summaryText;

  Map<String, dynamic> toJson() => {
        'campusId': campusId,
        'pickupArea': pickupArea,
        'travelDay': travelDay,
        'requestCount': requestCount,
        'summaryText': summaryText,
      };
}
