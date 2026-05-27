import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_state_provider.dart';
import '../../domain/entities/trip_plan.dart';
import '../providers/trip_planner_provider.dart';

const _monthLabels = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];

/// Default petrol price (Rs/litre) used for fuel-cost estimates.
/// Editable by the rider on the form.
const double _defaultPetrolPrice = 105.0;



/// Trip Planner input form.
///
/// Collects the seven trip inputs (route, dates, members, bike, budget)
/// plus distance and petrol price, builds a [TripPlan], stores it via
/// [tripPlannerProvider], and pushes the results screen.
class TripPlannerFormScreen extends ConsumerStatefulWidget {
  const TripPlannerFormScreen({super.key});

  @override
  ConsumerState<TripPlannerFormScreen> createState() =>
      _TripPlannerFormScreenState();
}

class _TripPlannerFormScreenState
    extends ConsumerState<TripPlannerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fromController = TextEditingController();
  final _toController = TextEditingController();
  final _distanceController = TextEditingController();
  final _budgetController = TextEditingController();
  final _petrolController =
      TextEditingController(text: _defaultPetrolPrice.toStringAsFixed(0));

  DateTime? _startDate;
  DateTime? _endDate;
  int _maxMembers = 1;

  // Set true once the user taps SUBMIT, so date errors only show after.
  bool _submitAttempted = false;

  @override
  void dispose() {
    _fromController.dispose();
    _toController.dispose();
    _distanceController.dispose();
    _budgetController.dispose();
    _petrolController.dispose();
    super.dispose();
  }

  // ---- Date pickers ------------------------------------------------------

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 2),
      builder: _datePickerTheme,
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        // Keep end date valid relative to start.
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _pickEndDate() async {
    final now = DateTime.now();
    final base = _startDate ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? base,
      firstDate: base,
      lastDate: DateTime(now.year + 2),
      builder: _datePickerTheme,
    );
    if (picked != null) {
      setState(() => _endDate = picked);
    }
  }

  /// Wraps the Material date picker in the Flame palette.
  Widget _datePickerTheme(BuildContext context, Widget? child) {
    return Theme(
      data: Theme.of(context).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.primaryNeon,
          onPrimary: Color(0xFF1A0A00),
          surface: AppColors.backgroundCard,
          onSurface: AppColors.textPrimary,
        ),
        dialogTheme: const DialogThemeData(
          backgroundColor: AppColors.backgroundSecondary,
        ),
      ),
      child: child!,
    );
  }

  // ---- Submit ------------------------------------------------------------

  void _onSubmit() {
    setState(() => _submitAttempted = true);

    final formValid = _formKey.currentState?.validate() ?? false;
    final datesValid = _startDate != null && _endDate != null;

    if (!formValid || !datesValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all fields correctly'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final user = ref.read(currentUserProfileProvider).value;
    final bikeName =
        (user?.bikeName.trim().isNotEmpty ?? false) ? user!.bikeName : 'My Bike';
    final bikeMileage =
        (user != null && user.bikeMileage > 0) ? user.bikeMileage : 40.0;

    final trip = TripPlan(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fromLocation: _fromController.text.trim(),
      toLocation: _toController.text.trim(),
      startDate: _startDate!,
      endDate: _endDate!,
      maxMembers: _maxMembers,
      bikeName: bikeName,
      bikeMileage: bikeMileage,
      distanceKm: double.parse(_distanceController.text.trim()),
      estimatedBudget: double.parse(_budgetController.text.trim()),
      petrolPricePerLitre: double.parse(_petrolController.text.trim()),
      createdAt: DateTime.now(),
    );

    ref.read(tripPlannerProvider.notifier).addTrip(trip);
    context.pushReplacement(AppRoutes.tripResults, extra: trip);
  }

  // ---- Validators --------------------------------------------------------

  String? _requiredText(String? v, String field) {
    if (v == null || v.trim().isEmpty) return 'Enter $field';
    return null;
  }

  String? _positiveNumber(String? v, String field) {
    if (v == null || v.trim().isEmpty) return 'Enter $field';
    final n = double.tryParse(v.trim());
    if (n == null) return '$field must be a number';
    if (n <= 0) return '$field must be greater than 0';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProfileProvider).value;
    final bikeName =
        (user?.bikeName.trim().isNotEmpty ?? false) ? user!.bikeName : null;
    final bikeMileage = (user != null && user.bikeMileage > 0)
        ? user.bikeMileage
        : null;

    return Scaffold(
      backgroundColor: AppColors.backgroundPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundPrimary,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        title: Text('PLAN TRIP', style: AppTextStyles.headlineSmall),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              // ---- Route section ----
              const _SectionLabel('ROUTE'),
              const SizedBox(height: 14),
              AppTextField(
                label: 'From',
                hint: 'e.g. Salem',
                controller: _fromController,
                prefixIcon: Icons.trip_origin,
                textInputAction: TextInputAction.next,
                validator: (v) => _requiredText(v, 'start location'),
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Destination',
                hint: 'e.g. Ooty',
                controller: _toController,
                prefixIcon: Icons.place_outlined,
                textInputAction: TextInputAction.next,
                validator: (v) => _requiredText(v, 'destination'),
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Trip Distance (KM)',
                hint: 'e.g. 220',
                controller: _distanceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.straighten_rounded,
                textInputAction: TextInputAction.next,
                validator: (v) => _positiveNumber(v, 'distance'),
              ),

              const SizedBox(height: 28),

              // ---- Schedule section ----
              const _SectionLabel('SCHEDULE'),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: 'Start Date',
                      value: _startDate,
                      hasError: _submitAttempted && _startDate == null,
                      onTap: _pickStartDate,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _DateField(
                      label: 'End Date',
                      value: _endDate,
                      hasError: _submitAttempted && _endDate == null,
                      onTap: _pickEndDate,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ---- Group section ----
              const _SectionLabel('GROUP'),
              const SizedBox(height: 14),
              _MemberStepper(
                value: _maxMembers,
                onChanged: (v) => setState(() => _maxMembers = v),
              ),

              const SizedBox(height: 28),

              // ---- Bike section ----
              const _SectionLabel('BIKE'),
              const SizedBox(height: 14),
              _BikeCard(
                bikeName: bikeName,
                bikeMileage: bikeMileage,
              ),

              const SizedBox(height: 28),

              // ---- Budget section ----
              const _SectionLabel('BUDGET'),
              const SizedBox(height: 14),
              AppTextField(
                label: 'Estimated Budget (₹)',
                hint: 'e.g. 5000',
                controller: _budgetController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.account_balance_wallet_outlined,
                textInputAction: TextInputAction.next,
                validator: (v) => _positiveNumber(v, 'budget'),
              ),
              const SizedBox(height: 18),
              AppTextField(
                label: 'Petrol Price (₹ / litre)',
                hint: '105',
                controller: _petrolController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                prefixIcon: Icons.local_gas_station_outlined,
                textInputAction: TextInputAction.done,
                validator: (v) => _positiveNumber(v, 'petrol price'),
              ),

              const SizedBox(height: 32),

              AppPrimaryButton(
                label: 'Calculate Trip',
                icon: Icons.calculate_rounded,
                onPressed: _onSubmit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Uppercase section label with an orange accent bar.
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

/// Tappable date field — mirrors AppTextField's look but opens a picker.
class _DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final bool hasError;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.hasError,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError ? AppColors.danger : AppColors.border;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.backgroundCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded,
                      size: 18, color: AppColors.textTertiary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      value == null
                          ? 'Select'
                          : _shortLabel(value!),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: value == null
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            'Pick a date',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.danger,
            ),
          ),
        ],
      ],
    );
  }

  static String _shortLabel(DateTime d) =>
      '${d.day} ${_monthLabels[d.month - 1]}';
}

/// Stepper for choosing trip group size (1–10 riders).
class _MemberStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _MemberStepper({required this.value, required this.onChanged});

  static const int _min = 1;
  static const int _max = 10;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.group_rounded,
              size: 20, color: AppColors.primaryNeon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Max Members', style: AppTextStyles.titleSmall),
                Text(
                  value == 1 ? 'Solo ride' : '$value riders',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          _StepButton(
            icon: Icons.remove_rounded,
            enabled: value > _min,
            onTap: () => onChanged(value - 1),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: AppTextStyles.headlineSmall,
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            enabled: value < _max,
            onTap: () => onChanged(value + 1),
          ),
        ],
      ),
    );
  }
}

/// Round +/- button used by the member stepper.
class _StepButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: enabled
                ? AppColors.primaryNeon.withValues(alpha: 0.12)
                : AppColors.backgroundElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: enabled
                  ? AppColors.primaryNeon.withValues(alpha: 0.4)
                  : AppColors.border,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: enabled
                ? AppColors.primaryNeon
                : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

/// Read-only card showing the rider's bike, auto-filled from their profile.
class _BikeCard extends StatelessWidget {
  final String? bikeName;
  final double? bikeMileage;

  const _BikeCard({required this.bikeName, required this.bikeMileage});

  @override
  Widget build(BuildContext context) {
    final hasBike = bikeName != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryNeon.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.two_wheeler_rounded,
                color: AppColors.primaryNeon, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasBike ? bikeName!.toUpperCase() : 'NO BIKE ON PROFILE',
                  style: AppTextStyles.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  hasBike && bikeMileage != null
                      ? '${bikeMileage!.toStringAsFixed(0)} km/l · used for fuel math'
                      : 'Default 40 km/l used for fuel math',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Icon(
            Icons.lock_outline_rounded,
            size: 16,
            color: AppColors.textTertiary.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}