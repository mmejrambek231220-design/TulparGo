import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../config/palette.dart';
import '../../core/utils/currency.dart';
import '../../providers/user_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_loading.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ашанта')),
      body: userAsync.when(
        loading: () => const AppLoading(),
        error: (e, _) => Center(child: Text(e.toString())),
        data: (user) {
          if (user == null) return const SizedBox();
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Баланс карточкасы
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Palette.primary, Color(0xFF3D5BE0)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Баланс',
                          style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 8),
                      Text(
                        formatToTenge(user.balance),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Сома батырмалары
                Row(
                  children: [1000, 2000, 5000, 10000].map((amount) {
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _topUp(context, ref, user.uid, amount.toDouble()),
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Palette.darkCard,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '+${amount ~/ 1000}к',
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                AppButton(text: 'Карта арқылы толықтыру', onTap: () {}),
              ],
            ),
          );
        },
      ),
    );
  }

  void _topUp(BuildContext context, WidgetRef ref, String uid, double amount) {
    ref.read(userControllerProvider).updateBalance(uid, amount);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${formatToTenge(amount)} қосылды'),
        backgroundColor: Palette.success,
      ),
    );
  }
}
