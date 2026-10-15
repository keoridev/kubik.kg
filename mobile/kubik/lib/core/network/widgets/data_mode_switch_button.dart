import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/app_colors.dart';
import '../api_config.dart';
import '../cubit/api_config_cubit.dart';
import '../cubit/api_config_state.dart';
import 'data_source_sheet.dart';

class DataModeSwitchButton extends StatelessWidget {
  final bool isCompact;

  const DataModeSwitchButton({
    super.key,
    this.isCompact = true,
  });

  @override
  Widget build(BuildContext context) {
    ApiConfigCubit? cubit;
    try {
      cubit = context.read<ApiConfigCubit>();
    } catch (_) {
      cubit = null;
    }

    if (cubit == null) {
      return _buildContent(
        context,
        const ApiConfigState(baseUrl: 'http://localhost:8080'),
        null,
      );
    }

    return BlocBuilder<ApiConfigCubit, ApiConfigState>(
      builder: (context, state) => _buildContent(context, state, cubit),
    );
  }

  Widget _buildContent(BuildContext context, ApiConfigState state, ApiConfigCubit? cubit) {
    final isMock = state.isMock;

    if (isCompact) {
      return InkWell(
        onTap: () {
          if (cubit != null) {
            DataSourceSheet.show(context);
          }
        },
        onLongPress: () {
          if (cubit != null) {
            final newMode = isMock ? DataSourceMode.backend : DataSourceMode.mock;
            cubit.setMode(newMode);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  newMode.isMock
                      ? 'Переключено на Mock (Статические данные)'
                      : 'Переключено на Backend (${state.baseUrl})',
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isMock
                ? Colors.orange.withValues(alpha: 0.12)
                : AppColors.emerald.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isMock
                  ? Colors.orange.withValues(alpha: 0.4)
                  : AppColors.emerald.withValues(alpha: 0.4),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isMock ? Icons.inventory_2_outlined : Icons.bolt_rounded,
                size: 13,
                color: isMock ? Colors.deepOrange : AppColors.emeraldDark,
              ),
              const SizedBox(width: 4),
              Text(
                isMock ? 'Mock' : 'Backend',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isMock ? Colors.deepOrange : AppColors.emeraldDark,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 13,
                color: isMock ? Colors.deepOrange : AppColors.emeraldDark,
              ),
            ],
          ),
        ),
      );
    }

    // Full card view for ProfileScreen / Settings
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isMock
                      ? Colors.orange.withValues(alpha: 0.12)
                      : AppColors.emerald.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isMock ? Icons.inventory_2_outlined : Icons.bolt_rounded,
                  size: 20,
                  color: isMock ? Colors.deepOrange : AppColors.emeraldDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isMock ? 'Режим: Статичные данные (Mock)' : 'Режим: Live Go Backend',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.darkBlock,
                      ),
                    ),
                    Text(
                      isMock
                          ? 'Локальные данные, сервер не требуется'
                          : 'URL: ${state.baseUrl}',
                      style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (cubit != null) {
                    DataSourceSheet.show(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkBlock,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  minimumSize: const Size(0, 36),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text(
                  'Настроить',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Fast 1-tap switcher button
          InkWell(
            onTap: () {
              if (cubit != null) {
                final newMode = isMock ? DataSourceMode.backend : DataSourceMode.mock;
                cubit.setMode(newMode);
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      isMock
                          ? 'Переключить на Backend API'
                          : 'Переключить на Mock (Offline)',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: isMock ? AppColors.emeraldDark : Colors.deepOrange,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
