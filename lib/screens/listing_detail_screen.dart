import 'package:flutter/material.dart';
import 'package:zanzisoko/l10n/app_localizations.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../models/listing.dart';
import '../providers/app_providers.dart';
import '../services/contact_service.dart';

class ListingDetailScreen extends ConsumerWidget {
  const ListingDetailScreen({super.key, required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final isReported = ref.watch(reportedListingsProvider).contains(listing.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(listing.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: l10n.reportListing,
            icon: Icon(
              isReported ? Icons.flag : Icons.outlined_flag,
              color: isReported ? Colors.red : null,
            ),
            onPressed: isReported
                ? null
                : () {
                    ref.read(reportedListingsProvider.notifier).update(
                          (state) => {...state, listing.id},
                        );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.reportSubmitted)),
                    );
                  },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF00A3DD),
                  Color(0xFF111827),
                  Color(0xFF1EB53A),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(
              child: Icon(
                Icons.photo_library_outlined,
                size: 56,
                color: Color(0xFFFCD116),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  listing.formattedPrice,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              Chip(
                label: Text(
                  listing.condition == ItemCondition.brandNew
                      ? l10n.conditionNew
                      : l10n.conditionUsed,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            listing.title,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 18),
              const SizedBox(width: 4),
              Text(
                '${listing.district}, ${listing.island == ZanzibarIsland.unguja ? l10n.unguja : l10n.pemba}',
              ),
            ],
          ),
          const Divider(height: 24),
          Text(
            listing.description,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (listing.latitude != null && listing.longitude != null) ...[
            const SizedBox(height: 20),
            Text(
              l10n.locationPin,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(listing.latitude!, listing.longitude!),
                    initialZoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.zanzisoko.app',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(listing.latitude!, listing.longitude!),
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(listing.sellerName),
            subtitle: Text(listing.sellerPhone),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  icon: const Icon(Icons.chat),
                  label: Text(l10n.whatsappSeller),
                  onPressed: () {
                    ContactService.openWhatsApp(
                      phoneNumber: listing.sellerPhone,
                      itemTitle: listing.title,
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.call),
                  label: Text(l10n.callSeller),
                  onPressed: () {
                    ContactService.callSeller(listing.sellerPhone);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
