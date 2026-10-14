import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../cubit/auth_cubit.dart';

class WorkshopAuthScreen extends StatefulWidget {
  const WorkshopAuthScreen({super.key});

  @override
  State<WorkshopAuthScreen> createState() => _WorkshopAuthScreenState();
}

class _WorkshopAuthScreenState extends State<WorkshopAuthScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Регистрация
  final _workshopNameController = TextEditingController(text: 'Швейный цех "Айпери"');
  final _ownerNameController = TextEditingController(text: 'Айпери Жумабекова');
  final _regPhoneController = TextEditingController(text: '+996 555 123 456');
  final _addressController = TextEditingController(text: 'ул. Лермонтова, 1А / ТЭЦ');
  String _selectedDistrict = 'Район ТЭЦ';

  // Вход
  final _loginPhoneController = TextEditingController(text: '+996 555 123 456');
  final _loginPinController = TextEditingController(text: '1234');

  final List<String> _districts = [
    'Район ТЭЦ',
    'Восток-5',
    'мкр. Тунгуч',
    'Аламедин-1',
    'Ак-Босого',
    'Кызыл-Аскер',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1); // По умолчанию открываем регистрацию
  }

  @override
  void dispose() {
    _tabController.dispose();
    _workshopNameController.dispose();
    _ownerNameController.dispose();
    _regPhoneController.dispose();
    _addressController.dispose();
    _loginPhoneController.dispose();
    _loginPinController.dispose();
    super.dispose();
  }

  void _onRegister() {
    context.read<AuthCubit>().registerWorkshop(
          workshopName: _workshopNameController.text,
          ownerName: _ownerNameController.text,
          phone: _regPhoneController.text,
          district: _selectedDistrict,
          address: _addressController.text,
        );
    context.go('/');
  }

  void _onLogin() {
    context.read<AuthCubit>().loginWorkshop(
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
        title: const Text('Кабинет Швейного цеха'),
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
                color: AppColors.darkBlock,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
              tabs: const [
                Tab(text: 'Вход в цех'),
                Tab(text: 'Регистрация цеха'),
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
                  'Вход по номеру телефона',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.darkBlock,
                  ),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Номер телефона (Кыргызстан)',
                  controller: _loginPhoneController,
                  icon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),
                _buildTextField(
                  label: 'ПИН-код или пароль',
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
                      backgroundColor: AppColors.darkBlock,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Войти в кабинет цеха',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildQuickDemoWorkshopButton(),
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
                    Icon(Icons.storefront, color: AppColors.emerald, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Анкета швейного цеха / селлера',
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
                  'Портеры JolCargo подъезжают прямо к вашему цеху в назначенное время',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                _buildTextField(
                  label: 'Название цеха / Бренд',
                  controller: _workshopNameController,
                  icon: Icons.business,
                  hint: 'Например, Швейный цех "Айпери"',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  label: 'Контактное лицо (ФИО)',
                  controller: _ownerNameController,
                  icon: Icons.person_outline,
                  hint: 'Айпери Жумабекова',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  label: 'Телефон WhatsApp для связи',
                  controller: _regPhoneController,
                  icon: Icons.phone_android,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),

                // Выбор района Бишкека
                const Text(
                  'Район цеха в г. Бишкек:',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.darkBlock),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _districts.map((d) {
                    final isSelected = _selectedDistrict == d;
                    return ChoiceChip(
                      label: Text(d),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedDistrict = d);
                      },
                      selectedColor: AppColors.darkBlock,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : AppColors.darkBlock,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      side: BorderSide(
                        color: isSelected ? AppColors.darkBlock : AppColors.border,
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                _buildTextField(
                  label: 'Точный адрес забора мешков',
                  controller: _addressController,
                  icon: Icons.location_on_outlined,
                  hint: 'ул. Лермонтова, д. 1А (ориентир ТЭЦ)',
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _onRegister,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.emerald,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Зарегистрировать цех и начать экономить',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _buildQuickDemoWorkshopButton(),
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

  Widget _buildQuickDemoWorkshopButton() {
    return OutlinedButton.icon(
      onPressed: () {
        context.read<AuthCubit>().loginAsWorkshopDemo();
        context.go('/');
      },
      icon: const Icon(Icons.bolt, color: AppColors.orange, size: 20),
      label: const Text(
        'Быстрый вход без ввода: Цех "Айпери"',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.darkBlock,
        side: const BorderSide(color: AppColors.border, width: 1.5),
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        backgroundColor: Colors.white,
      ),
    );
  }
}
