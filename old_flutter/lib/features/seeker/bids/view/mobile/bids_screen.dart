import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../model/get_bids_list/get_bids_list_response_data.dart';
import '../../viewmodel/bids_list_viewmodel.dart';
import 'widgets/accept_offer.dart';
import 'widgets/accept_offer_form.dart';
import 'widgets/bid_card.dart';

class BidsScreen extends ConsumerWidget {
  const BidsScreen({super.key, required this.serviceId});

  final String serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watch = ref.watch(paginatedBidsProvider(serviceId));

    return Scaffold(
      appBar: AppBar(title: Text('Bids')),
      backgroundColor: AppColors.background,

      body: SafeArea(
        child: watch.when(
          data: (BidsPaginationState state) => _buildList(ref, state.items),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) =>
              Center(child: Text("Error loading bids: $err")),
        ),
      ),
    );
  }

  Widget _buildList(WidgetRef ref, List<BidsItem> items) {
    if (items.isEmpty) {
      return const Center(child: Text("No bids found for this job."));
    }

    return ListView.separated(
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        final item = items[index];

        return BidCard(
          item: item,
          onTap: () => _showOfferAction(context: context, ref: ref, item: item),
          onAccept: () {
            _showOfferAction(context: context, ref: ref, item: item);
          },
        );
      },
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    );
  }

  Future<void> _showOfferAction({
    required WidgetRef ref,
    required BuildContext context,
    required BidsItem item,
  }) async {
    if (item.job.isLongTerm) {
      showDialog<bool>(
        context: context,
        builder: (_) => AcceptOfferForm(bid: item),
      );
    } else {
      showAcceptOfferBottomSheet(context, bid: item);
    }
  }
}
