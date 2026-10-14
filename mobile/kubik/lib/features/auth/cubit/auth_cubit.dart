import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/auth_user.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(AuthState.initial());

  void showWelcome() {
    emit(AuthState.unauthenticated());
  }

  void loginAsWorkshopDemo() {
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: AuthUser.demoWorkshop,
      errorMessage: null,
    ));
  }

  void loginAsDriverDemo() {
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: AuthUser.demoDriver,
      errorMessage: null,
    ));
  }

  void registerWorkshop({
    required String workshopName,
    required String ownerName,
    required String phone,
    required String district,
    required String address,
  }) {
    final user = AuthUser(
      id: 'ws-${DateTime.now().millisecondsSinceEpoch}',
      role: UserRole.workshop,
      workshop: WorkshopProfile(
        workshopName: workshopName.trim().isEmpty ? 'Мой швейный цех' : workshopName.trim(),
        ownerName: ownerName.trim().isEmpty ? 'Руководитель' : ownerName.trim(),
        phone: phone.trim().isEmpty ? '+996 555 000 000' : phone.trim(),
        district: district,
        address: address.trim().isEmpty ? 'ул. Лермонтова, г. Бишкек' : address.trim(),
      ),
    );

    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
      errorMessage: null,
    ));
  }

  void registerDriver({
    required String fullName,
    required String phone,
    required String truckModel,
    required String plateNumber,
  }) {
    final user = AuthUser(
      id: 'drv-${DateTime.now().millisecondsSinceEpoch}',
      role: UserRole.driver,
      driver: DriverProfile(
        fullName: fullName.trim().isEmpty ? 'Водитель Портера' : fullName.trim(),
        phone: phone.trim().isEmpty ? '+996 700 000 000' : phone.trim(),
        truckModel: truckModel.trim().isEmpty ? 'Hyundai Porter II' : truckModel.trim(),
        plateNumber: plateNumber.trim().isEmpty ? '01KG 000 AA' : plateNumber.trim().toUpperCase(),
      ),
    );

    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: user,
      errorMessage: null,
    ));
  }

  void loginWorkshop({required String phone, required String password}) {
    // Демо-аутентификация
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: AuthUser(
        id: 'ws-${DateTime.now().millisecondsSinceEpoch}',
        role: UserRole.workshop,
        workshop: WorkshopProfile(
          workshopName: 'Швейный цех "Айпери"',
          ownerName: 'Айпери Жумабекова',
          phone: phone,
          district: 'Район ТЭЦ',
          address: 'ул. Лермонтова / ТЭЦ',
        ),
      ),
      errorMessage: null,
    ));
  }

  void loginDriver({required String phone, required String password}) {
    // Демо-аутентификация
    emit(state.copyWith(
      status: AuthStatus.authenticated,
      user: AuthUser(
        id: 'drv-${DateTime.now().millisecondsSinceEpoch}',
        role: UserRole.driver,
        driver: DriverProfile(
          fullName: 'Азамат Касымов',
          phone: phone,
          truckModel: 'Hyundai Porter II',
          plateNumber: '01KG 774 AB',
        ),
      ),
      errorMessage: null,
    ));
  }

  void switchRole(UserRole targetRole) {
    if (targetRole == UserRole.workshop) {
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: AuthUser.demoWorkshop,
      ));
    } else {
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: AuthUser.demoDriver,
      ));
    }
  }

  void logout() {
    emit(AuthState.unauthenticated());
  }
}
