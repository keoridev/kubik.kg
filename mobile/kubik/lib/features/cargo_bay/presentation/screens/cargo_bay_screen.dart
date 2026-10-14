import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/corridors/models/batch_trip.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_cubit.dart';
import 'package:kubik/features/cargo_bay/cubit/cargo_bay_state.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';
import 'package:kubik/features/cargo_bay/presentation/widgets/truck_bay_blueprint.dart';
import 'package:kubik/features/cargo_bay/presentation/widgets/elqr_payment_sheet.dart';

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
      onPaymentCompleted: () {
        context.push(
          '/tracking-qr',
          extra: {
            'batchTrip': state.batchTrip,
            'bookedSlots': state.selectedSlotIds,
            'paidAmountSom': state.totalCalculatedPriceSom,
            'savedSom': state.savedSom,
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CargoBayCubit(batchTrip),
      child: BlocBuilder<CargoBayCubit, CargoBayState>(
        builder: (context, state) {
          final cubit = context.read<CargoBayCubit>();

          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Выбор слотов в кузове',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  Text(
                    '${state.batchTrip.truckModel} • Рейс ${state.batchTrip.id}',
                    style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                  ),
                ],
              ),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.emerald.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircleAvatar(radius: 4, backgroundColor: AppColors.emerald),
                      const SizedBox(width: 6),
                      Text(
                        'Выезд: ${state.batchTrip.departureTime}',
                        style: const TextStyle(
                          color: AppColors.emeraldDark,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 140),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Sleek Packaging Selector
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: CargoUnitType.values.map((type) {
                        final isSelected = state.unitType == type;
                        return Expanded(
                          child: InkWell(
                            onTap: () => cubit.selectUnitType(type),
                            borderRadius: BorderRadius.circular(10),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.darkBlock : Colors.transparent,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      type == CargoUnitType.bags
                                          ? Icons.backpack_outlined
                                          : type == CargoUnitType.boxes
                                              ? Icons.inventory_2_outlined
                                              : Icons.swap_calls_outlined,
                                      size: 16,
                                      color: isSelected ? AppColors.emerald : AppColors.textSecondary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          type.title,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                            color: isSelected ? Colors.white : AppColors.darkBlock,
                                          ),
                                          maxLines: 1,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // 2. Blueprint Schematic of Cargo Bay
                  TruckBayBlueprint(
                    slots: state.slots,
                    unitType: state.unitType,
                    driverName: state.batchTrip.driverName,
                    driverRating: state.batchTrip.driverRating,
                    onSlotTapped: (slotId) => cubit.toggleSlot(slotId),
                  ),
                  const SizedBox(height: 14),

                  // 3. Subtle volume discount reminder
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.percent_rounded, size: 16, color: AppColors.emeraldDark),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Скидка -50 сом за каждый дополнительный слот в рейсе',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.darkBlock,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // 3. Bottom Minimalist Dark Bar
            bottomSheet: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
              decoration: const BoxDecoration(
                color: AppColors.darkBlock,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              state.selectedSlotsCount > 0
                                  ? '${state.selectedSlotsCount} слота • ${state.totalCalculatedPriceSom} сом'
                                  : 'Выберите слот',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (state.hasSelection)
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Экономия ${state.savedSom} сом',
                                style: const TextStyle(
                                  color: AppColors.emerald,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: state.hasSelection ? () => _onPayPressed(context, state) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emerald,
                          disabledBackgroundColor: AppColors.borderDark,
                          minimumSize: const Size.fromHeight(46),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: const FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'Оплатить MBank / ELQR',
                            style: TextStyle(
                              fontSize: 13,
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
}
