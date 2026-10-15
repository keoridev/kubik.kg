import 'package:equatable/equatable.dart';
import '../models/batch_trip.dart';

enum UserRole {
  sellerWorkshop, // Я Цех / Селлер
  porterDriver,   // Я Водитель Портера
}

class CorridorsState extends Equatable {
  final UserRole currentRole;
  final String selectedPickupDistrict;
  final String selectedHubId;
  final List<BatchTrip> liveBatches;
  final bool isLoading;
  final String? errorMessage;
  final bool isBackendSource;

  const CorridorsState({
    required this.currentRole,
    required this.selectedPickupDistrict,
    required this.selectedHubId,
    required this.liveBatches,
    this.isLoading = false,
    this.errorMessage,
    this.isBackendSource = false,
  });

  bool get isSeller => currentRole == UserRole.sellerWorkshop;
  bool get isDriver => currentRole == UserRole.porterDriver;

  CorridorsState copyWith({
    UserRole? currentRole,
    String? selectedPickupDistrict,
    String? selectedHubId,
    List<BatchTrip>? liveBatches,
    bool? isLoading,
    String? errorMessage,
    bool? isBackendSource,
    bool clearError = false,
  }) {
    return CorridorsState(
      currentRole: currentRole ?? this.currentRole,
      selectedPickupDistrict: selectedPickupDistrict ?? this.selectedPickupDistrict,
      selectedHubId: selectedHubId ?? this.selectedHubId,
      liveBatches: liveBatches ?? this.liveBatches,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isBackendSource: isBackendSource ?? this.isBackendSource,
    );
  }

  @override
  List<Object?> get props => [
        currentRole,
        selectedPickupDistrict,
        selectedHubId,
        liveBatches,
        isLoading,
        errorMessage,
        isBackendSource,
      ];
}
