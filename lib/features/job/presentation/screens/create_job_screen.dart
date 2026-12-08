import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/fade_slide_in.dart';
import '../../../../shared/widgets/md_card.dart';
import '../../../../shared/widgets/md_text_field.dart';
import '../../../services/domain/entities/wash_service.dart';
import '../../../services/presentation/providers/service_providers.dart';
import '../providers/job_providers.dart';

class CreateJobScreen extends ConsumerStatefulWidget {
  const CreateJobScreen({super.key});

  @override
  ConsumerState<CreateJobScreen> createState() => _CreateJobScreenState();
}

class _CreateJobScreenState extends ConsumerState<CreateJobScreen> {
  static final _currency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final form = ref.watch(createJobFormProvider);
    final servicesAsync = ref.watch(branchServicesProvider);
    final filtered = servicesAsync.maybeWhen(
      data: (all) => all
          .where((s) => s.vehicleType == form.vehicleType && s.isActive)
          .toList(),
      orElse: () => const <WashService>[],
    );
    final total = filtered
        .where((s) => form.serviceIds.contains(s.id))
        .fold<int>(0, (a, b) => a + b.priceIdr);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Add vehicle'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          FadeSlideIn(
            child: Text(
              'Walk-in intake',
              style: theme.textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          FadeSlideIn(
            delay: const Duration(milliseconds: 40),
            child: Text(
              'Plate, vehicle type, and services for the queue.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: AppColors.inkMuted,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FadeSlideIn(
            delay: const Duration(milliseconds: 60),
            child: MdTextField(
              label: 'Plate number',
              hint: 'B 1234 ABC',
              prefixIcon: Icons.directions_car_outlined,
              textInputAction: TextInputAction.next,
              onChanged: (v) =>
                  ref.read(createJobFormProvider.notifier).setPlate(v),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          FadeSlideIn(
            delay: const Duration(milliseconds: 80),
            child: Text('Vehicle', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: AppSpacing.sm),
          FadeSlideIn(
            delay: const Duration(milliseconds: 90),
            child: Row(
              children: [
                Expanded(
                  child: _VehicleChoice(
                    label: 'Car',
                    icon: Icons.directions_car_filled_outlined,
                    selected: form.vehicleType == VehicleType.car,
                    onTap: () => ref
                        .read(createJobFormProvider.notifier)
                        .setVehicle(VehicleType.car),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _VehicleChoice(
                    label: 'Motorcycle',
                    icon: Icons.two_wheeler_outlined,
                    selected: form.vehicleType == VehicleType.motorcycle,
                    onTap: () => ref
                        .read(createJobFormProvider.notifier)
                        .setVehicle(VehicleType.motorcycle),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FadeSlideIn(
            delay: const Duration(milliseconds: 100),
            child: Text('Services', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: AppSpacing.sm),
          servicesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(
                child: CircularProgressIndicator(color: AppColors.coral),
              ),
            ),
            error: (e, _) => Text(
              '$e',
              style:
                  theme.textTheme.bodySmall?.copyWith(color: AppColors.danger),
            ),
            data: (_) {
              if (filtered.isEmpty) {
                return Text(
                  'No services for this vehicle type.',
                  style: theme.textTheme.bodyMedium,
                );
              }
              return Column(
                children: [
                  for (var i = 0; i < filtered.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: FadeSlideIn(
                        delay: Duration(milliseconds: 110 + i * 25),
                        child: _ServicePickRow(
                          service: filtered[i],
                          selected: form.serviceIds.contains(filtered[i].id),
                          onTap: () => ref
                              .read(createJobFormProvider.notifier)
                              .toggleService(filtered[i].id),
                          priceLabel: _currency.format(filtered[i].priceIdr),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          FadeSlideIn(
            delay: const Duration(milliseconds: 140),
            child: MdTextField(
              label: 'Notes (optional)',
              hint: 'Scratch, interior request…',
              prefixIcon: Icons.sticky_note_2_outlined,
              onChanged: (v) =>
                  ref.read(createJobFormProvider.notifier).setNotes(v),
            ),
          ),
          if (form.error != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(
              form.error!,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: AppColors.danger),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          FadeSlideIn(
            delay: const Duration(milliseconds: 160),
            child: SizedBox(
              width: double.infinity,
              height: AppSpacing.hitTarget,
              child: FilledButton(
                onPressed: form.submitting
                    ? null
                    : () async {
                        final job = await ref
                            .read(createJobFormProvider.notifier)
                            .submit();
                        if (job != null && context.mounted) {
                          context.go('/jobs/${job.id}');
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.coral,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                ),
                child: form.submitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        total > 0
                            ? 'Add to queue · ${_currency.format(total)}'
                            : 'Add to queue',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleChoice extends StatelessWidget {
  const _VehicleChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MdCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: AppColors.ink),
          const SizedBox(width: AppSpacing.sm),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ),
    );
  }
}

class _ServicePickRow extends StatelessWidget {
  const _ServicePickRow({
    required this.service,
    required this.selected,
    required this.onTap,
    required this.priceLabel,
  });

  final WashService service;
  final bool selected;
  final VoidCallback onTap;
  final String priceLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MdCard(
      selected: selected,
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            selected ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: selected ? AppColors.coral : AppColors.inkFaint,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (service.description != null)
                  Text(
                    service.description!,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          Text(
            priceLabel,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
