import 'package:flutter/material.dart';
import 'package:zanzisoko/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/zanzibar_locations.dart';
import '../models/listing.dart';
import '../providers/app_providers.dart';
import 'listing_detail_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final filter = ref.watch(filterProvider);
    final listings = ref.watch(filteredListingsProvider);
    final districts = ZanzibarLocations.districtsFor(filter.island);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.appTitle, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(
              l10n.tagline,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Theme',
            icon: Icon(
              ref.watch(themeModeProvider) == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () {
              final current = ref.read(themeModeProvider);
              ref.read(themeModeProvider.notifier).state =
                  current == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
            },
          ),
          IconButton(
            tooltip: l10n.languageLabel,
            icon: const Icon(Icons.translate),
            onPressed: () {
              final current = ref.read(localeProvider);
              ref.read(localeProvider.notifier).state =
                  current.languageCode == 'en' ? const Locale('sw') : const Locale('en');
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n.searchHint,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
              onChanged: (value) {
                ref.read(filterProvider.notifier).state =
                    filter.copyWith(searchQuery: value);
              },
            ),
          ),
          // Island & District filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<ZanzibarIsland?>(
                    value: filter.island,
                    isDense: true,
                    decoration: InputDecoration(
                      labelText: l10n.islandLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.allIslands)),
                      DropdownMenuItem(
                        value: ZanzibarIsland.unguja,
                        child: Text(l10n.unguja),
                      ),
                      DropdownMenuItem(
                        value: ZanzibarIsland.pemba,
                        child: Text(l10n.pemba),
                      ),
                    ],
                    onChanged: (island) {
                      ref.read(filterProvider.notifier).state = filter.copyWith(
                        island: island,
                        clearIsland: island == null,
                        clearDistrict: true,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String?>(
                    value: filter.district,
                    isDense: true,
                    decoration: InputDecoration(
                      labelText: l10n.districtLabel,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l10n.allDistricts)),
                      ...districts.map(
                        (d) => DropdownMenuItem(value: d, child: Text(d)),
                      ),
                    ],
                    onChanged: (district) {
                      ref.read(filterProvider.notifier).state = filter.copyWith(
                        district: district,
                        clearDistrict: district == null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Category chips
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                ChoiceChip(
                  label: Text(l10n.allCategories),
                  selected: filter.category == null,
                  onSelected: (_) {
                    ref.read(filterProvider.notifier).state =
                        filter.copyWith(clearCategory: true);
                  },
                ),
                const SizedBox(width: 8),
                ...ListingCategory.values.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_categoryLabel(l10n, cat)),
                      selected: filter.category == cat,
                      onSelected: (_) {
                        ref.read(filterProvider.notifier).state =
                            filter.copyWith(category: cat);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: listings.isEmpty
                ? Center(child: Text(l10n.noListingsFound))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: listings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = listings[index];
                      return _ListingCard(listing: item);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(AppLocalizations l10n, ListingCategory category) {
    switch (category) {
      case ListingCategory.properties:
        return l10n.categoryProperties;
      case ListingCategory.electronics:
        return l10n.categoryElectronics;
      case ListingCategory.vehicles:
        return l10n.categoryVehicles;
      case ListingCategory.furniture:
        return l10n.categoryFurniture;
      case ListingCategory.fashion:
        return l10n.categoryFashion;
      case ListingCategory.other:
        return l10n.categoryOther;
    }
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ListingDetailScreen(listing: listing),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 84,
                height: 84,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _categoryColor(listing.category).withValues(alpha: 0.18),
                      _categoryColor(listing.category).withValues(alpha: 0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _categoryColor(listing.category).withValues(alpha: 0.25),
                  ),
                ),
                child: Icon(
                  _categoryIcon(listing.category),
                  size: 36,
                  color: _categoryColor(listing.category),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            listing.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        if (listing.isSold)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              l10n.soldBadge,
                              style: TextStyle(
                                color: Colors.red.shade900,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      listing.formattedPrice,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 14),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${listing.district}, ${listing.island == ZanzibarIsland.unguja ? l10n.unguja : l10n.pemba}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(ListingCategory category) {
    switch (category) {
      case ListingCategory.properties:
        return Icons.home_work_rounded;
      case ListingCategory.electronics:
        return Icons.devices_rounded;
      case ListingCategory.vehicles:
        return Icons.directions_car_rounded;
      case ListingCategory.furniture:
        return Icons.chair_rounded;
      case ListingCategory.fashion:
        return Icons.checkroom_rounded;
      case ListingCategory.other:
        return Icons.storefront_rounded;
    }
  }

  Color _categoryColor(ListingCategory category) {
    switch (category) {
      case ListingCategory.properties:
        return const Color(0xFF006D77);
      case ListingCategory.electronics:
        return const Color(0xFF3A86FF);
      case ListingCategory.vehicles:
        return const Color(0xFFE07A5F);
      case ListingCategory.furniture:
        return const Color(0xFF8D5B4C);
      case ListingCategory.fashion:
        return const Color(0xFF9B5DE5);
      case ListingCategory.other:
        return const Color(0xFF2A9D8F);
    }
  }
}
