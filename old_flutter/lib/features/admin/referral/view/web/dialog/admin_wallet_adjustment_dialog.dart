import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/data/admin_referral_api_service.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/model/wallet_adjustment_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/referral/viewmodel/admin_referral_rewards_viewmodel.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showAdminWalletAdjustmentDialog({
  required BuildContext context,
  WalletAdjustableUser? preselectedUser,
  String? initialRole,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => AdminWalletAdjustmentDialog(
      preselectedUser: preselectedUser,
      initialRole: initialRole,
    ),
  );
}

class AdminWalletAdjustmentDialog extends ConsumerStatefulWidget {
  final WalletAdjustableUser? preselectedUser;
  final String? initialRole;

  const AdminWalletAdjustmentDialog({
    super.key,
    this.preselectedUser,
    this.initialRole,
  });

  @override
  ConsumerState<AdminWalletAdjustmentDialog> createState() =>
      _AdminWalletAdjustmentDialogState();
}

class _AdminWalletAdjustmentDialogState
    extends ConsumerState<AdminWalletAdjustmentDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountCtrl = TextEditingController();
  final TextEditingController _reasonCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();

  late String _selectedRole; // 'provider' or 'seeker'
  WalletAdjustableUser? _selectedUser;

  String _direction = 'credit'; // 'credit' or 'debit'
  String _balanceBucket = 'available'; // 'available', 'pending', 'reserved'

  Timer? _debounceTimer;
  bool _isSearching = false;
  List<WalletAdjustableUser> _searchResults = [];
  String? _searchError;

  bool _isSubmitting = false;
  String? _submitError;

  final NumberFormat _currencyFmt =
      NumberFormat.currency(symbol: '\$', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _selectedUser = widget.preselectedUser;
    _selectedRole = widget.preselectedUser?.role ??
        widget.initialRole?.toLowerCase() ??
        'provider';

    if (_selectedUser == null) {
      _fetchInitialUsers();
    }
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _amountCtrl.dispose();
    _reasonCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _fetchInitialUsers() {
    _searchUsers('');
  }

  void _onRoleChanged(String role) {
    if (_selectedRole == role && _selectedUser == null) return;
    setState(() {
      _selectedRole = role;
      _selectedUser = null;
      _searchCtrl.clear();
      _searchResults = [];
      _searchError = null;
      _submitError = null;
    });
    _searchUsers('');
  }

  void _onSearchChanged(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _searchUsers(query);
    });
  }

  Future<void> _searchUsers(String query) async {
    setState(() {
      _isSearching = true;
      _searchError = null;
    });

    try {
      final api = ref.read(adminReferralApiServiceProvider);
      final results = await api.searchAdjustableUsers(
        role: _selectedRole,
        search: query.trim().isEmpty ? null : query.trim(),
        limit: 12,
      );

      if (mounted) {
        setState(() {
          _searchResults = results;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _searchError = 'Could not load ${_selectedRole}s. Please try again.';
        });
      }
    }
  }

  void _applyQuickAmount(double amount) {
    setState(() {
      _amountCtrl.text = amount.toStringAsFixed(2);
    });
  }

  String get _walletType {
    return _selectedRole == 'provider' ? 'provider_rewards' : 'seeker_cashback';
  }

  String _extractErrorMessage(dynamic error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        if (responseData['errors'] is List &&
            (responseData['errors'] as List).isNotEmpty) {
          return (responseData['errors'] as List).join('\n');
        }
        if (responseData['message'] != null) {
          if (responseData['message'] is List) {
            return (responseData['message'] as List).join('\n');
          }
          return responseData['message'].toString();
        }
        if (responseData['error'] != null) {
          return responseData['error'].toString();
        }
      } else if (responseData is String && responseData.isNotEmpty) {
        return responseData;
      }
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
    }
    return error.toString().replaceAll('Exception: ', '');
  }

  Future<void> _submitAdjustment() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedUser == null) {
      setState(() {
        _submitError = 'Please select a recipient user before submitting.';
      });
      return;
    }

    final amount = double.tryParse(_amountCtrl.text.trim());
    if (amount == null || amount <= 0) {
      setState(() {
        _submitError = 'Please enter a valid positive adjustment amount.';
      });
      return;
    }

    final reason = _reasonCtrl.text.trim();
    if (reason.isEmpty) {
      setState(() {
        _submitError = 'Please provide an administrative reason for the audit trail.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    try {
      final rewardsVm =
          ref.read(adminReferralRewardsViewModelProvider.notifier);

      await rewardsVm.adjustUserWallet(
        userId: _selectedUser!.id,
        walletType: _walletType,
        direction: _direction,
        balanceBucket: _balanceBucket,
        amount: amount,
        reason: reason,
      );

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Wallet Adjustment Succeeded',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Successfully ${_direction == 'credit' ? 'credited (+)' : 'debited (-)'} ${_currencyFmt.format(amount)} to ${_selectedUser!.name}\'s $_balanceBucket bucket ($_walletType).',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFECFDF5),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      final errorMsg = _extractErrorMessage(e);
      setState(() {
        _isSubmitting = false;
        _submitError = errorMsg;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline_rounded,
                    color: Colors.white, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Wallet Adjustment Failed',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        errorMsg,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFFFEF2F2),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 580, maxHeight: 860),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Header
              _buildHeader(),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // 2. Scrollable Body
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Error Alert Banner
                        if (_submitError != null) ...[
                          _buildErrorBanner(_submitError!),
                          const SizedBox(height: 16),
                        ],

                        // Step 1: User & Role Selector
                        _buildSectionLabel('1. RECIPIENT SELECTION',
                            subtitle:
                                'Select whether you are adjusting a Service Provider or Seeker wallet.'),
                        const SizedBox(height: 10),
                        _buildRoleSelector(),
                        const SizedBox(height: 12),
                        _selectedUser == null
                            ? _buildUserSearchBox()
                            : _buildSelectedUserCard(),

                        const SizedBox(height: 24),

                        // Step 2: Direction & Bucket
                        _buildSectionLabel('2. ADJUSTMENT DETAILS',
                            subtitle:
                                'Select transaction direction and target ledger balance bucket.'),
                        const SizedBox(height: 10),
                        _buildDirectionSelector(),
                        const SizedBox(height: 14),
                        _buildBucketSelector(),

                        const SizedBox(height: 24),

                        // Step 3: Amount
                        _buildSectionLabel('3. ADJUSTMENT AMOUNT',
                            subtitle:
                                'Specify amount in AUD and use quick chips if needed.'),
                        const SizedBox(height: 10),
                        _buildAmountField(),
                        const SizedBox(height: 10),
                        _buildQuickAmountChips(),

                        const SizedBox(height: 24),

                        // Step 4: Reason Note
                        _buildSectionLabel('4. ADMINISTRATIVE AUDIT NOTE *',
                            subtitle:
                                'Provide a mandatory justification note logged into the audit ledger.'),
                        const SizedBox(height: 10),
                        _buildReasonField(),

                        const SizedBox(height: 20),

                        // Step 5: Summary Preview Strip
                        _buildLiveSummaryStrip(),
                      ],
                    ),
                  ),
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // 3. Footer Actions
              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // --- Sub-widgets ---

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 16, 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.primaryNew.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryNew.withValues(alpha: 0.25),
              ),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: AppColors.primaryNew,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manual Wallet Adjustment',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Credit or debit user reward balance buckets with an audit trail.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20, color: Color(0xFF6B7280)),
            onPressed: () => Navigator.of(context).pop(false),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String title, {String? subtitle}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF4B5563),
            letterSpacing: 0.6,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF9CA3AF),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded,
              size: 18, color: Color(0xFFDC2626)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF991B1B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildRoleTab(
              label: 'Provider Wallet',
              sublabel: 'provider_rewards',
              role: 'provider',
              icon: Icons.business_center_outlined,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _buildRoleTab(
              label: 'Seeker Wallet',
              sublabel: 'seeker_cashback',
              role: 'seeker',
              icon: Icons.person_outline_rounded,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleTab({
    required String label,
    required String sublabel,
    required String role,
    required IconData icon,
  }) {
    final isSelected = _selectedRole == role;
    return InkWell(
      onTap: () => _onRoleChanged(role),
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? AppColors.primaryNew
                  : const Color(0xFF6B7280),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? const Color(0xFF111827)
                        : const Color(0xFF4B5563),
                  ),
                ),
                Text(
                  sublabel,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                    color: isSelected
                        ? AppColors.primaryNew
                        : const Color(0xFF9CA3AF),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserSearchBox() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search Input Field
        SizedBox(
          height: 40,
          child: TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: _selectedRole == 'provider'
                  ? 'Search provider by name, category, email...'
                  : 'Search seeker by name, email...',
              hintStyle: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF9CA3AF),
              ),
              prefixIcon: const Icon(Icons.search,
                  size: 18, color: Color(0xFF9CA3AF)),
              suffixIcon: _isSearching
                  ? const Padding(
                      padding: EdgeInsets.all(11),
                      child: SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primaryNew,
                        ),
                      ),
                    )
                  : _searchCtrl.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 16),
                          onPressed: () {
                            _searchCtrl.clear();
                            _searchUsers('');
                          },
                        )
                      : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              filled: true,
              fillColor: const Color(0xFFF9FAFB),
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
                borderSide: const BorderSide(color: AppColors.primaryNew),
              ),
            ),
            style: const TextStyle(fontSize: 13),
          ),
        ),

        const SizedBox(height: 8),

        // Results Container
        Container(
          constraints: const BoxConstraints(maxHeight: 180),
          decoration: BoxDecoration(
            color: const Color(0xFFFDFDFD),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: _searchError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      _searchError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                  ),
                )
              : _searchResults.isEmpty && !_isSearching
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.person_search_rounded,
                                size: 28, color: Color(0xFF9CA3AF)),
                            const SizedBox(height: 6),
                            Text(
                              _searchCtrl.text.isEmpty
                                  ? 'No ${_selectedRole}s found.'
                                  : 'No ${_selectedRole}s matching "${_searchCtrl.text}"',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      itemCount: _searchResults.length,
                      separatorBuilder: (_, _) => const Divider(
                        height: 1,
                        color: Color(0xFFF3F4F6),
                      ),
                      itemBuilder: (context, index) {
                        final user = _searchResults[index];
                        final initials = user.name.isNotEmpty
                            ? user.name.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase()
                            : 'U';
                        final isProvider = user.role == 'provider';

                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedUser = user;
                              _submitError = null;
                            });
                          },
                          hoverColor: const Color(0xFFF0FDF4),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: isProvider
                                      ? const Color(0xFFEFF6FF)
                                      : const Color(0xFFFAF5FF),
                                  child: Text(
                                    initials,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isProvider
                                          ? const Color(0xFF1D4ED8)
                                          : const Color(0xFF7E22CE),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        user.name,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF111827),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        user.displaySubtitle,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6B7280),
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFECFDF5),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    user.status.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF047857),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.chevron_right,
                                    size: 16, color: Color(0xFF9CA3AF)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }

  Widget _buildSelectedUserCard() {
    final user = _selectedUser!;
    final isProvider = user.role == 'provider';
    final initials = user.name.isNotEmpty
        ? user.name.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase()
        : 'U';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFD1D5DB)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: isProvider
                ? const Color(0xFFDBEAFE)
                : const Color(0xFFF3E8FF),
            child: Text(
              initials,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isProvider
                    ? const Color(0xFF1E40AF)
                    : const Color(0xFF6B21A8),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.name,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isProvider
                            ? const Color(0xFFEFF6FF)
                            : const Color(0xFFFAF5FF),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        user.role.toUpperCase(),
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: isProvider
                              ? const Color(0xFF1D4ED8)
                              : const Color(0xFF7E22CE),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  user.displaySubtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF4B5563),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Text(
                      'ID: ${user.id.length > 18 ? '${user.id.substring(0, 16)}...' : user.id}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontFamily: 'monospace',
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: user.id));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('User ID copied to clipboard'),
                            duration: Duration(seconds: 1),
                          ),
                        );
                      },
                      child: const Icon(
                        Icons.copy_rounded,
                        size: 13,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _selectedUser = null;
                _fetchInitialUsers();
              });
            },
            icon: const Icon(Icons.swap_horiz, size: 14),
            label: const Text('Change', style: TextStyle(fontSize: 11.5)),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              foregroundColor: const Color(0xFF4B5563),
              side: const BorderSide(color: Color(0xFFD1D5DB)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDirectionSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildDirectionCard(
            direction: 'credit',
            title: 'Credit (+)',
            subtitle: 'Add funds to wallet',
            icon: Icons.add_circle_outline_rounded,
            activeColor: const Color(0xFF059669),
            activeBg: const Color(0xFFECFDF5),
            activeBorder: const Color(0xFFA7F3D0),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDirectionCard(
            direction: 'debit',
            title: 'Debit (-)',
            subtitle: 'Deduct funds from wallet',
            icon: Icons.remove_circle_outline_rounded,
            activeColor: const Color(0xFFDC2626),
            activeBg: const Color(0xFFFEF2F2),
            activeBorder: const Color(0xFFFECACA),
          ),
        ),
      ],
    );
  }

  Widget _buildDirectionCard({
    required String direction,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color activeColor,
    required Color activeBg,
    required Color activeBorder,
  }) {
    final isSelected = _direction == direction;

    return InkWell(
      onTap: () {
        setState(() {
          _direction = direction;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? activeBg : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? activeBorder : const Color(0xFFE5E7EB),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected ? activeColor.withValues(alpha: 0.12) : const Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 18,
                color: isSelected ? activeColor : const Color(0xFF6B7280),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? activeColor : const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isSelected ? activeColor.withValues(alpha: 0.8) : const Color(0xFF6B7280),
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

  Widget _buildBucketSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Target Balance Bucket',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildBucketOption(
                bucket: 'available',
                label: 'Available',
                caption: 'Ready for payout',
                color: const Color(0xFF10B981),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildBucketOption(
                bucket: 'pending',
                label: 'Pending',
                caption: 'Vesting hold',
                color: const Color(0xFF3B82F6),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildBucketOption(
                bucket: 'reserved',
                label: 'Reserved',
                caption: 'Locked / escrow',
                color: const Color(0xFF8B5CF6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBucketOption({
    required String bucket,
    required String label,
    required String caption,
    required Color color,
  }) {
    final isSelected = _balanceBucket == bucket;

    return InkWell(
      onTap: () {
        setState(() {
          _balanceBucket = bucket;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.08) : const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : const Color(0xFFE5E7EB),
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected ? color : const Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              caption,
              style: TextStyle(
                fontSize: 9.5,
                color: isSelected ? color.withValues(alpha: 0.8) : const Color(0xFF9CA3AF),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      controller: _amountCtrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: InputDecoration(
        hintText: '0.00',
        prefixIcon: const Padding(
          padding: EdgeInsets.only(left: 14, right: 8),
          child: Text(
            '\$',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827),
            ),
          ),
        ),
        prefixIconConstraints:
            const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixText: 'AUD',
        suffixStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF6B7280),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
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
          borderSide: const BorderSide(color: AppColors.primaryNew),
        ),
      ),
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return 'Adjustment amount is required';
        }
        final parsed = double.tryParse(val.trim());
        if (parsed == null || parsed <= 0) {
          return 'Enter a valid amount greater than 0';
        }
        return null;
      },
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildQuickAmountChips() {
    final chips = [10.0, 25.0, 50.0, 100.0, 250.0];

    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: chips.map((amt) {
        final isMatch = _amountCtrl.text == amt.toStringAsFixed(2);
        return InkWell(
          onTap: () => _applyQuickAmount(amt),
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: isMatch
                  ? AppColors.primaryNew.withValues(alpha: 0.1)
                  : const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isMatch
                    ? AppColors.primaryNew
                    : const Color(0xFFE5E7EB),
              ),
            ),
            child: Text(
              '+${_currencyFmt.format(amt)}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: isMatch ? FontWeight.bold : FontWeight.w500,
                color: isMatch
                    ? AppColors.primaryNew
                    : const Color(0xFF4B5563),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReasonField() {
    return TextFormField(
      controller: _reasonCtrl,
      maxLines: 3,
      decoration: InputDecoration(
        hintText:
            'e.g. Promotional loyalty bonus credit, dispute resolution compensation, manual correction...',
        hintStyle: const TextStyle(
          fontSize: 12,
          color: Color(0xFF9CA3AF),
        ),
        contentPadding: const EdgeInsets.all(12),
        filled: true,
        fillColor: const Color(0xFFF9FAFB),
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
          borderSide: const BorderSide(color: AppColors.primaryNew),
        ),
      ),
      style: const TextStyle(fontSize: 12.5),
      validator: (val) {
        if (val == null || val.trim().isEmpty) {
          return 'Reason is required for administrative audit records';
        }
        if (val.trim().length < 5) {
          return 'Please provide a more descriptive reason (min 5 characters)';
        }
        return null;
      },
      onChanged: (_) => setState(() {}),
    );
  }

  Widget _buildLiveSummaryStrip() {
    final isCredit = _direction == 'credit';
    final amountParsed = double.tryParse(_amountCtrl.text.trim()) ?? 0.0;
    final amountStr = _currencyFmt.format(amountParsed);
    final recipientName = _selectedUser?.name ?? 'Selected User';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(
            isCredit ? Icons.info_outline : Icons.warning_amber_rounded,
            size: 18,
            color: isCredit ? const Color(0xFF0284C7) : const Color(0xFFD97706),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF334155),
                  height: 1.4,
                ),
                children: [
                  const TextSpan(text: 'Will '),
                  TextSpan(
                    text: isCredit ? 'CREDIT (+) ' : 'DEBIT (-) ',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isCredit
                          ? const Color(0xFF059669)
                          : const Color(0xFFDC2626),
                    ),
                  ),
                  TextSpan(
                    text: amountStr,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const TextSpan(text: ' to '),
                  TextSpan(
                    text: '$recipientName\'s ',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: '$_balanceBucket bucket ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                  TextSpan(
                    text: '($_walletType)',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              side: const BorderSide(color: Color(0xFFD1D5DB)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 13, color: Color(0xFF374151)),
            ),
          ),
          const SizedBox(width: 12),
          PrimaryButton(
            label: _direction == 'credit' ? 'Credit Wallet' : 'Debit Wallet',
            isLoading: _isSubmitting,
            prefixIcon: _direction == 'credit'
                ? Icons.arrow_downward_rounded
                : Icons.arrow_upward_rounded,
            color: _direction == 'credit'
                ? const Color(0xFF059669)
                : const Color(0xFFDC2626),
            height: 40,
            width: 160,
            fontSize: 13,
            onPressed: _isSubmitting ? null : _submitAdjustment,
          ),
        ],
      ),
    );
  }
}
