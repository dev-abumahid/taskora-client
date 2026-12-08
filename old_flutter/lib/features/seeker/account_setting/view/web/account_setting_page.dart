import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/common/completeness/viewmodel/profile_provider_completeness_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/patch_set_card_default/patch_set_card_default_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/dialog/card_actions.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/delete_account_section.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/notification_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/password_tab_view.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/view/web/widget/profile_info_view.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/delete_card/delete_card_request.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/model/get_cards/get_cards_response_data.dart';
import 'package:service_marketplace_au_frontend/features/seeker/account_setting/viewmodel/account_settings_viewmodel.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/page_bar.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AccountSettingPage extends ConsumerWidget {
  final int gotoTabIndex;
  const AccountSettingPage({super.key, required this.gotoTabIndex});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.xl,
        children: [
          PageBar(title: "Account Settings"),
          _AccountSettingsTabs(gotoTabIndex: gotoTabIndex),
        ],
      ),
    );
  }
}

class _AccountSettingsTabs extends StatelessWidget {
  final int gotoTabIndex;
  const _AccountSettingsTabs({this.gotoTabIndex = 0});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      key: ValueKey(gotoTabIndex),
      length: 4,
      initialIndex: gotoTabIndex.clamp(0, 3),
      child: Expanded(
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: const Color.fromRGBO(235, 240, 250, 1),
                borderRadius: BorderRadius.circular(AppDimens.radiusMd),
              ),
              child: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: AppDimens.xs,
                ),
                indicatorColor: AppColors.primary,
                indicatorSize: TabBarIndicatorSize.tab,
                labelStyle: const TextStyle(
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0E0E0E),
                ),
                unselectedLabelStyle: const TextStyle(
                  color: Color(0xFF0E0E0E),
                  fontSize: AppDimens.fontLg,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  _Tab(title: 'Profile'),
                  _Tab(title: 'Password'),
                  _Tab(title: 'Cards'),
                  _Tab(title: 'Notifications'),
                ],
              ),
            ),
            const SizedBox(height: AppDimens.lg),
            Expanded(
              child: Align(
                alignment: Alignment.topLeft,
                child: KeyedSubtree(
                  key: ValueKey(
                    Supabase.instance.client.auth.currentUser?.id ?? 'guest',
                  ),
                  child: SizedBox(
                    width: 700,
                    child: const TabBarView(
                      children: [
                        _ProfileTabView(),
                        PasswordTabView(),
                        _CardsTabView(),
                        NotificationTabView(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardsTabView extends ConsumerStatefulWidget {
  const _CardsTabView();

  @override
  ConsumerState<_CardsTabView> createState() => _CardsTabViewState();
}

class _CardsTabViewState extends ConsumerState<_CardsTabView> {
  bool _isLoadingCards = false;
  bool _hasFetchedCards = false;
  bool _isAddingCard = false;
  String? _deletingCardId;

  List<GetCardsResponseData> _cards = [];
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadCards);
  }

  Future<void> _loadCards() async {
    setState(() => _isLoadingCards = true);
    try {
      final result = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .getCardsList();
      if (mounted && result != null) {
        setState(() {
          _cards = result;
          _errorMessage = null;
          _hasFetchedCards = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to load cards: $e";
          _hasFetchedCards = true;
        });
      }
    } finally {
      if (mounted) setState(() => _isLoadingCards = false);
    }
  }

  Future<void> _handleRemove(String? cardId) async {
    if (cardId == null || _deletingCardId != null) return;
    setState(() => _deletingCardId = cardId);
    try {
      await ref
          .read(accountSettingsViewModelProvider.notifier)
          .removeCard(request: DeleteCardRequest(cardID: cardId));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Card removed successfully')),
        );
      }
      await _loadCards();
    } on DioException catch (e) {
      _showSnackBar(
        e.response?.data?['message']?.toString() ?? 'Failed to remove card',
      );
    } catch (e) {
      _showSnackBar('Failed to remove card: $e');
    } finally {
      if (mounted) setState(() => _deletingCardId = null);
    }
  }

  Future<void> _handleSetDefault(String? cardId, String cardLastDigit) async {
    if (cardId == null) return;
    try {
      await ref
          .read(accountSettingsViewModelProvider.notifier)
          .changeDefaultCard(
            request: PatchSetCardDefaultRequest(
              cardID: cardId,
              isDefault: true,
            ),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Card $cardLastDigit is now set as default')),
        );
      }
      _loadCards();
    } on DioException catch (e) {
      _showSnackBar(
        e.response?.data?['message']?.toString() ??
            'Failed to set default card',
      );
    } catch (e) {
      _showSnackBar('Failed to set default card: $e');
    }
  }

  Future<void> _handleAddCard() async {
    if (_isAddingCard) return;
    setState(() => _isAddingCard = true);
    try {
      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .openStripeAddCard();
      final url = response?.data.checkoutUrl;
      if (url != null && url.isNotEmpty && mounted) {
        callAddCardGateway(
          context: context,
          addCardURL: url,
          returnToPath: RouteNames.cardsSettings,
        );
      }
    } on DioException catch (e) {
      _showSnackBar(
        e.response?.data?['message']?.toString() ?? 'Failed to add card',
      );
    } catch (e) {
      _showSnackBar('Stripe Error: $e');
    } finally {
      if (mounted) setState(() => _isAddingCard = false);
    }
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(providerCompletenessViewModelProvider, (previous, next) {
      final wasComplete = previous?.value?.profile == "completed";
      final isNowComplete = next.value?.profile == "completed";
      if (!wasComplete && isNowComplete) {
        _loadCards();
      }
    });

    final completenessAsync = ref.watch(providerCompletenessViewModelProvider);

    return completenessAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text("Error: $error")),
      data: (completenessData) {
        final isProfileComplete = completenessData?.profile == "completed";

        // Show blocked state when profile is NOT complete
        if (!isProfileComplete) {
          return const Center(
            child: Text(
              "Please complete your profile to manage cards.",
              style: TextStyle(fontSize: AppDimens.fontMd),
            ),
          );
        }

        if (!_hasFetchedCards && !_isLoadingCards) {
          Future.microtask(_loadCards);
        }

        // Show spinner while loading card list
        if (_isLoadingCards) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_errorMessage != null) {
          return Center(child: Text(_errorMessage!));
        }

        return _FormBox(
          title: "Saved Cards",
          trailing: IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            tooltip: "Refresh cards",
            onPressed: _loadCards,
          ),
          child: Column(
            children: [
              if (_cards.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppDimens.lg),
                  child: Text("No saved cards found."),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _cards.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimens.md),
                  itemBuilder: (context, index) {
                    final card = _cards[index];
                    return _buildCardItem(
                      isDefault: card.isDefaultCard ?? false,
                      lastFour: card.last4 ?? "****",
                      expiry: card.expires ?? "??/??",
                      brand: card.cardBrand ?? "Card",
                      isDeleting: _deletingCardId == card.cardId,
                      onDelete: () => _handleRemove(card.cardId),
                      setDefault: () =>
                          _handleSetDefault(card.cardId, card.last4 ?? "****"),
                    );
                  },
                ),
              const SizedBox(height: AppDimens.lg),
              Align(
                alignment: Alignment.centerLeft,
                child: PrimaryButton(
                  label: "Add New Card",
                  isLoading: _isAddingCard,
                  onPressed: _handleAddCard,
                  isOutlined: true,
                  prefixIcon: Icons.add,
                  width: LayoutUtils.isMobileOrTablet(context)
                      ? double.infinity
                      : 200,
                  height: 40,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCardItem({
    required bool isDefault,
    required String lastFour,
    required String expiry,
    required String brand,
    required bool isDeleting,
    required VoidCallback onDelete,
    required VoidCallback setDefault,
  }) {
    return InkWell(
      onTap: setDefault,
      child: Container(
        padding: const EdgeInsets.all(AppDimens.md),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.cardBorder),
          borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimens.sm),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppDimens.radiusSm),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Icon(Icons.credit_card, color: AppColors.primary),
            ),
            const SizedBox(width: AppDimens.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$brand •••• $lastFour",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: AppDimens.fontMd,
                    ),
                  ),
                  Text(
                    "Expires $expiry",
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: AppDimens.fontSm,
                    ),
                  ),
                ],
              ),
            ),
            if (isDefault)
              const Text("Default", style: TextStyle(color: AppColors.primary)),
            const SizedBox(width: AppDimens.sm),
            PrimaryButton(
              label: '',
              prefixIcon: Icons.delete_outline,
              isOutlined: true,
              isLoading: isDeleting,
              textColor: Colors.redAccent,
              borderSide: const BorderSide(color: Colors.redAccent),
              width: 38,
              height: 36,
              padding: EdgeInsets.zero,
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTabView extends StatelessWidget {
  const _ProfileTabView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppDimens.md,
        children: [ProfileInfoView(isProvider: false), DeleteAccountSection()],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final String title;

  const _Tab({required this.title});

  @override
  Widget build(BuildContext context) {
    return Tab(child: Text(title));
  }
}

class _FormBox extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const _FormBox({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimens.radiusMd),
        boxShadow: const [
          BoxShadow(
            color: Color(0x407E7E7E),
            offset: Offset(0, 0),
            blurRadius: 9.2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: AppDimens.fontXl2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: AppDimens.md),
          Divider(color: AppColors.cardBorder, thickness: 1),
          const SizedBox(height: AppDimens.md),
          SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: child,
          ),
          const SizedBox(height: AppDimens.md),
        ],
      ),
    );
  }
}

Widget buildInput(BuildContext context, {required Widget child}) {
  return LayoutUtils.isMobileOrTablet(context) ? child : Expanded(child: child);
}
