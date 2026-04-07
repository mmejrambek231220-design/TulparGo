import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../config/app_constants.dart';
import '../../../config/palette.dart';
import '../../../core/utils/validators.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/user_provider.dart';
import '../../../widgets/app_button.dart';
import '../../../widgets/app_snackbar.dart';

class DriverRegScreen extends ConsumerStatefulWidget {
  const DriverRegScreen({super.key});

  @override
  ConsumerState<DriverRegScreen> createState() => _DriverRegScreenState();
}

class _DriverRegScreenState extends ConsumerState<DriverRegScreen> {
  final _formKey = GlobalKey<FormState>();
  final _licenseController = TextEditingController();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController();
  final _colorController = TextEditingController();
  final _plateController = TextEditingController();
  String _vehicleType = 'economy';
  bool _isLoading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final uid = ref.read(authRepositoryProvider).currentUser?.uid ?? '';
      await ref.read(userControllerProvider).updateUser(uid, {'isDriver': true});
      if (mounted) {
        AppSnackbar.show(context, 'Тіркелу сұрауы жіберілді!', isSuccess: true);
        context.go(AppConstants.routeHome);
      }
    } catch (e) {
      if (mounted) AppSnackbar.show(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Жүргізуші тіркелуі')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField(_licenseController, 'Жүргізуші куәлігі нөмірі',
                  Icons.credit_card, Validators.notEmpty),
              const SizedBox(height: 16),
              const Text('Автомобиль деректері',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
              const SizedBox(height: 12),
              _buildField(_brandController, 'Маркасы (Toyota)', Icons.directions_car,
                  Validators.notEmpty),
              const SizedBox(height: 12),
              _buildField(_modelController, 'Моделі (Camry)', Icons.directions_car,
                  Validators.notEmpty),
              const SizedBox(height: 12),
              _buildField(_yearController, 'Жылы (2020)', Icons.calendar_today,
                  Validators.notEmpty, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _buildField(_colorController, 'Түсі (Ақ)', Icons.color_lens,
                  Validators.notEmpty),
              const SizedBox(height: 12),
              _buildField(_plateController, 'Авто нөмірі (001 AAA 01)',
                  Icons.pin, Validators.plateNumber),
              const SizedBox(height: 16),
              // Авто типі
              const Text('Авто типі', style: TextStyle(color: Palette.textSecondary)),
              const SizedBox(height: 8),
              Row(
                children: ['economy', 'business', 'minivan'].map((type) {
                  final labels = {'economy': 'Эконом', 'business': 'Бизнес', 'minivan': 'Минивэн'};
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _vehicleType = type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _vehicleType == type ? Palette.primary : Palette.darkCard,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        alignment: Alignment.center,
                        child: Text(labels[type]!,
                            style: TextStyle(
                              color: _vehicleType == type ? Colors.white : Palette.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            )),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 32),
              AppButton(
                text: 'Өтінім жіберу',
                onTap: _submit,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController ctrl,
    String label,
    IconData icon,
    String? Function(String?)? validator, {
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Palette.textSecondary),
        prefixIcon: Icon(icon, color: Palette.primary),
      ),
      validator: validator,
    );
  }
}
