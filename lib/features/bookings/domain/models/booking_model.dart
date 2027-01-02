import '../../../maps/domain/models/location_model.dart';

enum BookingStatus {
  requested,
  accepted,
  enRoute,
  arrived,
  inProgress,
  paymentPending,
  completed,
  cancelled
}

enum ServiceType {
  ride,
  delivery
}

enum VehicleCategory {
  standard,
  premium,
  xl,
  bike,
  van
}

class BookingModel {
  final String id;
  final String customerId;
  final String? providerId;
  final BookingStatus status;
  final LocationModel pickupLocation;
  final LocationModel destinationLocation;
  final LocationModel? providerLocation;
  final double distance; // in kilometers
  final double estimatedFare;
  final ServiceType serviceType;
  final VehicleCategory vehicleCategory;
  final DateTime createdAt;
  final DateTime updatedAt;

  BookingModel({
    required this.id,
    required this.customerId,
    this.providerId,
    required this.status,
    required this.pickupLocation,
    required this.destinationLocation,
    this.providerLocation,
    required this.distance,
    required this.estimatedFare,
    required this.serviceType,
    this.vehicleCategory = VehicleCategory.standard,
    required this.createdAt,
    required this.updatedAt,
  });

  BookingModel copyWith({
    String? id,
    String? customerId,
    String? providerId,
    BookingStatus? status,
    LocationModel? pickupLocation,
    LocationModel? destinationLocation,
    LocationModel? providerLocation,
    double? distance,
    double? estimatedFare,
    ServiceType? serviceType,
    VehicleCategory? vehicleCategory,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      providerId: providerId ?? this.providerId,
      status: status ?? this.status,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      destinationLocation: destinationLocation ?? this.destinationLocation,
      providerLocation: providerLocation ?? this.providerLocation,
      distance: distance ?? this.distance,
      estimatedFare: estimatedFare ?? this.estimatedFare,
      serviceType: serviceType ?? this.serviceType,
      vehicleCategory: vehicleCategory ?? this.vehicleCategory,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'providerId': providerId,
      'status': status.name,
      'pickupLocation': pickupLocation.toMap(),
      'destinationLocation': destinationLocation.toMap(),
      'providerLocation': providerLocation?.toMap(),
      'distance': distance,
      'estimatedFare': estimatedFare,
      'serviceType': serviceType.name,
      'vehicleCategory': vehicleCategory.name,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BookingModel(
      id: documentId,
      customerId: map['customerId'] ?? '',
      providerId: map['providerId'],
      status: BookingStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => BookingStatus.requested,
      ),
      pickupLocation: LocationModel.fromMap(map['pickupLocation'] ?? {}),
      destinationLocation: LocationModel.fromMap(map['destinationLocation'] ?? {}),
      providerLocation: map['providerLocation'] != null ? LocationModel.fromMap(map['providerLocation']) : null,
      distance: map['distance']?.toDouble() ?? 0.0,
      estimatedFare: map['estimatedFare']?.toDouble() ?? 0.0,
      serviceType: ServiceType.values.firstWhere(
        (e) => e.name == map['serviceType'],
        orElse: () => ServiceType.ride,
      ),
      vehicleCategory: VehicleCategory.values.firstWhere(
        (e) => e.name == map['vehicleCategory'],
        orElse: () => VehicleCategory.standard,
      ),
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : DateTime.now(),
      updatedAt: map['updatedAt'] != null ? DateTime.parse(map['updatedAt']) : DateTime.now(),
    );
  }
}
