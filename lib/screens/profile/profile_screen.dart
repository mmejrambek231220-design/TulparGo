import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/user_provider.dart';
import '../../widgets/app_loading.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);
    final isDark = ref.watch(themeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: userAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (user) {
          if (user == null) return const SizedBox();
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Аватар
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 90, height: 90,
                      decoration: BoxDecoration(
                        color: Palette.primary,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Icon(Icons.person, color: Colors.white, size: 52),
                    ),
                    const SizedBox(height: 12),
                    Text(user.fullName,
                        style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                    Text(user.phone,
                        style: const TextStyle(color: Palette.textSecondary)),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                        const SizedBox(width: 4),
                        Text('${user.rating}',
                            style: const TextStyle(color: Colors.white)),
                        const SizedBox(width: 16),
                        const Icon(Icons.local_taxi_rounded,
                            color: Palette.textSecondary, size: 18),
                        const SizedBox(width: 4),
                        Text('${user.totalTrips} сапар',
                            style: const TextStyle(color: Palette.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Меню тізімі
              _MenuItem(
                icon: Icons.history,
                label: 'Сапарлар тарихы',
                onTap: () => context.push(AppConstants.routeHistory),
              ),
              _MenuItem(
                icon: Icons.account_balance_wallet,
                label: 'Ашанта',
                onTap: () => context.push(AppConstants.routeWallet),
              ),
              _MenuItem(
                icon: Icons.notifications,
                label: 'Хабарламалар',
                onTap: () => context.push(AppConstants.routeNotifications),
              ),
              _MenuItem(
                icon: isDark ? Icons.light_mode : Icons.dark_mode,
                label: isDark ? 'Жарық тақырып' : 'Қараңғы тақырып',
                onTap: () => ref.read(themeProvider.notifier).toggle(),
              ),
              if (!user.isDriver)
                _MenuItem(
                  icon: Icons.drive_eta,
                  label: 'Жүргізуші ретінде тіркелу',
                  onTap: () => context.push(AppConstants.routeDriverRegister),
                ),
              if (user.isDriver)
                _MenuItem(
                  icon: Icons.drive_eta,
                  label: 'Жүргізуші панелі',
                  onTap: () => context.push(AppConstants.routeDriverHome),
                ),
              const Divider(color: Palette.darkBorder, height: 32),
              _MenuItem(
                icon: Icons.logout,
                label: 'Шығу',
                color: Palette.error,
                onTap: () async {
                  await ref.read(authControllerProvider.notifier).signOut();
                  if (context.mounted) context.go(AppConstants.routeLogin);
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  const _MenuItem({required this.icon, required this.label, required this.onTap, this.color});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.white),
      title: Text(label, style: TextStyle(color: color ?? Colors.white)),
      trailing: Icon(Icons.chevron_right,
          color: color ?? Palette.textSecondary),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
    );
  }
}
