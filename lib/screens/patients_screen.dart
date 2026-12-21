import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../l10n.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/motion.dart';

enum _PatientFilter { all, referral, normal }

class PatientsScreen extends StatefulWidget {
  final VoidCallback onNewScreening;
  final ValueChanged<Patient> onOpenResult;

  const PatientsScreen({
    super.key,
    required this.onNewScreening,
    required this.onOpenResult,
  });

  @override
  State<PatientsScreen> createState() => _PatientsScreenState();
}

class _PatientsScreenState extends State<PatientsScreen> {
  final _searchController = TextEditingController();
  _PatientFilter _filter = _PatientFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Patient> get _visible {
    return ClinicStore.instance.patients.where((p) {
      final okFilter = switch (_filter) {
        _PatientFilter.all => true,
        _PatientFilter.referral => p.grade.needsReferral,
        _PatientFilter.normal => p.grade == DrGrade.none,
      };
      return okFilter && p.matchesQuery(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final list = _visible;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Entrance(
            offsetY: 10,
            scale: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(t('Records')),
                const SizedBox(height: 6),
                Text(
                  t('Patients'),
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  t('Every screening, kept with the person it belongs to.'),
                  style: AppText.screenSub,
                ),
                const SizedBox(height: 14),
                AppButton(
                  label: t('New screening'),
                  icon: AppIcons.plus,
                  expand: true,
                  onPressed: widget.onNewScreening,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Search.
          TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: t('Search patient or ID…'),
              prefixIcon: const Icon(
                AppIcons.magnifyingGlass,
                size: 20,
                color: AppColors.hint,
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 44),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: t('Clear search'),
                      icon: const Icon(
                        AppIcons.x,
                        size: 18,
                        color: AppColors.muted,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Filters.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _FilterChip(
                label: t('All'),
                selected: _filter == _PatientFilter.all,
                onTap: () => setState(() => _filter = _PatientFilter.all),
              ),
              _FilterChip(
                label: t('Needs referral'),
                selected: _filter == _PatientFilter.referral,
                onTap: () => setState(() => _filter = _PatientFilter.referral),
              ),
              _FilterChip(
                label: t('Normal'),
                selected: _filter == _PatientFilter.normal,
                onTap: () => setState(() => _filter = _PatientFilter.normal),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (list.isEmpty)
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 34),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      AppIcons.magnifyingGlassMinus,
                      size: 30,
                      color: AppColors.hint,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t('No patients match that search.'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < list.length; i++) ...[
                    _PatientRow(
                      patient: list[i],
                      onTap: () => widget.onOpenResult(list[i]),
                    ),
                    if (i < list.length - 1)
                      const Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.border,
                      ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.94,
      child: Material(
        color: selected ? AppColors.navy : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? AppColors.navy : AppColors.border,
                width: 1.5,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PatientRow extends StatelessWidget {
  final Patient patient;
  final VoidCallback onTap;

  const _PatientRow({required this.patient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 13, 10, 13),
          child: Row(
            children: [
              PersonAvatar(
                initials: patient.initials,
                style: patient.avatarStyle,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      patient.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.personName,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${patient.id} · ${patient.age}',
                      style: AppText.personMeta,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${patient.dateLabel} · ${patient.eye.code}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.hint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GradeChip(patient.grade),
              const SizedBox(width: 2),
              const Icon(
                AppIcons.caretRight,
                size: 20,
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
