import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kubik/core/network/api_client.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/cargo_bay/data/cargo_bay_repository.dart';
import 'package:kubik/features/corridors/cubit/corridors_cubit.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_cubit.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_state.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';
import 'package:kubik/features/cargo_bay/presentation/widgets/truck_bay_blueprint.dart';
import 'package:kubik/features/cargo_bay/presentation/widgets/elqr_payment_sheet.dart';
import 'package:kubik/features/cargo_bay/presentation/widgets/ai_cargo_scanner_sheet.dart';

class CargoBayScreen extends StatelessWidget {
  final BatchTrip? batchTrip;

  const CargoBayScreen({
    super.key,
    this.batchTrip,
  });

  void _onPayPressed(BuildContext context, CargoBayState state) {
    if (!state.hasSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, выберите хотя бы один свободный слот в кузове'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    ElqrPaymentSheet.show(
      context: context,
      totalAmountSom: state.totalCalculatedPriceSom,
      slotsCount: state.selectedSlotsCount,
      onPaymentCompleted: () async {
        final cubit = context.read<CargoBayCubit>();
        final messenger = ScaffoldMessenger.of(context);
        CargoBayRepository? repo;
        try {
          repo = context.read<CargoBayRepository>();
        } catch (_) {}

        Map<String, dynamic>? order;
        if (repo != null) {
          try {
            order = await repo.submitBooking(
              tripId: state.batchTrip.id,
              slotCodes: state.selectedSlotIds,
              unitType: state.unitType.name,
              unitsCount: state.cargoCount,
              workshopName: 'Швейный цех "Айпери"',
            );
          } catch (e) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  e is ApiException
                      ? 'Место не забронировано. ${e.message}'
                      : 'Место не забронировано: нет связи с сервером. Попробуйте ещё раз.',
                ),
                backgroundColor: Colors.redAccent,
              ),
            );
            // Показываем актуальную занятость: место могли занять секунду назад
            if (!cubit.isClosed) await cubit.loadSlots();
            return;
          }
        }

        if (context.mounted) {
          context.push(
            '/tracking-qr',
            extra: {
              'batchTrip': state.batchTrip,
              'bookedSlots': state.selectedSlotIds,
              // Цена с сервера важнее локального расчёта
              'paidAmountSom': (order?['total_price_som'] as num?)?.toInt() ??
                  state.totalCalculatedPriceSom,
              'savedSom':
                  (order?['saved_som'] as num?)?.toInt() ?? state.savedSom,
              if (order != null) ...{
                'pinCode': order['pin_code']?.toString(),
                'qrCodeHash': order['qr_code_hash']?.toString(),
                'isDemo': order['is_mock'] == true,
              },
            },
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    CargoBayRepository? repo;
    try {
      repo = context.read<CargoBayRepository>();
    } catch (_) {}

    // Вкладка «Кузов» открывается без рейса: берем первый из загруженных, а не демо-номер
    BatchTrip? trip = batchTrip;
    if (trip == null) {
      try {
        trip = context.read<CorridorsCubit>().state.liveBatches.firstOrNull;
      } catch (_) {}
    }

    return BlocProvider(
      create: (_) => CargoBayCubit(trip, repo),
      child: BlocBuilder<CargoBayCubit, CargoBayState>(
        builder: (context, state) {
          final cubit = context.read<CargoBayCubit>();

          return Scaffold(
            appBar: AppBar(
              titleSpacing: 16,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Кузов Porter',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${state.batchTrip.truckModel} • Выезд: ${state.batchTrip.departureTime}',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondaryOf(context), fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Three Large Packaging Buttons
                  Row(
                    children: [
                      _buildPackagingTypeCard(
                        context: context,
                        type: CargoUnitType.bags,
                        icon: Icons.shopping_bag_outlined,
                        label: 'Мешки (Баулы)',
                        isSelected: state.unitType == CargoUnitType.bags,
                        onTap: () => cubit.selectUnitType(CargoUnitType.bags),
                      ),
                      const SizedBox(width: 8),
                      _buildPackagingTypeCard(
                        context: context,
                        type: CargoUnitType.boxes,
                        icon: Icons.inventory_2_outlined,
                        label: 'Коробки WB',
                        isSelected: state.unitType == CargoUnitType.boxes,
                        onTap: () => cubit.selectUnitType(CargoUnitType.boxes),
                      ),
                      const SizedBox(width: 8),
                      _buildPackagingTypeCard(
                        context: context,
                        type: CargoUnitType.rolls,
                        icon: Icons.view_agenda_outlined,
                        label: 'Рулоны ткани',
                        isSelected: state.unitType == CargoUnitType.rolls,
                        onTap: () => cubit.selectUnitType(CargoUnitType.rolls),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // 2. Large Interactive Quantity Counter Card
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.borderOf(context)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: AppColors.isDark(context) ? 0.2 : 0.03),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Количество груза',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondaryOf(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Minus Button
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: cubit.decrementCargo,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceRaisedOf(context),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.borderOf(context)),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.remove_rounded,
                                    size: 26,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                ),
                              ),
                            ),

                            // Quantity Display
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    state.cargoCountLabel,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimaryOf(context),
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    state.slotsSummaryLabel,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryOf(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Plus Button
                            Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: cubit.incrementCargo,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryOf(context),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryOf(context).withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.add_rounded,
                                    size: 26,
                                    color: AppColors.isDark(context) ? const Color(0xFF0F172A) : Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Divider(color: AppColors.borderOf(context), height: 1),
                        const SizedBox(height: 10),

                        // AI Bag Counter Button
                        InkWell(
                          onTap: () {
                            AiCargoScannerSheet.show(
                              context,
                              onApplyCount: (newCount) => cubit.setCargoCount(newCount),
                            );
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.primaryLightOf(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.primaryOf(context).withValues(alpha: 0.3),
                                width: 1.2,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.auto_awesome, color: AppColors.primaryOf(context), size: 18),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Посчитать мешки по фото (AI)',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.primaryOf(context),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Porter Truck Bed Schematic (6 sections)
                  TruckBayBlueprint(
                    slots: state.slots,
                    unitType: state.unitType,
                    driverName: state.batchTrip.driverName,
                    driverRating: state.batchTrip.driverRating,
                    onSlotTapped: (slotId) => cubit.toggleSlot(slotId),
                  ),
                  const SizedBox(height: 14),

                  // 4. Volume economy hint
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.borderOf(context)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.verified_rounded, size: 20, color: AppColors.emeraldOf(context)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Швейный пулинг: платите только за свои мешки вместо оплаты пустого Портера',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryOf(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // 5. Driver loading assistance toggle (+150 сом)
                  Container(
                    margin: const EdgeInsets.only(top: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceOf(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: state.driverAssistance ? AppColors.primaryOf(context) : AppColors.borderOf(context),
                        width: state.driverAssistance ? 1.5 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: AppColors.isDark(context) ? 0.2 : 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(18),
                      child: SwitchListTile(
                        value: state.driverAssistance,
                        onChanged: (val) => cubit.toggleDriverAssistance(val),
                        activeThumbColor: AppColors.primaryOf(context),
                        activeTrackColor: AppColors.primaryLightOf(context),
                        secondary: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: state.driverAssistance ? AppColors.primaryLightOf(context) : AppColors.surfaceRaisedOf(context),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.accessibility_new_rounded,
                            color: state.driverAssistance ? AppColors.primaryOf(context) : AppColors.textSecondaryOf(context),
                            size: 22,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        title: Text(
                          'Помощь водителя в погрузке (+150 сом)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimaryOf(context),
                          ),
                        ),
                        subtitle: Text(
                          'Спустить мешки со 2 этажа к машине',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondaryOf(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 5. Bottom Large Pricing & MBank / QR Payment Panel
            bottomNavigationBar: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(top: BorderSide(color: AppColors.borderOf(context), width: 1.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: AppColors.isDark(context) ? 0.3 : 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    // Strikethrough Whole Porter & Final Price
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Весь Портер: 1 300 сом',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textMutedOf(context),
                              decoration: TextDecoration.lineThrough,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 1),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  '${state.totalCalculatedPriceSom} сом',
                                  style: TextStyle(
                                    color: AppColors.textPrimaryOf(context),
                                    fontSize: 22,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.emeraldLightOf(context),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Выгода ${state.savedSom} с',
                                    style: TextStyle(
                                      color: AppColors.emeraldOf(context),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Big Electric Blue Payment Button
                    Expanded(
                      flex: 5,
                      child: ElevatedButton(
                        onPressed: state.hasSelection ? () => _onPayPressed(context, state) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryOf(context),
                          foregroundColor: AppColors.isDark(context) ? const Color(0xFF0F172A) : Colors.white,
                          disabledBackgroundColor: AppColors.borderOf(context),
                          minimumSize: const Size.fromHeight(50),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Оплатить через MBank / QR',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.isDark(context) ? const Color(0xFF0F172A) : Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPackagingTypeCard({
    required BuildContext context,
    required CargoUnitType type,
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryLightOf(context) : AppColors.surfaceOf(context),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.primaryOf(context) : AppColors.borderOf(context),
                width: isSelected ? 2.0 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? AppColors.primaryOf(context).withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: AppColors.isDark(context) ? 0.2 : 0.02),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: isSelected ? AppColors.primaryOf(context) : AppColors.textSecondaryOf(context),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? AppColors.primaryOf(context) : AppColors.textPrimaryOf(context),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
