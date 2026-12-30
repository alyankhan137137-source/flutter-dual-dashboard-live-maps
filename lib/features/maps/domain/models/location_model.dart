class LocationModel {
  final double latitude;
  final double longitude;
  final double heading;

  LocationModel({
    required this.latitude,
    required this.longitude,
    this.heading = 0.0,
  });

  LocationModel copyWith({
    double? latitude,
    double? longitude,
    double? heading,
  }) {
    return LocationModel(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      heading: heading ?? this.heading,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'heading': heading,
    };
  }

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      latitude: map['latitude']?.toDouble() ?? 0.0,
      longitude: map['longitude']?.toDouble() ?? 0.0,
      heading: map['heading']?.toDouble() ?? 0.0,
    );
  }
}
