import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';

/// Edit Profile — single-screen form covering all editable fields.
///
/// Pre-fills from [currentUserProfileProvider], writes back via
/// [AuthRepository.updateUserProfile], then invalidates the provider so
/// the Profile tab refreshes with the new data on pop.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() =>
      _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bikeNameController = TextEditingController();
  final _mileageController = TextEditingController();
  final _tankController = TextEditingController();

  bool _saving = false;
  bool _prefilled = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _bikeNameController.dispose();
    _mileageController.dispose();
    _tankController.dispose();
    super.dispose();
  }

  /// Fills form controllers from the loaded profile, once.
  void _prefillIfNeeded(dynamic user) {
    if (_prefilled || user == null) return;
    _nameController.text = user.name as String;
    _ageController.text = '${user.age}';
    _phoneController.text = user.phone as String;
    _bikeNameController.text = user.bikeName as String;
    _mileageController.text = '${user.bikeMileage}';
    _tankController.text = '${user.fuelTankCapacity}';
    _prefilled = true;
  }

  // ---- Validators -------------------------------------------------------

  String? _requiredText(String? v, String field) {
    if (v == null || v.trim().isEmpty) return 'Enter $field';
    return null;
  }

  String? _positiveInt(String? v, String field, {int min = 1, int max = 120}) {
    if (v == null || v.trim().isEmpty) return 'Enter $field';
    final n = int.tryParse(v.trim());
    if (n == null) return '$field must be a whole number';
    if (n < min || n > max) return '$field must be between $min and $max';
    return null;
  }

  String? _positiveDouble(String? v, String field) {
    if (v == null || v.trim().isEmpty) return 'Enter $field';
    final n = double.tryParse(v.trim());
    if (n == null) return '$field must be a number';
    if (n <= 0) return '$field must be greater than 0';
    return null;
  }

  String? _phoneNumber(String? v) {
    if (v == null || v.trim().isEmpty) return 'Enter phone number';
    // Allow + and digits; require at least 10 digits total.
    final digits = v.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.length < 10) return 'Phone number must have at least 10 digits';
    return null;
  }

  // ---- Save -------------------------------------------------------------

  Future<void> _onSave() async {
    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid) return;

    setState(() => _saving = true);
    try {
      await ref.read(authRepositoryProvider).updateUserProfile(
            name: _nameController.text.trim(),
            age: int.parse(_ageController.text.trim()),
            phone: _phoneController.text.trim(),
            bikeName: _bikeNameController.text.trim(),
            bikeMileage: double.parse(_mileageController.text.trim()),
            fuelTankCapacity: double.parse(_tankController.text.trim()),
          );

      // Refresh the profile provider so Profile tab shows new data.
      ref.invalidate(currentUserProfileProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated'),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          duration: const Duration(seconds: 3),
          backgroundColor: AppColors.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('EDIT PROFILE', style: AppTextStyles.headlineSmall),
      ),
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.primaryNeon),
          ),
          error: (e, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Could not load profile.\n\n$e',
                style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.error),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (user) {
            _prefillIfNeeded(user);

            return Form(
              key: _formKey,
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  // Read-only email row — auth source of truth
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline_rounded,
                            size: 18, color: AppColors.textTertiary),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'EMAIL',
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: AppColors.textTertiary,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                user?.email ?? '',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  const _SectionLabel('PERSONAL'),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Name',
                    hint: 'Your full name',
                    controller: _nameController,
                    prefixIcon: Icons.person_outline_rounded,
                    textInputAction: TextInputAction.next,
                    enabled: !_saving,
                    validator: (v) => _requiredText(v, 'name'),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Age',
                          hint: 'e.g. 22',
                          controller: _ageController,
                          keyboardType: TextInputType.number,
                          prefixIcon: Icons.cake_outlined,
                          textInputAction: TextInputAction.next,
                          enabled: !_saving,
                          maxLength: 3,
                          validator: (v) => _positiveInt(v, 'age',
                              min: 13, max: 100),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 2,
                        child: AppTextField(
                          label: 'Phone',
                          hint: '10-digit number',
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          prefixIcon: Icons.phone_outlined,
                          textInputAction: TextInputAction.next,
                          enabled: !_saving,
                          maxLength: 15,
                          validator: _phoneNumber,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const _SectionLabel('BIKE'),
                  const SizedBox(height: 14),
                  AppTextField(
                    label: 'Bike Name',
                    hint: 'e.g. Royal Enfield Classic 350',
                    controller: _bikeNameController,
                    prefixIcon: Icons.two_wheeler_rounded,
                    textInputAction: TextInputAction.next,
                    enabled: !_saving,
                    validator: (v) => _requiredText(v, 'bike name'),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          label: 'Mileage (km/L)',
                          hint: 'e.g. 40',
                          controller: _mileageController,
                          keyboardType: const TextInputType
                              .numberWithOptions(decimal: true),
                          prefixIcon: Icons.speed_rounded,
                          textInputAction: TextInputAction.next,
                          enabled: !_saving,
                          validator: (v) => _positiveDouble(v, 'mileage'),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: AppTextField(
                          label: 'Fuel Tank (L)',
                          hint: 'e.g. 13',
                          controller: _tankController,
                          keyboardType: const TextInputType
                              .numberWithOptions(decimal: true),
                          prefixIcon: Icons.local_gas_station_outlined,
                          textInputAction: TextInputAction.done,
                          enabled: !_saving,
                          validator: (v) =>
                              _positiveDouble(v, 'tank capacity'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  AppPrimaryButton(
                    label: 'Save Changes',
                    icon: Icons.check_rounded,
                    isLoading: _saving,
                    onPressed: _saving ? null : _onSave,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.primaryNeon,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          text,
          style: AppTextStyles.labelMedium.copyWith(
            color: AppColors.primaryNeon,
            letterSpacing: 2,
          ),
        ),
      ],
    );
  }
}