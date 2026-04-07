import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../config/app_constants.dart';
import '../../config/palette.dart';
import '../../providers/trip_provider.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_snackbar.dart';

class RatingScreen extends ConsumerStatefulWidget {
  final String tripId;
  const RatingScreen({super.key, required this.tripId});

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  double _rating = 5;
  final _commentController = TextEditingController();
  final _quickTags = ['Сыпайы', 'Таза автомобиль', 'Жылдам келді', 'Қауіпсіз жүрді', 'Ыңғайлы'];
  final Set<String> _selectedTags = {};
  bool _isLoading = false;

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      final comment = [
        ..._selectedTags,
        if (_commentController.text.trim().isNotEmpty) _commentController.text.trim(),
      ].join(', ');
      await ref.read(tripControllerProvider.notifier).rateDriver(
        widget.tripId,
        _rating,
        comment.isEmpty ? null : comment,
      );
      if (mounted) context.go(AppConstants.routeHome);
    } catch (e) {
      if (mounted) AppSnackbar.show(context, e.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              const Text(
                'Сапарды бағалаңыз',
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: Colors.white),
              ),
              const SizedBox(height: 8),
              const Text(
                'Жүргізуші туралы пікіріңізді білдіріңіз',
                style: TextStyle(color: Palette.textSecondary),
              ),
              const SizedBox(height: 40),
              // Жүргізуші аватары
              Container(
                width: 80, height: 80,
                decoration: BoxDecoration(
                  color: Palette.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 48),
              ),
              const SizedBox(height: 32),
              // Жұлдыздар
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return GestureDetector(
                    onTap: () => setState(() => _rating = i + 1),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(
                        i < _rating ? Icons.star_rounded : Icons.star_outline_rounded,
                        size: 48,
                        color: i < _rating ? Colors.amber : Palette.grey2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              // Жылдам белгілер
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickTags.map((tag) {
                  final selected = _selectedTags.contains(tag);
                  return GestureDetector(
                    onTap: () => setState(() {
                      selected ? _selectedTags.remove(tag) : _selectedTags.add(tag);
                    }),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: selected
                            ? Palette.primary
                            : Palette.darkCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected ? Palette.primary : Palette.darkBorder,
                        ),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          color: selected ? Colors.white : Palette.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _commentController,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Пікір жазыңыз (міндетті емес)',
                  hintStyle: TextStyle(color: Palette.textHint),
                ),
              ),
              const Spacer(),
              AppButton(
                text: 'Жіберу',
                onTap: _submit,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => context.go(AppConstants.routeHome),
                child: const Text(
                  'Өткізіп жіберу',
                  style: TextStyle(color: Palette.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
