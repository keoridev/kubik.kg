import 'package:equatable/equatable.dart';

class ProfileState extends Equatable {
  final String companyName;
  final String legalForm;
  final String inn;
  final String wbSellerId;
  final String contactPhone;
  final String savedAddress;
  final String defaultDistrict;
  final int totalSavedKgs;
  final int totalShipmentsCount;
  final bool notifyBeforeArrival;

  const ProfileState({
    required this.companyName,
    required this.legalForm,
    required this.inn,
    required this.wbSellerId,
    required this.contactPhone,
    required this.savedAddress,
    required this.defaultDistrict,
    required this.totalSavedKgs,
    required this.totalShipmentsCount,
    required this.notifyBeforeArrival,
  });

  ProfileState copyWith({
    String? companyName,
    String? legalForm,
    String? inn,
    String? wbSellerId,
    String? contactPhone,
    String? savedAddress,
    String? defaultDistrict,
    int? totalSavedKgs,
    int? totalShipmentsCount,
    bool? notifyBeforeArrival,
  }) {
    return ProfileState(
      companyName: companyName ?? this.companyName,
      legalForm: legalForm ?? this.legalForm,
      inn: inn ?? this.inn,
      wbSellerId: wbSellerId ?? this.wbSellerId,
      contactPhone: contactPhone ?? this.contactPhone,
      savedAddress: savedAddress ?? this.savedAddress,
      defaultDistrict: defaultDistrict ?? this.defaultDistrict,
      totalSavedKgs: totalSavedKgs ?? this.totalSavedKgs,
      totalShipmentsCount: totalShipmentsCount ?? this.totalShipmentsCount,
      notifyBeforeArrival: notifyBeforeArrival ?? this.notifyBeforeArrival,
    );
  }

  @override
  List<Object?> get props => [
        companyName,
        legalForm,
        inn,
        wbSellerId,
        contactPhone,
        savedAddress,
        defaultDistrict,
        totalSavedKgs,
        totalShipmentsCount,
        notifyBeforeArrival,
      ];
}
