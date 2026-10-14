import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit() : super(_initialState());

  static ProfileState _initialState() {
    return const ProfileState(
      companyName: 'Швейный цех "Бермет"',
      legalForm: 'ИП Садыкова Б. Т.',
      inn: '21405198801024',
      wbSellerId: 'WB-KG-883192',
      contactPhone: '+996 705 981 234',
      savedAddress: 'ул. Мамбетова 24, 2 этаж (вход со двора)',
      defaultDistrict: 'Восток-5',
      totalSavedKgs: 8950,
      totalShipmentsCount: 14,
      notifyBeforeArrival: true,
    );
  }

  void toggleNotify(bool val) {
    emit(state.copyWith(notifyBeforeArrival: val));
  }

  void updateAddress(String address, String district) {
    emit(state.copyWith(
      savedAddress: address,
      defaultDistrict: district,
    ));
  }

  void addSavings(int savings) {
    emit(state.copyWith(
      totalSavedKgs: state.totalSavedKgs + savings,
      totalShipmentsCount: state.totalShipmentsCount + 1,
    ));
  }
}
