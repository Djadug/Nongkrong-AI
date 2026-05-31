import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../../../core/widgets/custom_text_field.dart';
import '../../../../core/services/user_service.dart';
import '../../../user/domain/user_model.dart';

class QuestionnairePage extends StatefulWidget {
  const QuestionnairePage({super.key});

  @override
  State<QuestionnairePage> createState() => _QuestionnairePageState();
}

class _QuestionnairePageState extends State<QuestionnairePage> {
  final _incomeCtrl = TextEditingController();
  final _goalCtrl = TextEditingController();
  bool _notifications = true;
  final List<String> _categories = ['Makan & Minum', 'Transport', 'Hiburan', 'Belanja', 'Lainnya'];
  final List<String> _selected = [];
  final _service = UserService();
  bool _saving = false;

  @override
  void dispose() {
    _incomeCtrl.dispose();
    _goalCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final income = int.tryParse(_incomeCtrl.text.replaceAll(RegExp('[^0-9]'), '')) ?? 0;
    if (income <= 0 || _selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi pendapatan dan pilih minimal 1 kategori')));
      return;
    }
    setState(() => _saving = true);
    final profile = UserProfile(
      id: 'local',
      monthlyIncome: income,
      mainCategories: _selected,
      financialGoal: _goalCtrl.text.trim(),
      allowNotifications: _notifications,
    );
    await _service.saveProfile(profile);
    if (!mounted) return;
    setState(() => _saving = false);
    GoRouter.of(context).go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(title: const Text('Questionnaire'), backgroundColor: AppColors.backgroundPrimary, elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingLarge),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Beberapa pertanyaan singkat', style: theme.textTheme.headlineMedium?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text(
                'Isi sedikit informasi agar Nongkrong.AI bisa memberikan rekomendasi anggaran dan tempat nongkrong yang lebih personal.',
                style: theme.textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary, height: 1.6),
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppDimensions.paddingLarge),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusCard),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomTextField(label: 'Pendapatan bulanan (Rp)', controller: _incomeCtrl, keyboardType: TextInputType.number),
                    const SizedBox(height: 16),
                    Text('Kategori pengeluaran utama', style: theme.textTheme.titleMedium?.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories.map((category) {
                        final selected = _selected.contains(category);
                        return ChoiceChip(
                          selected: selected,
                          onSelected: (value) {
                            setState(() {
                              if (value) {
                                _selected.add(category);
                              } else {
                                _selected.remove(category);
                              }
                            });
                          },
                          label: Text(category),
                          selectedColor: AppColors.coralRed,
                          backgroundColor: AppColors.backgroundSecondary,
                          labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600),
                          side: const BorderSide(color: Colors.transparent),
                          elevation: selected ? 2 : 0,
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    CustomTextField(label: 'Tujuan keuangan (opsional)', controller: _goalCtrl),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      tileColor: AppColors.surfaceElevated,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppDimensions.radiusInput)),
                      title: const Text('Terima notifikasi dan insight'),
                      value: _notifications,
                      onChanged: (value) => setState(() => _notifications = value),
                      activeThumbColor: AppColors.coralRed,
                      secondary: Icon(_notifications ? Icons.notifications_active : Icons.notifications_off, color: AppColors.coralRed),
                    ),
                    const SizedBox(height: 20),
                    CustomButton(label: 'Simpan & Lanjutkan', onPressed: _save, isLoading: _saving, color: AppColors.coralRed),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
