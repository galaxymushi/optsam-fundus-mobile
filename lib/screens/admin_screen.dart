import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import '../icons.dart';

import '../app_state.dart';
import '../auth.dart';
import '../clinic_access.dart';
import '../l10n.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_toggle.dart';
import '../widgets/motion.dart';

/// Optsam admin console: review clinic requests, approve or reject clinics,
/// and manage Optsam admins. Firestore rules allow this screen's data for
/// Optsam admins only.
class AdminScreen extends StatefulWidget {
  final String uid;

  const AdminScreen({super.key, required this.uid});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _filter = 1; // 0 all, 1 pending, 2 approved, 3 rejected
  String? _busyClinicId;
  bool _adminBusy = false;

  late Stream<QuerySnapshot<Map<String, dynamic>>> _clinicsStream;
  late Stream<QuerySnapshot<Map<String, dynamic>>> _adminsStream;

  @override
  void initState() {
    super.initState();
    _clinicsStream = ClinicAccess.instance.clinicsStream();
    _adminsStream = ClinicAccess.instance.adminsStream();
  }

  void _retry() {
    setState(() {
      _clinicsStream = ClinicAccess.instance.clinicsStream();
      _adminsStream = ClinicAccess.instance.adminsStream();
    });
  }

  Future<void> _signOut() async {
    final ok = await showScaleFadeDialog<bool>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t('Sign out of this account?')),
          content: Text(
            t('Your records stay safe in your account.'),
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t('Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t('Sign out')),
            ),
          ],
        );
      },
    );
    if (ok == true) {
      await AuthService.instance.signOut();
    }
  }

  Future<void> _reviewClinic({
    required String clinicId,
    required String clinicName,
    required bool approve,
  }) async {
    if (_busyClinicId != null) return;
    final ok = await showScaleFadeDialog<bool>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t(approve ? 'Approve clinic?' : 'Reject clinic?')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                clinicName,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                t(
                  approve
                      ? 'Approve this clinic? It will open the app and get its own private records.'
                      : 'Reject this clinic? The clinic will not be able to use the app.',
                ),
                style: const TextStyle(fontSize: 13.5, height: 1.5),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t('Cancel')),
            ),
            FilledButton(
              style: approve
                  ? null
                  : FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t(approve ? 'Approve' : 'Reject')),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    if (!mounted) return;
    setState(() => _busyClinicId = clinicId);
    try {
      await ClinicAccess.instance.reviewClinic(
        clinicId: clinicId,
        approve: approve,
        adminUid: widget.uid,
      );
      if (!mounted) return;
      showAppToast(context, t(approve ? 'Clinic approved' : 'Clinic rejected'));
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, t('Could not update the clinic. Try again.'));
    } finally {
      if (mounted) setState(() => _busyClinicId = null);
    }
  }

  Future<void> _addAdmin() async {
    if (_adminBusy) return;
    final result = await showScaleFadeDialog<_NewAdmin>(
      context,
      builder: (_) => const _AddAdminDialog(),
    );
    if (result == null || !mounted) return;
    if (result.uid == widget.uid) {
      showAppToast(context, t('You are already an admin.'));
      return;
    }
    setState(() => _adminBusy = true);
    try {
      await ClinicAccess.instance.addAdmin(
        uid: result.uid,
        email: result.email,
        addedBy: widget.uid,
      );
      if (!mounted) return;
      showAppToast(context, t('Admin added'));
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, t('Could not add admin. Check the UID and try again.'));
    } finally {
      if (mounted) setState(() => _adminBusy = false);
    }
  }

  Future<void> _removeAdmin(String adminUid, String email) async {
    if (_adminBusy) return;
    if (adminUid == widget.uid) {
      showAppToast(context, t('You cannot remove your own admin access.'));
      return;
    }
    final ok = await showScaleFadeDialog<bool>(
      context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(t('Remove admin?')),
          content: Text(
            '$email\n\n${t('Remove this admin? They will lose the Optsam admin screen.')}',
            style: const TextStyle(fontSize: 13.5, height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(t('Cancel')),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(t('Remove')),
            ),
          ],
        );
      },
    );
    if (ok != true) return;
    if (!mounted) return;
    setState(() => _adminBusy = true);
    try {
      await ClinicAccess.instance.removeAdmin(adminUid);
      if (!mounted) return;
      showAppToast(context, t('Admin removed'));
    } catch (_) {
      if (!mounted) return;
      showAppToast(context, t('Could not remove the admin. Try again.'));
    } finally {
      if (mounted) setState(() => _adminBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: appLanguage,
      builder: (context, _, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.page,
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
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
                  Eyebrow(t('Optsam admin'), icon: AppIcons.shieldCheck),
                  const SizedBox(height: 6),
                  Text(
                    t('Clinic requests'),
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    t(
                      'Review clinic requests. Approve or reject clinics, and manage Optsam admins.',
                    ),
                    style: AppText.screenSub,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        AppIcons.user,
                        size: 15,
                        color: AppColors.hint,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${t('Signed in as')} ${AuthService.instance.email}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildClinicsSection(context),
            const SizedBox(height: 16),
            _buildAdminsSection(context),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    AppIcons.lock,
                    size: 18,
                    color: AppColors.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      t(
                        'Clinic records stay private to each clinic. Optsam admins cannot read patient records.',
                      ),
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.page,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 76,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Align(
        alignment: Alignment.centerLeft,
        child: Image.asset(
          'assets/images/optsam_logo.png',
          height: 30,
          semanticLabel: 'Optsam Fundus',
        ),
      ),
      actions: [
        const LanguageToggle(showToast: false),
        const SizedBox(width: 2),
        IconButton(
          tooltip: t('Sign out'),
          onPressed: _signOut,
          icon: const Icon(
            AppIcons.logout,
            size: 21,
            color: AppColors.muted,
          ),
        ),
        const SizedBox(width: 8),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: AppColors.border),
      ),
    );
  }

  Widget _buildClinicsSection(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _clinicsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorCard(
            message: t(
              'Could not load clinics. Check your internet connection.',
            ),
            onRetry: _retry,
          );
        }
        if (!snapshot.hasData) {
          return const _LoadingCard();
        }
        final docs = snapshot.data!.docs;
        final pending = _countStatus(docs, 'pending');
        final approved = _countStatus(docs, 'approved');
        final rejected = _countStatus(docs, 'rejected');

        final filtered = docs.where((doc) {
          if (_filter == 0) return true;
          final status =
              (doc.data()['status'] as String?) ?? 'pending';
          if (_filter == 1) return status == 'pending';
          if (_filter == 2) return status == 'approved';
          return status == 'rejected';
        }).toList();

        final emptyText = switch (_filter) {
          0 => 'No clinic requests yet.',
          1 => 'No pending clinic requests.',
          2 => 'No approved clinics yet.',
          _ => 'No rejected clinics yet.',
        };

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatsRow(
              pending: pending,
              approved: approved,
              rejected: rejected,
            ),
            const SizedBox(height: 12),
            _FilterBar(
              selected: _filter,
              onChanged: (i) => setState(() => _filter = i),
            ),
            const SizedBox(height: 12),
            if (filtered.isEmpty)
              _EmptyCard(message: t(emptyText))
            else
              for (var i = 0; i < filtered.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _ClinicCard(
                  key: ValueKey('clinic-${filtered[i].id}'),
                  data: filtered[i].data(),
                  busy: _busyClinicId == filtered[i].id,
                  locked: _busyClinicId != null,
                  onApprove: () => _reviewClinic(
                    clinicId: filtered[i].id,
                    clinicName:
                        (filtered[i].data()['name'] as String?) ?? '',
                    approve: true,
                  ),
                  onReject: () => _reviewClinic(
                    clinicId: filtered[i].id,
                    clinicName:
                        (filtered[i].data()['name'] as String?) ?? '',
                    approve: false,
                  ),
                ),
              ],
          ],
        );
      },
    );
  }

  Widget _buildAdminsSection(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _adminsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _ErrorCard(
            message: t(
              'Could not load admins. Check your internet connection.',
            ),
            onRetry: _retry,
          );
        }
        if (!snapshot.hasData) {
          return const _LoadingCard();
        }
        final docs = snapshot.data!.docs;
        return AppCard(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardHead(
                icon: AppIcons.shieldCheck,
                title: t('Admins'),
                subtitle: t(
                  'Only Optsam admins can see clinic requests and manage admins.',
                ),
              ),
              const SizedBox(height: 10),
              if (docs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    t('No admins found.'),
                    style: const TextStyle(color: AppColors.muted),
                  ),
                )
              else
                for (var i = 0; i < docs.length; i++) ...[
                  if (i > 0)
                    const Divider(height: 1, color: AppColors.border),
                  _AdminRow(
                    key: ValueKey('admin-${docs[i].id}'),
                    email:
                        (docs[i].data()['email'] as String?) ?? docs[i].id,
                    uid: docs[i].id,
                    isSelf: docs[i].id == widget.uid,
                    busy: _adminBusy,
                    onRemove: () => _removeAdmin(
                      docs[i].id,
                      (docs[i].data()['email'] as String?) ?? docs[i].id,
                    ),
                  ),
                ],
              const SizedBox(height: 12),
              AppButton(
                label: t('Add admin'),
                icon: AppIcons.plus,
                kind: AppButtonKind.soft,
                expand: true,
                loading: _adminBusy,
                onPressed: _adminBusy ? null : _addAdmin,
              ),
              const SizedBox(height: 10),
              Text(
                t(
                  'New admins must sign in once so Firebase creates their user ID. Copy the UID from Firebase Authentication, then paste it here.',
                ),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  int _countStatus(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String status,
  ) {
    var count = 0;
    for (final doc in docs) {
      if (((doc.data()['status'] as String?) ?? 'pending') == status) {
        count++;
      }
    }
    return count;
  }
}

class _NewAdmin {
  final String email;
  final String uid;

  const _NewAdmin(this.email, this.uid);
}

class _AddAdminDialog extends StatefulWidget {
  const _AddAdminDialog();

  @override
  State<_AddAdminDialog> createState() => _AddAdminDialogState();
}

class _AddAdminDialogState extends State<_AddAdminDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _uidCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _uidCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _NewAdmin(_emailCtrl.text.trim().toLowerCase(), _uidCtrl.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(t('Add admin')),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t(
                  'New admins must sign in once so Firebase creates their user ID. Copy the UID from Firebase Authentication, then paste it here.',
                ),
                style: const TextStyle(
                  fontSize: 12.5,
                  height: 1.45,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                t('Email'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                autocorrect: false,
                decoration: const InputDecoration(
                  hintText: 'admin@optsam.org',
                  prefixIcon: Icon(
                    AppIcons.mail,
                    size: 20,
                    color: AppColors.hint,
                  ),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return t('Enter your email');
                  final ok = RegExp(
                    r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                  ).hasMatch(v);
                  if (!ok) return t('Enter a valid email address');
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Text(
                t('User ID (UID)'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _uidCtrl,
                autocorrect: false,
                decoration: const InputDecoration(
                  hintText: 'Firebase UID',
                  prefixIcon: Icon(
                    AppIcons.key,
                    size: 20,
                    color: AppColors.hint,
                  ),
                ),
                validator: (value) {
                  final v = (value ?? '').trim();
                  if (v.isEmpty) return t('Enter the user ID (UID)');
                  if (v.length < 6) {
                    return t('UID must be at least 6 characters');
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t('Cancel')),
        ),
        FilledButton(onPressed: _submit, child: Text(t('Add'))),
      ],
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int pending;
  final int approved;
  final int rejected;

  const _StatsRow({
    required this.pending,
    required this.approved,
    required this.rejected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatBox(
            count: pending,
            label: t('Pending'),
            color: AppColors.amber,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            count: approved,
            label: t('Approved'),
            color: AppColors.success,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatBox(
            count: rejected,
            label: t('Rejected'),
            color: AppColors.danger,
          ),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final int count;
  final String label;
  final Color color;

  const _StatBox({
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '$count',
            style: const TextStyle(
              fontFamily: AppTheme.display,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              height: 1,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;

  const _FilterBar({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final labels = [
      t('All clinics'),
      t('Pending'),
      t('Approved'),
      t('Rejected'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            _FilterPill(
              label: labels[i],
              selected: selected == i,
              onTap: () => onChanged(i),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressScale(
      scale: 0.96,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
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

class _ClinicCard extends StatelessWidget {
  final Map<String, dynamic> data;
  final bool busy;
  final bool locked;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const _ClinicCard({
    super.key,
    required this.data,
    required this.busy,
    required this.locked,
    required this.onApprove,
    required this.onReject,
  });

  String _text(String key) => (data[key] as String?) ?? '';

  String _requestedOn() {
    final value = data['createdAt'];
    if (value is Timestamp) {
      return '${t('Requested on')} ${_formatDate(value.toDate())}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final status = _text('status').isEmpty ? 'pending' : _text('status');
    final name = _text('name');
    final place = _text('place');
    final doctor = _text('doctorName');
    final ownerEmail = _text('ownerEmail');
    final requestedOn = _requestedOn();
    final details = [place, doctor].where((v) => v.isNotEmpty).join(' · ');

    return AppCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  AppIcons.hospital,
                  size: 21,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? t('Clinic') : name,
                      style: AppText.personName,
                    ),
                    if (details.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(details, style: AppText.personMeta),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StatusPill(status: status),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          if (ownerEmail.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  const Icon(
                    AppIcons.mail,
                    size: 15,
                    color: AppColors.hint,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      ownerEmail,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (requestedOn.isNotEmpty)
            Row(
              children: [
                const Icon(
                  AppIcons.clock,
                  size: 15,
                  color: AppColors.hint,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    requestedOn,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.muted,
                    ),
                  ),
                ),
              ],
            ),
          if (status == 'pending') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: t('Reject'),
                    icon: AppIcons.x,
                    kind: AppButtonKind.ghost,
                    onPressed: (busy || locked) ? null : onReject,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    label: t('Approve'),
                    icon: AppIcons.check,
                    loading: busy,
                    onPressed: (busy || locked) ? null : onApprove,
                  ),
                ),
              ],
            ),
          ] else if (status == 'rejected') ...[
            const SizedBox(height: 12),
            AppButton(
              label: t('Approve'),
              icon: AppIcons.check,
              expand: true,
              loading: busy,
              onPressed: (busy || locked) ? null : onApprove,
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;
    switch (status) {
      case 'approved':
        bg = AppColors.successSoft;
        fg = AppColors.success;
        label = 'Approved';
        break;
      case 'rejected':
        bg = AppColors.dangerSoft;
        fg = AppColors.danger;
        label = 'Rejected';
        break;
      default:
        bg = AppColors.amberSoft;
        fg = AppColors.amber;
        label = 'Pending';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        t(label),
        style: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _AdminRow extends StatelessWidget {
  final String email;
  final String uid;
  final bool isSelf;
  final bool busy;
  final VoidCallback onRemove;

  const _AdminRow({
    super.key,
    required this.email,
    required this.uid,
    required this.isSelf,
    required this.busy,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              AppIcons.shieldCheck,
              size: 19,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.personName,
                ),
                const SizedBox(height: 1),
                Text(
                  'UID: $uid',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.personMeta,
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (isSelf)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                t('You'),
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDeep,
                ),
              ),
            )
          else
            TextButton.icon(
              onPressed: busy ? null : onRemove,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.danger,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 34),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(AppIcons.x, size: 16),
              label: Text(t('Remove')),
            ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String message;

  const _EmptyCard({required this.message});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Row(
        children: [
          const Icon(AppIcons.info, size: 19, color: AppColors.hint),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                AppIcons.warning,
                size: 19,
                color: AppColors.danger,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            label: t('Try again'),
            icon: AppIcons.repeat,
            kind: AppButtonKind.ghost,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}
