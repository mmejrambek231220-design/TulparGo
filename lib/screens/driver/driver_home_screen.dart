import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/palette.dart';
import '../../core/utils/currency.dart';
import '../../providers/user_provider.dart';
import '../../widgets/app_loading.dart';

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  bool _isOnline = false;

  Future<void> _toggleOnline(String uid) async {
    setState(() => _isOnline = !_isOnline);
    await ref.read(userControllerProvider).updateUser(uid, {'isOnline': _isOnline});
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Жүргізуші панелі')),
      body: userAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (user) {
          final uid = user?.uid ?? '';
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _isOnline
                        ? Palette.success.withOpacity(0.15)
                        : Palette.darkCard,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _isOnline ? Palette.success : Palette.darkBorder,
                    ),
                  ),
                  child: Column(
                    children: [
                      GestureDetector(
                        onTap: () => _toggleOnline(uid),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          width: 100, height: 100,
                          decoration: BoxDecoration(
                            color: _isOnline ? Palette.success : Palette.grey2,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isOnline ? Icons.power_settings_new : Icons.power_off,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isOnline ? 'ОНЛАЙН' : 'ОФЛАЙН',
                        style: TextStyle(
                          color: _isOnline ? Palette.success : Palette.grey2,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        _isOnline
                            ? 'Тапсырыс күтуде...'
                            : 'Тапсырыс алу үшін қосыңыз',
                        style: const TextStyle(color: Palette.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Бүгін',
                        value: formatToTenge(0),
                        icon: Icons.attach_money,
                        color: Palette.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Сапарлар',
                        value: '0',
                        icon: Icons.local_taxi_rounded,
                        color: Palette.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Palette.darkCard,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700)),
          Text(label, style: const TextStyle(color: Palette.textSecondary)),
        ],
      ),
    );
  }
}
