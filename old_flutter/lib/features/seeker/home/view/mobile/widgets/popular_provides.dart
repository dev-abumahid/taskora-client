import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../routing/route_names.dart';
import '../../../model/provider_model.dart';
import '../../../viewmodel/popular_providers_provider.dart';
import 'provider_profile_card.dart';
import 'section_headline.dart';

/*
/// Dummy providers used while the /providers API section is paused.
final _dummyProviders = [
  ProviderModel(
    id: '1',
    name: 'Ahmed Hassan',
    avatarUrl:
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&h=400',
    categories: ['Handyman'],
    skills: ['Plumbing', 'Electrical'],
    avgRating: 4.9,
    state: 'Sydney, NSW',
    ratePerHourWeekday: 85,
    jobSuccessRate: 98,
    isFavourite: false,
  ),
  ProviderModel(
    id: '2',
    name: 'Fatema Begum',
    avatarUrl:
        'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400&h=400',
    categories: ['Cleaner'],
    skills: ['Deep Cleaning'],
    avgRating: 4.8,
    state: 'Melbourne, VIC',
    ratePerHourWeekday: 70,
    jobSuccessRate: 95,
    isFavourite: true,
  ),
  ProviderModel(
    id: '3',
    name: 'Rahim Khan',
    avatarUrl:
        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=400&h=400',
    categories: ['Mover'],
    skills: ['Furniture Moving'],
    avgRating: 4.7,
    state: 'Brisbane, QLD',
    ratePerHourWeekday: 90,
    jobSuccessRate: 92,
    isFavourite: false,
  ),
  ProviderModel(
    id: '4',
    name: 'Karim Mia',
    avatarUrl:
        'https://images.unsplash.com/photo-1472099645785-5658bdf52673?w=400&h=400',
    categories: ['Electrician'],
    skills: ['Home Wiring'],
    avgRating: 4.9,
    state: 'Perth, WA',
    ratePerHourWeekday: 110,
    jobSuccessRate: 97,
    isFavourite: true,
  ),
];
*/

class PopularProvides extends ConsumerWidget {
  const PopularProvides({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(popularProvidersProvider);

    return provider.when(
      loading: () => const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
      data: (List<ProviderModel> providers) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headline is always visible, even when there are no providers,
            // so navigation to "See all" never disappears with the data.
            SectionHeadline(
              title: 'Popular providers',
              onTap: () =>
                  context.push('${RouteNames.seekerHome}/browse-providers'),
            ),
            const SizedBox(height: 16),
            if (providers.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'No providers available right now.',
                  style: TextStyle(color: Colors.grey),
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: List.generate(
                    providers.length,
                    (index) => ProviderProfileCard(
                      profile: providers[index],
                      onTap: () => context.push(
                        '${RouteNames.seekerHome}/provider/${providers[index].id}',
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      error: (error, stackTrace) => const SizedBox.shrink(),
    );
  }
}
