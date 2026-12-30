import '../models/listing.dart';

class ZanzibarLocations {
  ZanzibarLocations._();

  static const Map<ZanzibarIsland, List<String>> districtsByIsland = {
    ZanzibarIsland.unguja: [
      'Mjini (Stone Town)',
      'Magharibi A',
      'Magharibi B',
      'Chukwani',
      'Bububu',
      'Paje',
      'Nungwi',
      'Kaskazini A',
      'Kati',
    ],
    ZanzibarIsland.pemba: [
      'Chake Chake',
      'Wete',
      'Mkoani',
      'Micheweni',
    ],
  };

  static List<String> districtsFor(ZanzibarIsland? island) {
    if (island == null) {
      return [
        ...districtsByIsland[ZanzibarIsland.unguja]!,
        ...districtsByIsland[ZanzibarIsland.pemba]!,
      ];
    }
    return districtsByIsland[island] ?? const [];
  }
}
