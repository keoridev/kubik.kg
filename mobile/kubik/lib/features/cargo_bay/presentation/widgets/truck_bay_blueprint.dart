import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/features/cargo_bay/models/cargo_slot.dart';
import 'package:kubik/features/cargo_bay/models/cargo_unit_type.dart';

class TruckBayBlueprint extends StatelessWidget {
  final List<CargoSlot> slots;
  final CargoUnitType unitType;
  final String driverName;
  final double driverRating;
  final Function(String slotId) onSlotTapped;

  const TruckBayBlueprint({
    super.key,
    required this.slots,
    required this.unitType,
    required this.driverName,
    required this.driverRating,
    required this.onSlotTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkBlock,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderDark),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Minimalist Cabin Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.darkBlockLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.front_loader, size: 16, color: AppColors.emerald),
                        const SizedBox(width: 8),
                        Text(
                          '$driverName • ★ $driverRating',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'КАБИНА ПОРТЕРА',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2x3 Grid of Cargo Slots
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) {
              final slot = slots[index];
              return _buildSlotCard(context, slot);
            },
          ),
          const SizedBox(height: 12),

          // Rear Doors Indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            decoration: BoxDecoration(
              color: AppColors.darkBlockLight,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.keyboard_double_arrow_up, size: 14, color: AppColors.orange),
                  SizedBox(width: 6),
                  Text(
                    'ЗАДНИЕ ДВЕРИ • LIFO ВЫГРУЗКА',
                    style: TextStyle(
                      color: AppColors.orange,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(BuildContext context, CargoSlot slot) {
    Color bgColor;
    Color borderColor;
    Widget bodyContent;

    if (slot.isOccupied) {
      bgColor = AppColors.darkBlockLight;
      borderColor = AppColors.borderDark;
      bodyContent = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, size: 12, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                slot.id,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            slot.occupiedBy ?? 'Занято',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    } else if (slot.isSelected) {
      bgColor = AppColors.emerald.withValues(alpha: 0.18);
      borderColor = AppColors.emerald;
      bodyContent = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.emerald),
              const SizedBox(width: 5),
              Text(
                slot.id,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            '${slot.basePriceSom} сом',
            style: const TextStyle(
              color: AppColors.emeraldLight,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    } else {
      bgColor = AppColors.darkBlockLight.withValues(alpha: 0.4);
      borderColor = Colors.white.withValues(alpha: 0.12);
      bodyContent = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            slot.id,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${slot.basePriceSom} сом',
            style: const TextStyle(
              color: AppColors.emerald,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onSlotTapped(slot.id);
        },
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: borderColor,
              width: slot.isSelected ? 1.8 : 1.0,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: bodyContent,
        ),
      ),
    );
  }
}
