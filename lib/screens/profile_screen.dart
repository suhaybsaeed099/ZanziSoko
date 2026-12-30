import 'package:flutter/material.dart';
import 'package:zanzisoko/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final user = ref.watch(authProvider);
    final locale = ref.watch(localeProvider);
    final allListings = ref.watch(listingsProvider);
    final myListings = user == null
        ? const []
        : allListings.where((item) => item.sellerId == user.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTab),
        actions: [
          if (user != null)
            TextButton(
              onPressed: () => ref.read(authProvider.notifier).signOut(),
              child: Text(l10n.signOut),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Language switcher
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.language),
            title: Text(l10n.languageLabel),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('EN')),
                ButtonSegment(value: 'sw', label: Text('SW')),
              ],
              selected: {locale.languageCode},
              onSelectionChanged: (s) {
                ref.read(localeProvider.notifier).state = Locale(s.first);
              },
            ),
          ),
          const Divider(height: 24),
          if (user == null) ...[
            Text(l10n.signInTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(l10n.signInSubtitle),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                hintText: l10n.phoneInputHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                final phone = _phoneController.text.trim();
                if (phone.isNotEmpty) {
                  ref.read(authProvider.notifier).signInWithDetails(
                        fullName: 'Zanzibar Seller',
                        address: 'Mjini (Stone Town), Unguja',
                        phoneNumber: phone,
                      );
                }
              },
              child: Text(l10n.verifyOtp),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => ref.read(authProvider.notifier).signInWithGoogle(),
              child: Text(l10n.signInWithGoogle),
            ),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(16),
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
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Color(0xFFFCD116),
                    child: Icon(Icons.person, color: Color(0xFF111827), size: 30),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.phoneNumber,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.myAds, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (myListings.isEmpty)
              Text(l10n.noListingsFound)
            else
              ...myListings.map(
                (item) => Card(
                  child: ListTile(
                    title: Text(item.title),
                    subtitle: Text(item.formattedPrice),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!item.isSold)
                          TextButton(
                            onPressed: () {
                              ref
                                  .read(listingsProvider.notifier)
                                  .markAsSold(item.id);
                            },
                            child: Text(l10n.markAsSold),
                          ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: l10n.deleteAd,
                          onPressed: () {
                            ref
                                .read(listingsProvider.notifier)
                                .deleteListing(item.id);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
