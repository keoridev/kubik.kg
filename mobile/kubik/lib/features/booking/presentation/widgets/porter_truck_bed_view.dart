import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../models/porter_slot.dart';

class PorterTruckBedView extends StatelessWidget {
  final List<PorterSlot> slots;
  final Function(int slotNumber) onSlotTap;

  const PorterTruckBedView({
    super.key,
    required this.slots,
    required this.onSlotTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkBlock,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderDark, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header of the truck
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.emerald.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.emerald.withOpacity(0.3)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_shipping, size: 16, color: AppColors.emerald),
                        SizedBox(width: 6),
                        Text(
                          'Hyundai Porter II',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.darkBlockLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      '01KG 742 ADM',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.darkBlockLight,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(radius: 4, backgroundColor: AppColors.emerald),
                    SizedBox(width: 6),
                    Text(
                      'Борт 6 ячеек',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Hyundai Porter Front / Cabin Indicator
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.darkBlockLight,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.borderDark),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.airline_seat_recline_extra, size: 16, color: AppColors.textMuted),
                const SizedBox(width: 8),
                Text(
                  'КАБИНА ВОДИТЕЛЯ (НАПРАВЛЕНИЕ ДВИЖЕНИЯ)',
                  style: TextStyle(
                    color: AppColors.textMuted.withOpacity(0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2x3 Grid representing the Hyundai Porter truck bed
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: slots.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) {
              final slot = slots[index];
              return _buildSlotCard(context, slot);
            },
          ),

          const SizedBox(height: 16),

          // Legend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildLegendItem(AppColors.darkBlockLight, 'Занято цехами', isBordered: true),
              _buildLegendItem(Colors.white, 'Свободно', isBordered: true, textColor: Colors.white70),
              _buildLegendItem(AppColors.emerald, 'Выбрано (450 с)', isBordered: false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSlotCard(BuildContext context, PorterSlot slot) {
    Color bgColor;
    Color borderColor;
    Widget content;

    if (slot.isOccupied) {
      bgColor = AppColors.darkBlockLight.withOpacity(0.8);
      borderColor = AppColors.borderDark;
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 14, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                'СЛОТ ${slot.slotNumber}',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              slot.occupiedByLabel ?? 'Занято другим цехом',
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      );
    } else if (slot.isSelected) {
      bgColor = AppColors.emerald.withOpacity(0.2);
      borderColor = AppColors.emerald;
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.emerald,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check, size: 12, color: Colors.white),
                const SizedBox(width: 4),
                Text(
                  'СЛОТ ${slot.slotNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            '450 сом / рейс',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Text(
            '1.0×0.8м • до 250кг',
            style: TextStyle(
              color: AppColors.emeraldLight,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    } else {
      bgColor = Colors.transparent;
      borderColor = Colors.white.withOpacity(0.2);
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'СЛОТ ${slot.slotNumber}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Свободен',
            style: TextStyle(
              color: AppColors.emerald,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'Нажмите чтобы выбрать',
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 9,
            ),
          ),
        ],
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => onSlotTap(slot.slotNumber),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: borderColor,
              width: slot.isSelected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(8),
          child: content,
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label, {bool isBordered = false, Color? textColor}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: isBordered ? Border.all(color: Colors.white30, width: 1) : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: textColor ?? AppColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
