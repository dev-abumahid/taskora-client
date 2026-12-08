import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../app/theme/app_dimens.dart';
import '../../../../../../core/extensions/snack_bar.dart';
import '../../../../../../shared/widgets/primary_button.dart';
import '../../../viewmodel/account_settings_viewmodel.dart';
import '../../../viewmodel/add_card_state.dart';
import '../../../viewmodel/add_card_view_model.dart';
import '../widgets/add_card_web_view.dart';
import '../widgets/card_item.dart';

class CardSettingsScreen extends ConsumerStatefulWidget {
  const CardSettingsScreen({super.key});

  @override
  ConsumerState<CardSettingsScreen> createState() => _CardSettingsScreenState();
}

class _CardSettingsScreenState extends ConsumerState<CardSettingsScreen> {
  bool _isAddingCard = false;
  String? _deletingCardId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final notifier = ref.read(addCardProvider.notifier);

      await notifier.fetchProfileCompleteness();

      final watch = ref.watch(addCardProvider);
      if (watch.value?.isProfileComplete == true) {
        await notifier.createBillingCustomer();
        await notifier.fetchCards();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final watch = ref.watch(addCardProvider);

    return SafeArea(
      child: watch.when(
        data: (AddCardState state) {
          if (!state.isProfileComplete) {
            return Center(
              child: Text(
                'Profile is not complete. Please update your profile.',
              ),
            );
          }

          if (state.billingCustomerId.isNotEmpty) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (state.cards.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: AppDimens.lg),
                      child: Text("No saved cards found."),
                    ),

                  if (state.cards.isNotEmpty)
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.cards.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppDimens.md),
                      itemBuilder: (context, index) {
                        final card = state.cards[index];

                        return CardItem(
                          isDefault: card.isDefaultCard ?? false,
                          lastFour: card.last4 ?? "****",
                          expiry: card.expires ?? "??/??",
                          brand: card.cardBrand ?? "Card",
                          isDeleting: _deletingCardId == card.cardId,
                          onDelete: () => _onRemoveCard(card.cardId!),
                        );
                      },
                    ),

                  const SizedBox(height: AppDimens.lg),

                  PrimaryButton(
                    label: "Add New Card",
                    isLoading: _isAddingCard,
                    onPressed: _onAddCard,
                    isOutlined: true,
                    prefixIcon: Icons.add,
                  ),
                ],
              ),
            );
          }

          return Text('');
        },
        error: (Object error, StackTrace stackTrace) {
          return Center(child: Text('Something went wrong. Please try again.'));
        },
        loading: () => Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Future<void> _onRemoveCard(String id) async {
    if (_deletingCardId != null) return;
    setState(() => _deletingCardId = id);
    try {
      final notifier = ref.read(addCardProvider.notifier);
      await notifier.deleteCard(id);

      final err = ref.watch(addCardProvider).value?.errorMessage;

      if (err != null && err.isNotEmpty && context.mounted) {
        if (mounted) context.showError(err);
      } else {
        if (mounted) context.showSuccess('Card deleted successfully.');
      }
    } finally {
      if (mounted) setState(() => _deletingCardId = null);
    }
  }

  Future<void> _onAddCard() async {
    if (_isAddingCard) return;
    setState(() => _isAddingCard = true);
    try {
      final response = await ref
          .read(accountSettingsViewModelProvider.notifier)
          .openStripeAddCard();

      final url = response?.data.checkoutUrl;

      if (url != null && url.isNotEmpty) {
        if (mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (context) => AddCardWebView(url: url),
            ),
          );

          final notifier = ref.read(addCardProvider.notifier);
          await notifier.fetchProfileCompleteness();
        }
      }
    } on DioException catch (e) {
      if (mounted) {
        String message = e.response?.data['message'] ?? "Something went wrong";
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isAddingCard = false);
    }
  }
}
