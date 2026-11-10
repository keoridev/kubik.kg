import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kubik/core/theme/app_colors.dart';
import 'package:kubik/core/theme/cubit/theme_cubit.dart';
import 'package:kubik/core/widgets/jolcargo_logo.dart';
import 'package:kubik/core/widgets/role_switch_sheet.dart';

class DriverWalletScreen extends StatefulWidget {
  const DriverWalletScreen({super.key});

  @override
  State<DriverWalletScreen> createState() => _DriverWalletScreenState();
}

class _DriverWalletScreenState extends State<DriverWalletScreen> {
  int _selectedFilterIndex = 0; // 0: Все, 1: Доходы, 2: Выводы
  int _balanceSom = 4550;
  final int _frozenSom = 1830;

  void _showWithdrawModal() {
    final isDark = AppColors.isDark(context);
    String selectedBank = 'MBank';
    final amountController = TextEditingController(text: '$_balanceSom');
    final accountController = TextEditingController(text: '+996 700 987 654');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: AppColors.borderOf(ctx),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Вывод заработка водителя',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimaryOf(ctx),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Моментальный перевод без комиссии (0%)',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondaryOf(ctx),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Bank selector
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setModalState(() => selectedBank = 'MBank'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedBank == 'MBank'
                                  ? AppColors.primaryLightOf(ctx)
                                  : AppColors.surfaceOf(ctx),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selectedBank == 'MBank'
                                    ? AppColors.primaryOf(ctx)
                                    : AppColors.borderOf(ctx),
                                width: selectedBank == 'MBank' ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.account_balance_wallet_rounded, color: AppColors.primaryOf(ctx), size: 22),
                                const SizedBox(height: 4),
                                Text(
                                  'MBank',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryOf(ctx)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => setModalState(() => selectedBank = 'Элкарт'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedBank == 'Элкарт'
                                  ? AppColors.emeraldLightOf(ctx)
                                  : AppColors.surfaceOf(ctx),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selectedBank == 'Элкарт'
                                    ? AppColors.emeraldOf(ctx)
                                    : AppColors.borderOf(ctx),
                                width: selectedBank == 'Элкарт' ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.credit_card_rounded, color: AppColors.emeraldOf(ctx), size: 22),
                                const SizedBox(height: 4),
                                Text(
                                  'Элкарт',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.emeraldOf(ctx)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => setModalState(() => selectedBank = 'О!Деньги'),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: selectedBank == 'О!Деньги'
                                  ? (isDark ? const Color(0xFF831843).withValues(alpha: 0.3) : const Color(0xFFFCE7F3))
                                  : AppColors.surfaceOf(ctx),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selectedBank == 'О!Деньги'
                                    ? Colors.pinkAccent
                                    : AppColors.borderOf(ctx),
                                width: selectedBank == 'О!Деньги' ? 2 : 1,
                              ),
                            ),
                            child: const Column(
                              children: [
                                Icon(Icons.phone_android_rounded, color: Colors.pinkAccent, size: 22),
                                SizedBox(height: 4),
                                Text(
                                  'О!Деньги',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.pinkAccent),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Phone / Card field
                  Text(
                    'Номер для зачисления ($selectedBank)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimaryOf(ctx)),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: accountController,
                    style: TextStyle(color: AppColors.textPrimaryOf(ctx), fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.credit_card_rounded, color: AppColors.electricBlue, size: 20),
                      hintText: selectedBank == 'Элкарт' ? '9417 0000 0000 0000' : '+996 700 000 000',
                      fillColor: isDark ? AppColors.surfaceDark : AppColors.background,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Amount
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Сумма вывода (сом)',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimaryOf(ctx)),
                      ),
                      Text(
                        'Доступно: $_balanceSom сом',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.emeraldDark),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimaryOf(ctx),
                    ),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.payments_rounded, color: AppColors.emerald, size: 22),
                      fillColor: isDark ? AppColors.surfaceDark : AppColors.background,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Quick chips
                  Row(
                    children: [1000, 2000, _balanceSom].map((amt) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(
                            amt == _balanceSom ? 'Всё ($amt сом)' : '$amt сом',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: isDark ? Colors.white : AppColors.textPrimary,
                            ),
                          ),
                          backgroundColor: isDark ? AppColors.surfaceDark : AppColors.background,
                          onPressed: () => setModalState(() => amountController.text = '$amt'),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Confirm button
                  ElevatedButton(
                    onPressed: () {
                      final val = int.tryParse(amountController.text) ?? 0;
                      if (val <= 0 || val > _balanceSom) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Укажите корректную сумму для вывода'),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                        return;
                      }

                      Navigator.of(ctx).pop();
                      setState(() {
                        _balanceSom -= val;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Заявка на вывод $val сом на $selectedBank успешно отправлена! Деньги поступят в течение 1 минуты.',
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.emeraldDark,
                          duration: const Duration(seconds: 4),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      minimumSize: const Size.fromHeight(52),
                    ),
                    child: Text(
                      'Вывести на $selectedBank',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    // List of operations
    final allOperations = [
      _WalletOperation(
        title: 'Рейс #402 (ТЭЦ -> WB)',
        subtitle: 'Сегодня, 14:30 • 5 мест кузова',
        amount: '+1 830 сом',
        isPositive: true,
        isCompleted: true,
        type: _OpType.trip,
      ),
      _WalletOperation(
        title: 'Рейс #398 (Восток-5 -> Дордой)',
        subtitle: 'Вчера, 10:00 • 6 мест кузова',
        amount: '+1 750 сом',
        isPositive: true,
        isCompleted: true,
        type: _OpType.trip,
      ),
      _WalletOperation(
        title: 'Вывод на MBank (+996 700 987 654)',
        subtitle: '11 ноя, 12:40 • Мгновенный перевод',
        amount: '-4 000 сом',
        isPositive: false,
        isCompleted: true,
        type: _OpType.withdraw,
      ),
      _WalletOperation(
        title: 'Рейс #391 (Тунгуч -> WB)',
        subtitle: '12 ноя, 16:15 • 6 мест кузова',
        amount: '+1 950 сом',
        isPositive: true,
        isCompleted: true,
        type: _OpType.trip,
      ),
      _WalletOperation(
        title: 'Рейс #385 (Аламедин -> WB)',
        subtitle: '10 ноя, 15:20 • 4 места кузова',
        amount: '+1 830 сом',
        isPositive: true,
        isCompleted: true,
        type: _OpType.trip,
      ),
      _WalletOperation(
        title: 'Рейс #380 (Ак-Орго -> Дордой)',
        subtitle: '09 ноя, 11:00 • 5 мест кузова',
        amount: '+1 600 сом',
        isPositive: true,
        isCompleted: true,
        type: _OpType.trip,
      ),
    ];

    final filtered = allOperations.where((op) {
      if (_selectedFilterIndex == 1) return op.isPositive;
      if (_selectedFilterIndex == 2) return !op.isPositive;
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        elevation: 0,
        titleSpacing: 12,
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const JolCargoLogo(size: 26),
              const SizedBox(width: 6),
              Text(
                'JolCargo',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2.5),
                decoration: BoxDecoration(
                  color: AppColors.emeraldLightOf(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Баланс',
                  style: TextStyle(
                    color: AppColors.emeraldDarkOf(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Theme switch
          IconButton(
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
            icon: Icon(
              isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
              color: AppColors.textSecondaryOf(context),
              size: 20,
            ),
            tooltip: 'Сменить тему',
            padding: const EdgeInsets.all(8),
            constraints: const BoxConstraints(),
          ),
          const SizedBox(width: 4),
          // Role switch button
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => RoleSwitchSheet.show(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.emeraldLightOf(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.emeraldOf(context).withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.local_shipping_rounded, color: AppColors.emeraldOf(context), size: 15),
                    const SizedBox(width: 4),
                    Text(
                      'Водитель',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.emeraldDarkOf(context),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.emeraldDarkOf(context), size: 14),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Big Balance Card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.borderOf(context)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Мой баланс заработка',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.emeraldLightOf(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Активен',
                          style: TextStyle(
                            color: AppColors.emeraldDarkOf(context),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Primary Figure: «Баланс: 4 550 сом»
                  Text(
                    '$_balanceSom сом',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: AppColors.textPrimaryOf(context),
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 6),

                  // In Hold info
                  Row(
                    children: [
                      Icon(Icons.lock_clock_rounded, size: 15, color: AppColors.amberOf(context)),
                      const SizedBox(width: 5),
                      Text(
                        'Заморожено в пути: $_frozenSom сом (Рейс #402)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.amberOf(context),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(color: AppColors.borderOf(context), height: 1),
                  const SizedBox(height: 18),

                  // Withdraw Button
                  ElevatedButton.icon(
                    onPressed: _showWithdrawModal,
                    icon: const Icon(Icons.arrow_upward_rounded, size: 20),
                    label: const Text(
                      'Вывести на MBank / Элкарт',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emeraldOf(context),
                      foregroundColor: isDark ? const Color(0xFF0F1115) : Colors.white,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Section Header & Filters
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'История рейсов',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimaryOf(context),
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  '${filtered.length} операций',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Filter Tabs
            Row(
              children: [
                _buildFilterChip(0, 'Все'),
                const SizedBox(width: 8),
                _buildFilterChip(1, 'Доходы рейсов'),
                const SizedBox(width: 8),
                _buildFilterChip(2, 'Выводы'),
              ],
            ),
            const SizedBox(height: 14),

            // Operations List
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filtered.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final op = filtered[index];
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.surfaceDark : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.borderOf(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: op.isPositive
                              ? AppColors.emeraldLightOf(context)
                              : AppColors.primaryLightOf(context),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          op.isPositive ? Icons.add_circle_outline_rounded : Icons.credit_card_rounded,
                          color: op.isPositive ? AppColors.emeraldOf(context) : AppColors.primaryOf(context),
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              op.title,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimaryOf(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              op.subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondaryOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            op.amount,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: op.isPositive ? AppColors.emeraldOf(context) : AppColors.primaryOf(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 12,
                                color: op.isPositive ? AppColors.emeraldDarkOf(context) : AppColors.primaryDarkOf(context),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                'Успешно',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textSecondaryOf(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(int index, String label) {
    final isSelected = _selectedFilterIndex == index;

    return InkWell(
      onTap: () => setState(() => _selectedFilterIndex = index),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.emeraldOf(context)
              : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.emeraldOf(context) : AppColors.borderOf(context),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textSecondaryOf(context),
          ),
        ),
      ),
    );
  }
}

enum _OpType { trip, withdraw }

class _WalletOperation {
  final String title;
  final String subtitle;
  final String amount;
  final bool isPositive;
  final bool isCompleted;
  final _OpType type;

  const _WalletOperation({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
    required this.isCompleted,
    required this.type,
  });
}

