import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/corridors_repository.dart';
import 'corridors_state.dart';

class CorridorsCubit extends Cubit<CorridorsState> {
  final CorridorsRepository? repository;

  CorridorsCubit({this.repository}) : super(_initialState());

  static CorridorsState _initialState() {
    return const CorridorsState(
      currentRole: UserRole.sellerWorkshop,
      selectedPickupDistrict: 'Мой цех: район ТЭЦ',
      selectedHubId: 'wb',
      liveBatches: CorridorsRepository.mockBatches,
    );
  }

  void switchRole(UserRole role) {
    emit(state.copyWith(currentRole: role));
  }

  void selectDistrict(String district) {
    emit(state.copyWith(selectedPickupDistrict: district));
    loadBatches();
  }

  void selectHub(String hubId) {
    emit(state.copyWith(selectedHubId: hubId));
    loadBatches();
  }

  Future<void> loadBatches() async {
    if (repository == null) return;

    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final batches = await repository!.getLiveBatches(
        hubId: state.selectedHubId,
        district: state.selectedPickupDistrict,
      );
      final isBackend = repository!.getMode().isBackend;
      emit(state.copyWith(
        liveBatches: batches,
        isLoading: false,
        isBackendSource: isBackend,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'Не удалось загрузить рейсы: $e',
      ));
    }
  }

  Future<void> refresh() => loadBatches();
}
