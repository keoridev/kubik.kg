import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../cubit/auth_cubit.dart';

class DriverAuthScreen extends StatefulWidget {
  const DriverAuthScreen({super.key});

  @override
  State<DriverAuthScreen> createState() => _DriverAuthScreenState();
}

class _DriverAuthScreenState extends State<DriverAuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Регистрация
  final _fullNameController = TextEditingController(text: 'Азамат Касымов');
  final _phoneController = TextEditingController(text: '+996 700 987 654');
  final _plateController = TextEditingController(text: '01KG 774 AB');
  String _selectedTruckModel = 'Hyundai Porter II';

  // Вход
  final _loginPhoneController = TextEditingController(text: '+996 700 987 654');
  final _loginPinController = TextEditingController(text: '1234');

  final List<String> _truckModels = [
    'Hyundai Porter II',
    'Hyundai Porter I',
    'Kia Bongo III',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1); // Регистрация по умолчанию
  }

  @override
  void dispose() {
    _tabController.dispose();
    _fullNameController.dispose();
    _phoneController.dispose();
    _plateController.dispose();
    _loginPhoneController.dispose();
    _loginPinController.dispose();
    super.dispose();
  }

  void _onRegister() {
    context.read<AuthCubit>().registerDriver(
          fullName: _fullNameController.text,
          phone: _phoneController.text,
          truckModel: _selectedTruckModel,
          plateNumber: _plateController.text,
        );
    context.go('/');
  }

  void _onLogin() {
    context.read<AuthCubit>().loginDriver(
          phone: _loginPhoneController.text,
          password: _loginPinController.text,
        );
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Кабинет Водителя Портера'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.orange,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              tabs: const [
                Tab(text: 'Вход водителя'),
                Tab(text: 'Регистрация авто'),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildLoginTab(),
          _buildRegisterTab(),
        ],
      ),
    );
  }

  Widget _buildLoginTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Вход для водителей Портера',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.darkBlock,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Номер телефона',
                  controller: _loginPhoneController,
                  icon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'ПИН-код водителя',
                  controller: _loginPinController,
                  icon: Icons.lock_outline,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _onLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Выйти на линию',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildQuickDemoDriverButton(),
        ],
      ),
    );
  }

  Widget _buildRegisterTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.local_shipping, color: AppColors.orange, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Регистрация Портера в JolCargo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppColors.darkBlock,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Зарабатывайте до 1 500 сом за сборный рейс с выплатой 85% прямо на карту',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'ФИО водителя',
                  controller: _fullNameController,
                  icon: Icons.person_outline,
                  hint: 'Касымов Азамат',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  label: 'Номер телефона (MBank / ELQR)',
                  controller: _phoneController,
                  icon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),

                const Text(
                  'Модель грузовика:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.darkBlock),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _truckModels.map((m) {
                    final isSelected = _selectedTruckModel == m;
                    return ChoiceChip(
                      label: Text(m),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedTruckModel = m);
                      },
                      selectedColor: AppColors.orange,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.darkBlock,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: isSelected ? AppColors.orange : AppColors.border,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                _buildTextField(
                  label: 'Гос. номер автомобиля (Кыргызстан)',
                  controller: _plateController,
                  icon: Icons.pin,
                  hint: '01KG 774 AB',
                ),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.grid_view, color: AppColors.darkBlock, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Стандарт кузова: 6 ячеек (A1..C2)\nВместимость: до 24 мешков или 36 коробок',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _onRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Зарегистрировать Портер и начать рейсы',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildQuickDemoDriverButton(),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    String? hint,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.darkBlock),
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 20, color: AppColors.textSecondary),
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textTertiary, fontSize: 13),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            filled: true,
            fillColor: AppColors.background,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.darkBlock, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickDemoDriverButton() {
    return OutlinedButton.icon(
      onPressed: () {
        context.read<AuthCubit>().loginAsDriverDemo();
        context.go('/');
      },
      icon: const Icon(Icons.bolt, color: AppColors.orange, size: 20),
      label: const Text(
        'Быстрый вход: Водитель Азамат (01KG 774 AB)',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.orangeDark,
        side: BorderSide(color: AppColors.orange.withValues(alpha: 0.4), width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: Colors.white,
      ),
    );
  }
}
