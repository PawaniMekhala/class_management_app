// class HallModel {
//   final int id;
//   final int instituteId;
//   final String name;
//   final String number;
//   final int capacity;
//   final String building;
//   final String floor;
//   final String status;
//   final List<String> facilities;
//   final int weeklyClassCount;

//   const HallModel({
//     required this.id,
//     required this.instituteId,
//     required this.name,
//     required this.number,
//     required this.capacity,
//     required this.building,
//     required this.floor,
//     required this.status,
//     this.facilities = const [],
//     this.weeklyClassCount = 0,
//   });

//   HallModel copyWith({
//     int? id,
//     String? name,
//     String? number,
//     int? capacity,
//     String? building,
//     String? floor,
//     String? status,
//     List<String>? facilities,
//     int? weeklyClassCount,
//   }) {
//     return HallModel(
//       id: id ?? this.id,
//       instituteId: instituteId,
//       name: name ?? this.name,
//       number: number ?? this.number,
//       capacity: capacity ?? this.capacity,
//       building: building ?? this.building,
//       floor: floor ?? this.floor,
//       status: status ?? this.status,
//       facilities: facilities ?? this.facilities,
//       weeklyClassCount: weeklyClassCount ?? this.weeklyClassCount,
//     );
//   }

//   factory HallModel.fromJson(Map<String, dynamic> json) {
//     return HallModel(
//       id: (json['id'] as num).toInt(),
//       instituteId: (json['institute_id'] as num).toInt(),
//       name: json['name'] as String,
//       number: json['number'] as String,
//       capacity: (json['capacity'] as num).toInt(),
//       building: json['building'] as String,
//       floor: json['floor'] as String,
//       status: json['status'] as String,
//       facilities: (json['facilities'] as List<dynamic>? ?? [])
//           .map((item) => item.toString())
//           .toList(),
//       weeklyClassCount: (json['weekly_class_count'] as num?)?.toInt() ?? 0,
//     );
//   }

//   Map<String, dynamic> toJson() {
//     return {
//       'name': name,
//       'number': number,
//       'capacity': capacity,
//       'building': building,
//       'floor': floor,
//       'status': status,
//       'facilities': facilities,
//     };
//   }
// }

class HallFacilityModel {
  final String facilityType;
  final String? customName;
  final int quantity;
  final bool isWorking;

  const HallFacilityModel({
    required this.facilityType,
    this.customName,
    this.quantity = 1,
    this.isWorking = true,
  });

  factory HallFacilityModel.fromJson(Map<String, dynamic> json) {
    return HallFacilityModel(
      facilityType: json['facilityType'] as String? ?? '',
      customName: json['customName'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      isWorking: json['isWorking'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'facilityType': facilityType,
      if (customName != null && customName!.isNotEmpty)
        'customName': customName,
      'quantity': quantity,
      'isWorking': isWorking,
    };
  }
}

class HallModel {
  final String id;
  final int instituteId;
  final String name;
  final String number;
  final int capacity;
  final String building;
  final String floor;
  final String status;
  final List<HallFacilityModel> facilities;
  final int activeScheduleCount;
  final int upcomingSessionCount;

  const HallModel({
    required this.id,
    required this.instituteId,
    required this.name,
    required this.number,
    required this.capacity,
    required this.building,
    required this.floor,
    required this.status,
    this.facilities = const [],
    this.activeScheduleCount = 0,
    this.upcomingSessionCount = 0,
  });

  HallModel copyWith({
    String? id,
    String? name,
    String? number,
    int? capacity,
    String? building,
    String? floor,
    String? status,
    List<HallFacilityModel>? facilities,
    int? activeScheduleCount,
    int? upcomingSessionCount,
  }) {
    return HallModel(
      id: id ?? this.id,
      instituteId: instituteId,
      name: name ?? this.name,
      number: number ?? this.number,
      capacity: capacity ?? this.capacity,
      building: building ?? this.building,
      floor: floor ?? this.floor,
      status: status ?? this.status,
      facilities: facilities ?? this.facilities,
      activeScheduleCount: activeScheduleCount ?? this.activeScheduleCount,
      upcomingSessionCount: upcomingSessionCount ?? this.upcomingSessionCount,
    );
  }

  factory HallModel.fromJson(Map<String, dynamic> json) {
    return HallModel(
      id: json['id']?.toString() ?? '',
      instituteId: (json['instituteId'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      number: json['hallNumber'] as String? ?? '',
      capacity: (json['seatingCapacity'] as num?)?.toInt() ?? 0,
      building: json['building'] as String? ?? '',
      floor: json['floor'] as String? ?? '',
      status: json['status'] as String? ?? 'Active',
      facilities: (json['facilities'] as List<dynamic>? ?? [])
          .map(
            (item) => HallFacilityModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      activeScheduleCount: (json['activeScheduleCount'] as num?)?.toInt() ?? 0,
      upcomingSessionCount:
          (json['upcomingSessionCount'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'hallNumber': number,
      'seatingCapacity': capacity,
      'building': building,
      'floor': floor,
      'status': status,
      'facilities': facilities.map((item) => item.toJson()).toList(),
    };
  }
}
