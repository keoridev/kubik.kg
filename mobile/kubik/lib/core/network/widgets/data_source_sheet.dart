import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/app_colors.dart';
import '../api_config.dart';
import '../cubit/api_config_cubit.dart';
import '../cubit/api_config_state.dart';

class DataSourceSheet extends StatefulWidget {
  const DataSourceSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => BlocProvider.value(
        value: context.read<ApiConfigCubit>(),
        child: const DataSourceSheet(),
      ),
    );
  }

  @override
  State<DataSourceSheet> createState() => _DataSourceSheetState();
}

class _DataSourceSheetState extends State<DataSourceSheet> {
  late TextEditingController _urlController;
  late DataSourceMode _selectedMode;
  late bool _autoFallback;

  @override
  void initState() {
    super.initState();
    final state = context.read<ApiConfigCubit>().state;
    _selectedMode = state.mode;
    _urlController = TextEditingController(text: state.baseUrl);
    _autoFallback = state.autoFallbackToMock;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _applyChanges() {
    final cubit = context.read<ApiConfigCubit>();
    cubit.setBaseUrl(_urlController.text.trim());
    cubit.setAutoFallback(_autoFallback);
    cubit.setMode(_selectedMode);

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              _selectedMode.isMock ? Icons.inventory_2_outlined : Icons.bolt_rounded,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _selectedMode.isMock
                    ? 'Включен режим статических данных (Mock)'
                    : 'Включен режим Go Backend API (${_urlController.text})',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        backgroundColor: _selectedMode.isMock ? AppColors.darkBlock : AppColors.emeraldDark,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ApiConfigCubit, ApiConfigState>(
      builder: (context, state) {
        final cubit = context.read<ApiConfigCubit>();

        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: EdgeInsets.fromLTRB(
            20,
            14,
            20,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top drag handle
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.darkBlock,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.sync_alt_rounded, color: AppColors.emerald, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Источник данных приложения',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.darkBlock,
                            ),
                          ),
                          Text(
                            'Переключение между Live Backend и Mock',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Option 1: Mock Data (Static)
                _buildModeTile(
                  mode: DataSourceMode.mock,
                  title: 'Статичные данные (Mock / Демо)',
                  subtitle: 'Автономный режим с готовыми бишкекскими рейсами и слотами. Идеально для демонстрации без сервера.',
                  icon: Icons.inventory_2_outlined,
                  badgeText: 'Offline Demo',
                  badgeColor: Colors.blueGrey,
                  isSelected: _selectedMode == DataSourceMode.mock,
                  onTap: () {
                    setState(() => _selectedMode = DataSourceMode.mock);
                  },
                ),
                const SizedBox(height: 12),

                // Option 2: Live Backend
                _buildModeTile(
                  mode: DataSourceMode.backend,
                  title: 'Реальный Backend API (Go)',
                  subtitle: 'Подключение к Golang REST API (рейсы, ячейки кузова, бронирования, QR чекин).',
                  icon: Icons.bolt_rounded,
                  badgeText: 'REST + WS',
                  badgeColor: AppColors.emeraldDark,
                  isSelected: _selectedMode == DataSourceMode.backend,
                  onTap: () {
                    setState(() => _selectedMode = DataSourceMode.backend);
                  },
                ),
                const SizedBox(height: 16),

                // Backend Settings Section (if backend selected)
                if (_selectedMode == DataSourceMode.backend) ...[
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Адрес Backend API:',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _urlController,
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: 'http://localhost:8080',
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.border),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: const BorderSide(color: AppColors.emerald, width: 1.5),
                            ),
                            prefixIcon: const Icon(Icons.link, size: 18, color: AppColors.textSecondary),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // Quick presets chips
                        const Text(
                          'Быстрые пресеты:',
                          style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _buildPresetChip(
                              label: 'localhost:8080',
                              url: 'http://localhost:8080',
                            ),
                            _buildPresetChip(
                              label: '10.0.2.2:8080 (Android)',
                              url: 'http://10.0.2.2:8080',
                            ),
                            _buildPresetChip(
                              label: '127.0.0.1:8080',
                              url: 'http://127.0.0.1:8080',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Ping connection button
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: state.isCheckingHealth
                                    ? null
                                    : () {
                                        cubit.pingServer(testUrl: _urlController.text.trim());
                                      },
                                icon: state.isCheckingHealth
                                    ? const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.wifi_tethering, size: 16),
                                label: Text(state.isCheckingHealth ? 'Проверка...' : 'Проверить связь (Ping)'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.darkBlock,
                                  side: const BorderSide(color: AppColors.borderDark),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                              ),
                            ),
                          ],
                        ),

                        // Ping status feedback
                        if (state.isBackendHealthy != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            decoration: BoxDecoration(
                              color: state.isBackendHealthy == true
                                  ? AppColors.emerald.withValues(alpha: 0.12)
                                  : Colors.redAccent.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: state.isBackendHealthy == true ? AppColors.emerald : Colors.redAccent,
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  state.isBackendHealthy == true ? Icons.check_circle : Icons.error_outline,
                                  size: 16,
                                  color: state.isBackendHealthy == true ? AppColors.emeraldDark : Colors.redAccent,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    state.isBackendHealthy == true
                                        ? 'Сервер в сети! Отклик: ${state.lastPingLatencyMs ?? 0} мс'
                                        : 'Сервер недоступен. Проверьте запуск (docker compose up)',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: state.isBackendHealthy == true ? AppColors.emeraldDark : Colors.redAccent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 10),

                        // Auto-fallback toggle
                        Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            title: const Text(
                              'Авто-fallback на Mock',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                            subtitle: const Text(
                              'Если бэкенд выключен, приложение автоматически покажет mock-данные без ошибок',
                              style: TextStyle(fontSize: 10, color: AppColors.textSecondary),
                            ),
                            value: _autoFallback,
                            activeThumbColor: AppColors.emerald,
                            onChanged: (val) {
                              setState(() => _autoFallback = val);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Отмена', style: TextStyle(color: AppColors.textSecondary)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _applyChanges,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.darkBlock,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 13),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Применить режим',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeTile({
    required DataSourceMode mode,
    required String title,
    required String subtitle,
    required IconData icon,
    required String badgeText,
    required Color badgeColor,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.darkBlock.withValues(alpha: 0.04) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.emerald : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.darkBlock : AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 20,
                color: isSelected ? AppColors.emerald : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.darkBlock,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: badgeColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            color: badgeColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.emerald : AppColors.border,
                  width: isSelected ? 6 : 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetChip({required String label, required String url}) {
    final isCurrent = _urlController.text.trim() == url;
    return InkWell(
      onTap: () {
        setState(() {
          _urlController.text = url;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isCurrent ? AppColors.darkBlock : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isCurrent ? AppColors.darkBlock : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: isCurrent ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
