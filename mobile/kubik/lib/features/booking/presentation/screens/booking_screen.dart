import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../cubit/booking_cubit.dart';
import '../../cubit/booking_state.dart';
import '../../../tracking/cubit/tracking_cubit.dart';
import '../../../profile/cubit/profile_cubit.dart';
import '../widgets/porter_truck_bed_view.dart';
import '../widgets/savings_banner.dart';
import '../widgets/location_selector_sheet.dart';
import '../widgets/payment_modal_sheet.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late final TextEditingController _addressController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<BookingCubit>();
    _addressController = TextEditingController(text: cubit.state.specificAddress);
    _notesController = TextEditingController(text: cubit.state.cargoNotes);
  }

  @override
  void dispose() {
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onBookPressed(BuildContext context, BookingState state) {
    if (state.selectedSlotNumbers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите хотя бы одну свободную ячейку в кузове Porter'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    PaymentModalSheet.show(
      context: context,
      amountKgs: state.totalPrice,
      slotCount: state.slotCount,
      onPaymentSuccess: (method) async {
        final bookingCubit = context.read<BookingCubit>();
        bookingCubit.selectPaymentMethod(method);
        final order = await bookingCubit.submitBooking();
        if (order != null && context.mounted) {
          context.read<TrackingCubit>().addOrderFromBooking(order);
          context.read<ProfileCubit>().addSavings(order.savings);

          // Navigate to confirmation screen
          context.push('/order-confirmation', extra: order);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BookingCubit, BookingState>(
      builder: (context, BookingState state) {
        final cubit = context.read<BookingCubit>();

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            titleSpacing: 16,
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.darkBlock,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.layers_rounded, color: AppColors.emerald, size: 16),
                        SizedBox(width: 6),
                        Text(
                          'JolCargo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Text(
                      'Бишкек B2B',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: AppColors.emerald),
                    SizedBox(width: 6),
                    Text(
                      '6 Porter на линии',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Savings Value Banner
                SavingsBanner(
                  slotCount: state.slotCount,
                  totalPrice: state.totalPrice,
                  fullPorterPrice: state.fullPorterComparisonPrice,
                  savingsAmount: state.savingsAmount,
                  savingsPercent: state.savingsPercent,
                ),
                const SizedBox(height: 18),

                // Step 1: Locations Card (Pickup & Hub)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.route, color: AppColors.darkBlock, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Маршрут сборного рейса',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Pickup selector
                      _buildRouteTile(
                        icon: Icons.store,
                        iconColor: AppColors.emerald,
                        label: 'ТОЧКА ЗАБОРА (РАЙОН ЦЕХА)',
                        value: state.pickupLocation.name,
                        subvalue: state.pickupLocation.addressHint,
                        badgeText: '~${state.pickupLocation.estimatedPickupMinutes} мин',
                        onTap: () async {
                          final loc = await LocationSelectorSheet.showPickupDistrictPicker(
                            context: context,
                            currentSelection: state.pickupLocation,
                          );
                          if (loc != null) cubit.selectPickupLocation(loc);
                        },
                      ),

                      // Connecting route dotted line
                      Padding(
                        padding: const EdgeInsets.only(left: 20, top: 4, bottom: 4),
                        child: Row(
                          children: [
                            Container(
                              width: 2,
                              height: 24,
                              color: AppColors.border,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                'Прямой сборный рейс без перегрузок',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Destination Hub selector
                      _buildRouteTile(
                        icon: Icons.location_on,
                        iconColor: AppColors.orange,
                        label: 'ХАБ НАЗНАЧЕНИЯ (КУДА СДАЕМ)',
                        value: state.destinationHub.name,
                        subvalue: state.destinationHub.address,
                        badgeText: state.destinationHub.operatingHours,
                        onTap: () async {
                          final hub = await LocationSelectorSheet.showHubPicker(
                            context: context,
                            currentSelection: state.destinationHub,
                          );
                          if (hub != null) cubit.selectDestinationHub(hub);
                        },
                      ),

                      const SizedBox(height: 16),
                      const Divider(height: 1, color: AppColors.border),
                      const SizedBox(height: 14),

                      // Specific address input
                      TextField(
                        controller: _addressController,
                        onChanged: cubit.updateSpecificAddress,
                        decoration: InputDecoration(
                          labelText: 'Точный адрес цеха (этаж, ворота)',
                          hintText: 'ул. Мамбетова 28/2, цех 3 этаж',
                          prefixIcon: const Icon(Icons.pin_drop_outlined, color: AppColors.textSecondary),
                          labelStyle: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Step 2: Cargo Type Selector
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Тип швейного груза',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppConstants.cargoTypes.map((cargo) {
                          final isSelected = state.cargoType == cargo;
                          return ChoiceChip(
                            label: Text(
                              cargo,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? Colors.white : AppColors.textPrimary,
                              ),
                            ),
                            selected: isSelected,
                            selectedColor: AppColors.darkBlock,
                            backgroundColor: AppColors.background,
                            checkmarkColor: Colors.white,
                            side: BorderSide(
                              color: isSelected ? AppColors.darkBlock : AppColors.border,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            onSelected: (selected) {
                              if (selected) cubit.selectCargoType(cargo);
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _notesController,
                        onChanged: cubit.updateCargoNotes,
                        decoration: InputDecoration(
                          hintText: 'Комментарий для водителя (кол-во мест, маркировка WB)...',
                          hintStyle: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                          prefixIcon: const Icon(Icons.edit_note, color: AppColors.textSecondary),
                          filled: true,
                          fillColor: AppColors.background,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.border),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Step 3: Interactive Visual Hyundai Porter Truck Bed
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ячейки в кузове Hyundai Porter',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${state.slotCount} выбрано',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Нажмите на свободные ячейки, чтобы забронировать объем под ваш товар',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 12),

                PorterTruckBedView(
                  slots: state.porterSlots,
                  onSlotTap: (slotNumber) {
                    cubit.toggleSlot(slotNumber);
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          bottomSheet: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              border: const Border(
                top: BorderSide(color: AppColors.border, width: 1.5),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'ИТОГО К ОПЛАТЕ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textMuted,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${state.totalPrice}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.darkBlock,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'сом',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        state.slotCount > 0
                            ? '${state.slotCount} слот(а) по 450 с'
                            : 'Ячейки не выбраны',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: state.slotCount > 0 ? () => _onBookPressed(context, state) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.emerald,
                        disabledBackgroundColor: AppColors.border,
                        minimumSize: const Size.fromHeight(52),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              'Забронировать',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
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
    );
  }

  Widget _buildRouteTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String subvalue,
    required String badgeText,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textMuted,
                            letterSpacing: 0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Text(
                          badgeText,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subvalue,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
