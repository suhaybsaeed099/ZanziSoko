import 'package:flutter_test/flutter_test.dart';
import 'package:zanzisoko/data/zanzibar_locations.dart';
import 'package:zanzisoko/models/listing.dart';

void main() {
  group('Listing model', () {
    test('formats TZS and USD prices with commas', () {
      final tzsListing = Listing(
        id: '1',
        title: 'Phone',
        description: 'Clean',
        price: 1450000,
        currency: Currency.tzs,
        category: ListingCategory.electronics,
        condition: ItemCondition.used,
        island: ZanzibarIsland.unguja,
        district: 'Mjini (Stone Town)',
        sellerId: 'u1',
        sellerName: 'Ali',
        sellerPhone: '+255777000111',
        imageUrls: const [],
        createdAt: DateTime(2026, 12, 30),
      );
      expect(tzsListing.formattedPrice, 'TZS 1,450,000');

      final usdListing = tzsListing.copyWith(price: 650, currency: Currency.usd);
      expect(usdListing.formattedPrice, r'USD $650');
    });
  });

  group('ZanzibarLocations', () {
    test('returns districts for Unguja and Pemba', () {
      expect(
        ZanzibarLocations.districtsFor(ZanzibarIsland.unguja),
        contains('Chukwani'),
      );
      expect(
        ZanzibarLocations.districtsFor(ZanzibarIsland.pemba),
        contains('Chake Chake'),
      );
    });
  });
}
