import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ElqrPaymentSheet extends StatefulWidget {
  final int totalAmountSom;
  final int slotsCount;
  final VoidCallback onPaymentCompleted;

  const ElqrPaymentSheet({
    super.key,
    required this.totalAmountSom,
    required this.slotsCount,
    required this.onPaymentCompleted,
  });

  static Future<void> show({
    required BuildContext context,
    required int totalAmountSom,
    required int slotsCount,
    required VoidCallback onPaymentCompleted,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ElqrPaymentSheet(
        totalAmountSom: totalAmountSom,
        slotsCount: slotsCount,
        onPaymentCompleted: onPaymentCompleted,
      ),
    );
  }

  @override
  State<ElqrPaymentSheet> createState() => _ElqrPaymentSheetState();
}

class _ElqrPaymentSheetState extends State<ElqrPaymentSheet> {
  bool _isMbank = true;
  bool _isProcessing = false;

  void _processPayment() async {
    setState(() => _isProcessing = true);
    await Future.delayed(const Duration(milliseconds: 1000));
    if (!mounted) return;
    Navigator.of(context).pop();
    widget.onPaymentCompleted();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 14, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Оплата слотов в кузове',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.emerald.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${widget.totalAmountSom} сом',
                    style: const TextStyle(
                      color: AppColors.emeraldDark,
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Бронирование ${widget.slotsCount} ячейки в Hyundai Porter',
              style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
          const SizedBox(height: 18),

          // Payment method toggles
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _isMbank = true),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: _isMbank ? const Color(0xFF0052CC).withValues(alpha: 0.1) : AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: _isMbank ? const Color(0xFF0052CC) : AppColors.border,
                        width: _isMbank ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.account_balance_wallet, color: Color(0xFF0052CC), size: 24),
                        const SizedBox(height: 4),
                        Text(
                          'MBank',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: _isMbank ? const Color(0xFF0052CC) : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () => setState(() => _isMbank = false),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: !_isMbank ? const Color(0xFFDC2626).withValues(alpha: 0.1) : AppColors.background,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: !_isMbank ? const Color(0xFFDC2626) : AppColors.border,
                        width: !_isMbank ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        const Icon(Icons.qr_code_scanner, color: Color(0xFFDC2626), size: 24),
                        const SizedBox(height: 4),
                        Text(
                          'ELQR (Все банки КР)',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: !_isMbank ? const Color(0xFFDC2626) : AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // QR Display
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.qr_code_2_rounded, size: 70, color: AppColors.textPrimary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isMbank ? 'Мгновенное списание MBank' : 'Национальный ELQR',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Получатель: ОсОО "JolCargo KG"',
                        style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Сумма: ${widget.totalAmountSom} сом (без комиссии)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emeraldDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: _isProcessing ? null : _processPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isMbank ? const Color(0xFF0052CC) : AppColors.emerald,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: _isProcessing
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _isMbank
                          ? 'Оплатить ${widget.totalAmountSom} сом через MBank'
                          : 'Подтвердить через ELQR',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
          ),
        ],
      ),
    ),
  );
}
}
