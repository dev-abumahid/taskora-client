import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/referral_program_settings_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

class AdminReferralSettingsPage extends ConsumerStatefulWidget {
  const AdminReferralSettingsPage({super.key});

  @override
  ConsumerState<AdminReferralSettingsPage> createState() =>
      _AdminReferralSettingsPageState();
}

class _AdminReferralSettingsPageState
    extends ConsumerState<AdminReferralSettingsPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final GlobalKey<_ProgramSettingsFormState> _seekerFormKey =
      GlobalKey<_ProgramSettingsFormState>();
  final GlobalKey<_ProgramSettingsFormState> _providerFormKey =
      GlobalKey<_ProgramSettingsFormState>();
  bool _isSaving = false;

  _ProgramSettingsFormState? get _activeForm => _tabController.index == 0
      ? _seekerFormKey.currentState
      : _providerFormKey.currentState;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final form = _activeForm;
    if (form == null || _isSaving) return;
    setState(() => _isSaving = true);
    try {
      await form.save();
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _handleDiscard() {
    final form = _activeForm;
    if (form == null) return;
    form.reset();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF374151),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        content: const Row(
          children: [
            Icon(Icons.undo_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Form changes discarded', style: TextStyle(fontSize: 13)),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildStickyHeader(BuildContext context, double horizontalPadding) {
    final isMobile = LayoutUtils.isMobile(context);
    final activeIndex = _tabController.index;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Container(
        width: double.infinity,
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            // Segmented Pill Tabs
            _buildTabPill(
              label: isMobile ? 'Seeker' : 'Seeker Program',
              icon: Icons.person_search_rounded,
              activeColor: AppColors.primaryNew,
              isSelected: activeIndex == 0,
              onTap: () {
                _tabController.animateTo(0);
                setState(() {});
              },
              isMobile: isMobile,
            ),
            const SizedBox(width: 4),
            _buildTabPill(
              label: isMobile ? 'Provider' : 'Provider Program',
              icon: Icons.handyman_rounded,
              activeColor: const Color(0xFF6D28D9),
              isSelected: activeIndex == 1,
              onTap: () {
                _tabController.animateTo(1);
                setState(() {});
              },
              isMobile: isMobile,
            ),
            const Spacer(),
            // Top Action Buttons (Placed in red marked section)
            PrimaryButton(
              label: isMobile ? 'Discard' : 'Discard Changes',
              isOutlined: true,
              onPressed: _isSaving ? () {} : _handleDiscard,
              textColor: const Color(0xFF374151),
              borderSide: const BorderSide(color: Color(0xFFD1D5DB)),
              color: Colors.white,
              height: 36,
              width: null,
              fontSize: isMobile ? 12 : 13,
              fontWeight: FontWeight.w500,
              borderRadius: BorderRadius.circular(8),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 12 : 16,
              ),
            ),
            const SizedBox(width: 8),
            PrimaryButton(
              label: isMobile ? 'Save' : 'Save Settings',
              isLoading: _isSaving,
              onPressed: _isSaving ? () {} : _handleSave,
              color: activeIndex == 0
                  ? AppColors.primaryNew
                  : const Color(0xFF6D28D9),
              textColor: Colors.white,
              prefixIcon: Icons.check_rounded,
              height: 36,
              width: null,
              fontSize: isMobile ? 12 : 13,
              fontWeight: FontWeight.w600,
              borderRadius: BorderRadius.circular(8),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 14 : 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabPill({
    required String label,
    required IconData icon,
    required Color activeColor,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isMobile,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 10 : 16,
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: isSelected
              ? Border.all(color: activeColor.withValues(alpha: 0.25))
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.08),
                    blurRadius: 6,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: isMobile ? 14 : 16,
              color: isSelected ? activeColor : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: isMobile ? 12.5 : 13.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeColor : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    final horizontalPadding = isMobile
        ? AppDimens.md
        : (isMobileOrTablet ? AppDimens.lg : AppDimens.pageHPadding);
    final verticalPadding = isMobile ? AppDimens.md : AppDimens.xl;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Header section
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              verticalPadding,
              horizontalPadding,
              AppDimens.md,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PageBar(title: 'Referral Program Settings'),
                  // const SizedBox(height: AppDimens.xs),
                  // const Text(
                  //   'Configure referral rules, dual reward amounts, milestone qualifications, and anti-fraud velocity limits for both Seeker and Provider programs.',
                  //   style: TextStyle(
                  //     color: AppColors.textSecondary,
                  //     fontSize: AppDimens.fontMd,
                  //   ),
                  // ),
                ],
              ),
            ),
          ),

          // Pinned Sticky Tab Selector with Action Buttons
          SliverPersistentHeader(
            pinned: true,
            delegate: _StickyTabBarDelegate(
              height: 60.0,
              child: _buildStickyHeader(context, horizontalPadding),
            ),
          ),

          // Main Tab Content
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              AppDimens.lg,
              horizontalPadding,
              verticalPadding,
            ),
            sliver: SliverToBoxAdapter(
              child: AnimatedBuilder(
                animation: _tabController,
                builder: (context, _) {
                  final isSeeker = _tabController.index == 0;
                  return isSeeker
                      ? _ProgramSettingsTab(
                          key: const ValueKey('tab_seeker'),
                          program: 'seeker',
                          formKey: _seekerFormKey,
                        )
                      : _ProgramSettingsTab(
                          key: const ValueKey('tab_provider'),
                          program: 'provider',
                          formKey: _providerFormKey,
                        );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double height;

  _StickyTabBarDelegate({
    required this.child,
    this.height = 60.0,
  });

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Material(
        color: AppColors.background,
        child: Center(child: child),
      ),
    );
  }

  @override
  bool shouldRebuild(_StickyTabBarDelegate oldDelegate) {
    return oldDelegate.child != child || oldDelegate.height != height;
  }
}

class _ProgramSettingsTab extends ConsumerWidget {
  final String program;
  final GlobalKey<_ProgramSettingsFormState> formKey;

  const _ProgramSettingsTab({
    super.key,
    required this.program,
    required this.formKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(adminProgramSettingsProvider(program));

    return settingsAsync.when(
      data: (data) => _ProgramSettingsForm(
        key: formKey,
        initialData: data,
        program: program,
      ),
      loading: () => Container(
        height: 350,
        alignment: Alignment.center,
        child: const CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryNew),
        ),
      ),
      error: (err, stack) => Container(
        height: 250,
        padding: const EdgeInsets.all(AppDimens.lg),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded,
                  size: 40, color: AppColors.error),
              const SizedBox(height: AppDimens.sm),
              Text(
                'Failed to load $program referral settings',
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF111827),
                ),
              ),
              const SizedBox(height: AppDimens.xs),
              Text(
                err.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: AppDimens.fontSm,
                  color: Color(0xFF6B7280),
                ),
              ),
              const SizedBox(height: AppDimens.md),
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(adminProgramSettingsProvider(program).notifier)
                      .reload();
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFD1D5DB)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgramSettingsForm extends ConsumerStatefulWidget {
  final ReferralProgramSettingsModel initialData;
  final String program;

  const _ProgramSettingsForm({
    super.key,
    required this.initialData,
    required this.program,
  });

  @override
  ConsumerState<_ProgramSettingsForm> createState() =>
      _ProgramSettingsFormState();
}

class _ProgramSettingsFormState extends ConsumerState<_ProgramSettingsForm> {
  late bool _enabled;
  late final TextEditingController _regRewardCtrl;
  late final TextEditingController _refRewardCtrl;
  late final TextEditingController _minTaskCtrl;
  late bool _unlimitedReferrals;
  late final TextEditingController _maxReferralsCtrl;
  late final TextEditingController _holdingPeriodCtrl;
  late final TextEditingController _cashbackUsageCtrl;
  late bool _withdrawalEnabled;
  late final TextEditingController _minWithdrawalCtrl;
  late bool _requireSeekerReview;
  late final TextEditingController _qualificationWindowCtrl;
  late final TextEditingController _velocityLimitCtrl;

  @override
  void initState() {
    super.initState();
    final d = widget.initialData;
    _enabled = d.enabled;
    _regRewardCtrl = TextEditingController(
      text: d.registrationReward.toStringAsFixed(0),
    );
    _refRewardCtrl = TextEditingController(
      text: d.referralReward.toStringAsFixed(0),
    );
    _minTaskCtrl = TextEditingController(
      text: d.minimumTaskAmount.toStringAsFixed(0),
    );
    _unlimitedReferrals = d.unlimitedReferrals;
    _maxReferralsCtrl = TextEditingController(
      text: d.maxSuccessfulReferrals?.toString() ?? '',
    );
    _holdingPeriodCtrl = TextEditingController(
      text: d.holdingPeriodDays.toString(),
    );
    _cashbackUsageCtrl = TextEditingController(
      text: d.cashbackUsagePercent?.toStringAsFixed(0) ?? '50',
    );
    _withdrawalEnabled = d.withdrawalEnabled;
    _minWithdrawalCtrl = TextEditingController(
      text: d.minimumWithdrawalAmount.toStringAsFixed(0),
    );
    _requireSeekerReview = d.requireSeekerReview;
    _qualificationWindowCtrl = TextEditingController(
      text: d.qualificationWindowDays?.toString() ?? '',
    );
    _velocityLimitCtrl = TextEditingController(
      text: d.velocityLimit24h.toString(),
    );
  }

  @override
  void didUpdateWidget(_ProgramSettingsForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialData.updatedAt != widget.initialData.updatedAt ||
        oldWidget.program != widget.program) {
      _resetForm();
    }
  }

  @override
  void dispose() {
    _regRewardCtrl.dispose();
    _refRewardCtrl.dispose();
    _minTaskCtrl.dispose();
    _maxReferralsCtrl.dispose();
    _holdingPeriodCtrl.dispose();
    _cashbackUsageCtrl.dispose();
    _minWithdrawalCtrl.dispose();
    _qualificationWindowCtrl.dispose();
    _velocityLimitCtrl.dispose();
    super.dispose();
  }

  void reset() {
    _resetForm();
  }

  void _resetForm() {
    final d = widget.initialData;
    setState(() {
      _enabled = d.enabled;
      _regRewardCtrl.text = d.registrationReward.toStringAsFixed(0);
      _refRewardCtrl.text = d.referralReward.toStringAsFixed(0);
      _minTaskCtrl.text = d.minimumTaskAmount.toStringAsFixed(0);
      _unlimitedReferrals = d.unlimitedReferrals;
      _maxReferralsCtrl.text = d.maxSuccessfulReferrals?.toString() ?? '';
      _holdingPeriodCtrl.text = d.holdingPeriodDays.toString();
      _cashbackUsageCtrl.text =
          d.cashbackUsagePercent?.toStringAsFixed(0) ?? '50';
      _withdrawalEnabled = d.withdrawalEnabled;
      _minWithdrawalCtrl.text = d.minimumWithdrawalAmount.toStringAsFixed(0);
      _requireSeekerReview = d.requireSeekerReview;
      _qualificationWindowCtrl.text =
          d.qualificationWindowDays?.toString() ?? '';
      _velocityLimitCtrl.text = d.velocityLimit24h.toString();
    });
  }

  Future<void> save() async {
    final messenger = ScaffoldMessenger.of(context);

    try {
      final regReward = double.tryParse(_regRewardCtrl.text) ?? 0.0;
      final refReward = double.tryParse(_refRewardCtrl.text) ?? 0.0;
      final minTask = double.tryParse(_minTaskCtrl.text) ?? 100.0;
      final holdingDays = int.tryParse(_holdingPeriodCtrl.text) ?? 7;
      final velocityLimit = int.tryParse(_velocityLimitCtrl.text) ?? 10;
      final minWithdrawal = double.tryParse(_minWithdrawalCtrl.text) ?? 0.0;
      final maxRefs = int.tryParse(_maxReferralsCtrl.text);
      final qualWindow = int.tryParse(_qualificationWindowCtrl.text);
      final cashbackUsage = double.tryParse(_cashbackUsageCtrl.text);

      final payload = <String, dynamic>{
        'enabled': _enabled,
        'registrationReward': regReward,
        'referralReward': refReward,
        'minimumTaskAmount': minTask,
        'unlimitedReferrals': _unlimitedReferrals,
        'maxSuccessfulReferrals': _unlimitedReferrals ? null : maxRefs,
        'holdingPeriodDays': holdingDays,
        'cashbackUsagePercent':
            widget.program == 'seeker' ? cashbackUsage : null,
        'withdrawalEnabled':
            widget.program == 'provider' ? _withdrawalEnabled : false,
        'eligibleTaskTypes': widget.initialData.eligibleTaskTypes.isNotEmpty
            ? widget.initialData.eligibleTaskTypes
            : ['bidding_single_task'],
        'requireSeekerReview': _requireSeekerReview,
        'qualificationWindowDays': qualWindow,
        'velocityLimit24h': velocityLimit,
        'minimumWithdrawalAmount':
            widget.program == 'provider' ? minWithdrawal : 0.0,
      };

      if (widget.initialData.programLiveFrom != null) {
        payload['programLiveFrom'] = widget.initialData.programLiveFrom;
      }

      await ref
          .read(adminProgramSettingsProvider(widget.program).notifier)
          .updateSettings(payload);

      messenger.showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Colors.white, size: 20),
              const SizedBox(width: AppDimens.sm),
              Expanded(
                child: Text(
                  '${widget.program.toUpperCase()} referral settings updated successfully!',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          content: Text('Failed to update settings: $e',
              style: const TextStyle(fontSize: 13)),
        ),
      );
    }
  }

  /// Builds a responsive field container: stacked full-width on mobile/tablet, side-by-side on desktop
  Widget _buildResponsiveFieldRow(BuildContext context, List<Widget> fields) {
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);

    if (isMobileOrTablet) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: fields
            .map((field) => Padding(
                  padding: const EdgeInsets.only(bottom: AppDimens.md),
                  child: field,
                ))
            .toList(),
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: fields.asMap().entries.map((entry) {
        final idx = entry.key;
        final field = entry.value;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: idx < fields.length - 1 ? AppDimens.lg : 0,
            ),
            child: field,
          ),
        );
      }).toList(),
    );
  }

  bool get _isSeeker => widget.program == 'seeker';

  Color get _accentColor =>
      _isSeeker ? AppColors.primaryNew : const Color(0xFF6D28D9);
  Color get _accentSecondary =>
      _isSeeker ? const Color(0xFF3B82F6) : const Color(0xFF8B5CF6);
  Color get _bannerTint =>
      _isSeeker ? const Color(0xFFEFF6FF) : const Color(0xFFF5F3FF);
  Color get _borderTint =>
      _isSeeker ? const Color(0xFFBFDBFE) : const Color(0xFFDDD6FE);
  Color get _badgeBg =>
      _isSeeker ? const Color(0xFFDBEAFE) : const Color(0xFFEDE9FE);
  Color get _badgeText =>
      _isSeeker ? const Color(0xFF1D4ED8) : const Color(0xFF5B21B6);

  Widget _buildRoleBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _badgeBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: _borderTint),
      ),
      child: Text(
        _isSeeker ? 'SEEKER' : 'PROVIDER',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
          color: _badgeText,
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _enabled ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: _enabled ? const Color(0xFFA7F3D0) : const Color(0xFFFECACA),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color:
                  _enabled ? const Color(0xFF10B981) : const Color(0xFFEF4444),
            ),
          ),
          const SizedBox(width: 5),
          Text(
            _enabled ? 'Active' : 'Paused',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color:
                  _enabled ? const Color(0xFF065F46) : const Color(0xFF991B1B),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobile(context);
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    final isSeeker = _isSeeker;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Role-Themed Status Banner Card
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [_bannerTint, Colors.white, Colors.white],
              stops: const [0.0, 0.35, 1.0],
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderTint, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: _accentColor.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Role-specific left accent strip
                  Container(
                    width: 4.5,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [_accentColor, _accentSecondary],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.all(isMobile ? 16 : 20),
                      child: isMobileOrTablet
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            _accentColor,
                                            _accentSecondary,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _accentColor
                                                .withValues(alpha: 0.25),
                                            blurRadius: 8,
                                            offset: const Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: Icon(
                                        isSeeker
                                            ? Icons.person_search_rounded
                                            : Icons.handyman_rounded,
                                        color: Colors.white,
                                        size: 21,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${isSeeker ? "Seeker" : "Provider"} Referral Program',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w600,
                                              color: Color(0xFF111827),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 6,
                                            runSpacing: 4,
                                            children: [
                                              _buildRoleBadge(),
                                              _buildStatusBadge(),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  'Currency: ${widget.initialData.currency} • When disabled, referral links and reward distribution are paused.',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Divider(color: _borderTint.withValues(alpha: 0.6), height: 1),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      _enabled
                                          ? 'Program Enabled'
                                          : 'Program Paused',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _enabled
                                            ? const Color(0xFF111827)
                                            : const Color(0xFF6B7280),
                                      ),
                                    ),
                                    CupertinoSwitch(
                                      value: _enabled,
                                      activeTrackColor: _accentColor,
                                      onChanged: (val) {
                                        setState(() => _enabled = val);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            )
                          : Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        _accentColor,
                                        _accentSecondary,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(11),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            _accentColor.withValues(alpha: 0.28),
                                        blurRadius: 10,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    isSeeker
                                        ? Icons.person_search_rounded
                                        : Icons.handyman_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            '${isSeeker ? "Seeker" : "Provider"} Referral Program',
                                            style: const TextStyle(
                                              fontSize: 15.5,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF111827),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          _buildRoleBadge(),
                                          const SizedBox(width: 6),
                                          _buildStatusBadge(),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Operating in ${widget.initialData.currency} • When disabled, referral links and reward distribution are temporarily halted.',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _enabled
                                          ? 'Program Enabled'
                                          : 'Program Paused',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: _enabled
                                            ? const Color(0xFF111827)
                                            : const Color(0xFF6B7280),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    CupertinoSwitch(
                                      value: _enabled,
                                      activeTrackColor: _accentColor,
                                      onChanged: (val) {
                                        setState(() => _enabled = val);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppDimens.lg),

        // Section 1: Reward Amounts
        _buildSectionCard(
          context,
          title: 'Dual Reward Amounts & Milestone',
          subtitle:
              'Rewards granted when the referred user completes qualifying tasks',
          icon: Icons.card_giftcard_rounded,
          child: _buildResponsiveFieldRow(
            context,
            [
              _buildInputField(
                label: 'New User Welcome Bonus',
                controller: _regRewardCtrl,
                prefix: '\$',
                hint: isSeeker ? '15' : '25',
                helper:
                    'Awarded to the new ${widget.program} after completing milestone task',
              ),
              _buildInputField(
                label: 'Referrer Bonus',
                controller: _refRewardCtrl,
                prefix: '\$',
                hint: isSeeker ? '10' : '15',
                helper:
                    'Awarded to referrer when invited friend completes milestone task',
              ),
              _buildInputField(
                label: 'Minimum Qualifying Task Amount',
                controller: _minTaskCtrl,
                prefix: '\$',
                hint: '100',
                helper:
                    'Minimum total task value required to unlock bonuses',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.lg),

        // Section 2: Program Caps & Holding Period
        _buildSectionCard(
          context,
          title: 'Referral Limits & Holding Window',
          subtitle:
              'Fraud protection holding window and maximum successful referrals per user',
          icon: Icons.security_rounded,
          child: _buildResponsiveFieldRow(
            context,
            [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Unlimited Referrals',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF374151),
                        ),
                      ),
                      CupertinoSwitch(
                        value: _unlimitedReferrals,
                        activeTrackColor: _accentColor,
                        onChanged: (val) {
                          setState(() => _unlimitedReferrals = val);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimens.xs),
                  if (!_unlimitedReferrals)
                    _buildInputField(
                      label: 'Max Referrals Cap',
                      controller: _maxReferralsCtrl,
                      hint: '5',
                      helper:
                          'Max successful referrals a single user can earn rewards for',
                    )
                  else
                    const Padding(
                      padding: EdgeInsets.only(top: 4),
                      child: Text(
                        'Referrers can earn bonuses for an unlimited number of successful invites.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6B7280),
                        ),
                      ),
                    ),
                ],
              ),
              _buildInputField(
                label: 'Reward Holding Period',
                controller: _holdingPeriodCtrl,
                suffix: 'Days',
                hint: '7',
                helper:
                    'Days reward stays PENDING before moving to AVAILABLE',
              ),
              _buildInputField(
                label: '24-Hour Velocity Limit',
                controller: _velocityLimitCtrl,
                suffix: 'Invites',
                hint: '10',
                helper:
                    'Max referrals allowed per user in 24 hours',
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.lg),

        // Section 3: Role-Specific Wallet & Redemption Settings
        if (isSeeker)
          _buildSectionCard(
            context,
            title: 'Cashback Usage & Redemption',
            subtitle:
                'How seekers can redeem their promotional cashback credits on services',
            icon: Icons.account_balance_wallet_rounded,
            child: _buildResponsiveFieldRow(
              context,
              [
                _buildInputField(
                  label: 'Max Checkout Cashback Usage (%)',
                  controller: _cashbackUsageCtrl,
                  suffix: '%',
                  hint: '50',
                  helper:
                      'Max % of job price payable using wallet cashback balance',
                ),
                // _buildStaticField(
                //   label: 'Wallet Type',
                //   value: 'Cashback Credit (Non-Withdrawable)',
                //   helper:
                //       'Seeker rewards can only be applied towards booking services',
                // ),
                if (!isMobileOrTablet) const SizedBox.shrink(),
              ],
            ),
          )
        else
          _buildSectionCard(
            context,
            title: 'Provider Payout & Withdrawal Rules',
            subtitle: 'Withdrawable earnings thresholds and cashout rules',
            icon: Icons.payments_rounded,
            child: _buildResponsiveFieldRow(
              context,
              [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Withdrawal Enabled',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                        CupertinoSwitch(
                          value: _withdrawalEnabled,
                          activeTrackColor: _accentColor,
                          onChanged: (val) {
                            setState(() => _withdrawalEnabled = val);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Allow providers to transfer Available funds to connected Stripe account',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
                _buildInputField(
                  label: 'Minimum Withdrawal Amount',
                  controller: _minWithdrawalCtrl,
                  prefix: '\$',
                  hint: '10',
                  helper:
                      'Minimum available balance needed to submit a payout request',
                ),
              ],
            ),
          ),

        // Section 4: Task Eligibility & Verification (Commented out per user request)
        // const SizedBox(height: AppDimens.lg),
        // _buildSectionCard(
        //   context,
        //   title: 'Task Milestone Qualification & Review',
        //   subtitle:
        //       'Rules for which completed tasks trigger reward milestones',
        //   icon: Icons.verified_outlined,
        //   child: _buildResponsiveFieldRow(...),
        // ),
      ],
    );
  }

  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    final isMobile = LayoutUtils.isMobile(context);

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderTint.withValues(alpha: 0.75)),
        boxShadow: [
          BoxShadow(
            color: _accentColor.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _badgeBg.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: _borderTint.withValues(alpha: 0.6)),
                ),
                child: Icon(icon, color: _accentColor, size: 19),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: isMobile ? 14 : 15,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF111827),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(color: Color(0xFFF3F4F6), height: 1),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    String? prefix,
    String? suffix,
    required String hint,
    required String helper,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
            color: Color(0xFF111827),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: Color(0xFF9CA3AF),
              fontSize: 13.5,
            ),
            prefixText: prefix != null ? '$prefix ' : null,
            prefixStyle: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
            suffixText: suffix != null ? ' $suffix' : null,
            suffixStyle: const TextStyle(
              color: Color(0xFF6B7280),
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
            filled: true,
            fillColor: const Color(0xFFF9FAFB),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: _accentColor,
                width: 1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          helper,
          style: const TextStyle(
            fontSize: 11.5,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }
}
