import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../data/seed_listings.dart';
import '../models/listing.dart';
import '../models/user_profile.dart';

final localeProvider = StateProvider<Locale>((ref) => const Locale('en'));
final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

class AuthNotifier extends StateNotifier<UserProfile?> {
  AuthNotifier() : super(null);

  void signInWithDetails({
    required String fullName,
    required String address,
    required String phoneNumber,
  }) {
    state = UserProfile(
      id: 'user-${phoneNumber.replaceAll(RegExp(r'\D'), '')}',
      name: fullName.trim(),
      address: address.trim(),
      phoneNumber: phoneNumber.trim(),
      isPhoneVerified: true,
    );
  }

  void signInWithGoogle() {
    state = const UserProfile(
      id: 'user-google',
      name: 'Google User',
      address: 'Mjini (Stone Town), Unguja',
      phoneNumber: '+255777000222',
      isPhoneVerified: false,
    );
  }

  void signOut() {
    state = null;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, UserProfile?>(
  (ref) => AuthNotifier(),
);

class ListingFilter {
  const ListingFilter({
    this.searchQuery = '',
    this.category,
    this.island,
    this.district,
  });

  final String searchQuery;
  final ListingCategory? category;
  final ZanzibarIsland? island;
  final String? district;

  ListingFilter copyWith({
    String? searchQuery,
    ListingCategory? category,
    bool clearCategory = false,
    ZanzibarIsland? island,
    bool clearIsland = false,
    String? district,
    bool clearDistrict = false,
  }) {
    return ListingFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      category: clearCategory ? null : (category ?? this.category),
      island: clearIsland ? null : (island ?? this.island),
      district: clearDistrict ? null : (district ?? this.district),
    );
  }
}

final filterProvider = StateProvider<ListingFilter>(
  (ref) => const ListingFilter(),
);

class ListingsNotifier extends StateNotifier<List<Listing>> {
  ListingsNotifier() : super(initialSeedListings);

  static const _uuid = Uuid();

  void addListing({
    required String title,
    required String description,
    required double price,
    required Currency currency,
    required ListingCategory category,
    required ItemCondition condition,
    required ZanzibarIsland island,
    required String district,
    required UserProfile seller,
    required String phone,
    List<String> imageUrls = const [],
    double? latitude,
    double? longitude,
  }) {
    final newListing = Listing(
      id: _uuid.v4(),
      title: title,
      description: description,
      price: price,
      currency: currency,
      category: category,
      condition: condition,
      island: island,
      district: district,
      sellerId: seller.id,
      sellerName: seller.name,
      sellerPhone: phone,
      imageUrls: imageUrls,
      createdAt: DateTime.now(),
      latitude: latitude,
      longitude: longitude,
    );
    state = [newListing, ...state];
  }

  void markAsSold(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isSold: true) else item,
    ];
  }

  void deleteListing(String id) {
    state = state.where((item) => item.id != id).toList();
  }
}

final listingsProvider = StateNotifierProvider<ListingsNotifier, List<Listing>>(
  (ref) => ListingsNotifier(),
);

final filteredListingsProvider = Provider<List<Listing>>((ref) {
  final listings = ref.watch(listingsProvider);
  final filter = ref.watch(filterProvider);
  final query = filter.searchQuery.trim().toLowerCase();

  return listings.where((item) {
    if (filter.category != null && item.category != filter.category) {
      return false;
    }
    if (filter.island != null && item.island != filter.island) {
      return false;
    }
    if (filter.district != null && item.district != filter.district) {
      return false;
    }
    if (query.isNotEmpty) {
      final matchesTitle = item.title.toLowerCase().contains(query);
      final matchesDesc = item.description.toLowerCase().contains(query);
      final matchesDistrict = item.district.toLowerCase().contains(query);
      if (!matchesTitle && !matchesDesc && !matchesDistrict) {
        return false;
      }
    }
    return true;
  }).toList();
});

final reportedListingsProvider = StateProvider<Set<String>>((ref) => {});
