import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/cargo_bay/data/cargo_bay_repository.dart';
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
        CargoBayRepository? repo;
        try {
          repo = context.read<CargoBayRepository>();
        } catch (_) {}

        if (repo != null) {
          try {
            await repo.submitBooking(
              tripId: state.batchTrip.id,
              slotCodes: state.selectedSlotIds,
              unitType: state.unitType.name,
              unitsCount: state.selectedSlotsCount * state.unitType.unitsPerSlot,
              workshopName: 'Швейный цех "Айпери"',
            );
          } catch (e) {
            debugPrint('Booking submit notice: $e');
          }
        }

        if (context.mounted) {
          context.push(
            '/tracking-qr',
            extra: {
              'batchTrip': state.batchTrip,
              'bookedSlots': state.selectedSlotIds,
              'paidAmountSom': state.totalCalculatedPriceSom,
              'savedSom': state.savedSom,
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

    return BlocProvider(
      create: (_) => CargoBayCubit(batchTrip, repo),
      child: BlocBuilder<CargoBayCubit, CargoBayState>(
        builder: (context, state) {
          final cubit = context.read<CargoBayCubit>();

          return Scaffold(
            backgroundColor: AppColors.background,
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
                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Three Large Packaging Buttons
                  Row(
                    children: [
                      _buildPackagingTypeCard(
                        type: CargoUnitType.bags,
                        icon: Icons.shopping_bag_outlined,
                        label: 'Мешки (Баулы)',
                        isSelected: state.unitType == CargoUnitType.bags,
                        onTap: () => cubit.selectUnitType(CargoUnitType.bags),
                      ),
                      const SizedBox(width: 8),
                      _buildPackagingTypeCard(
                        type: CargoUnitType.boxes,
                        icon: Icons.inventory_2_outlined,
                        label: 'Коробки WB',
                        isSelected: state.unitType == CargoUnitType.boxes,
                        onTap: () => cubit.selectUnitType(CargoUnitType.boxes),
                      ),
                      const SizedBox(width: 8),
                      _buildPackagingTypeCard(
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.border),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Количество груза',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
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
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.border),
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.remove_rounded,
                                    size: 26,
                                    color: AppColors.textPrimary,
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
                                    style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.textPrimary,
                                      letterSpacing: -0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    state.slotsSummaryLabel,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.electricBlueDark,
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
                                    color: AppColors.electricBlue,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.electricBlue.withValues(alpha: 0.35),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 26,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(color: AppColors.border, height: 1),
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
                              color: AppColors.electricBlueLight,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.electricBlue.withValues(alpha: 0.3),
                                width: 1.2,
                              ),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.auto_awesome, color: AppColors.electricBlue, size: 18),
                                SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    'Посчитать мешки по фото (AI)',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.electricBlueDark,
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_rounded, size: 20, color: AppColors.emerald),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Швейный пулинг: платите только за свои мешки вместо оплаты пустого Портера',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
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
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: state.driverAssistance ? AppColors.electricBlue : AppColors.border,
                        width: state.driverAssistance ? 1.5 : 1.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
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
                        activeThumbColor: AppColors.electricBlue,
                        activeTrackColor: AppColors.electricBlueLight,
                        secondary: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: state.driverAssistance ? AppColors.electricBlueLight : AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.accessibility_new_rounded,
                            color: state.driverAssistance ? AppColors.electricBlue : AppColors.textSecondary,
                            size: 22,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                        title: const Text(
                          'Помощь водителя в погрузке (+150 сом)',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: const Text(
                          'Спустить мешки со 2 этажа к машине',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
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
            bottomSheet: Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
                border: const Border(top: BorderSide(color: AppColors.border, width: 1.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    // Strikethrough Whole Porter & Final Price
                    Expanded(
                      flex: 4,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Весь Портер: 1 300 сом',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                              decoration: TextDecoration.lineThrough,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              children: [
                                Text(
                                  '${state.totalCalculatedPriceSom} сом',
                                  style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.emeraldLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Выгода ${state.savedSom} с',
                                    style: const TextStyle(
                                      color: AppColors.emeraldDark,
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
                          backgroundColor: AppColors.electricBlue,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.border,
                          minimumSize: const Size.fromHeight(50),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Оплатить через MBank / QR',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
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
              color: isSelected ? AppColors.electricBlueLight : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.electricBlue : AppColors.border,
                width: isSelected ? 2.0 : 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: isSelected
                      ? AppColors.electricBlue.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.02),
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
                  color: isSelected ? AppColors.electricBlue : AppColors.textSecondary,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? AppColors.electricBlueDark : AppColors.textPrimary,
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
