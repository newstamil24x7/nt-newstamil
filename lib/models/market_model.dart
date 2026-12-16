class MarketIndex {
  final String label;
  final String value;
  final String change;
  final bool isUp;

  const MarketIndex({
    required this.label,
    required this.value,
    required this.change,
    required this.isUp,
  });
}

class MarketItem {
  final String name;
  final String value;
  final bool isUp;
  final bool hasDirection;

  const MarketItem({
    required this.name,
    required this.value,
    this.isUp = true,
    this.hasDirection = true,
  });
}

class IpoItem {
  final String company;
  final String priceBand;
  final String date;
  final String statusLabel;
  final String statusKey; // open, upcoming, closed

  const IpoItem({
    required this.company,
    required this.priceBand,
    required this.date,
    required this.statusLabel,
    required this.statusKey,
  });
}

class MutualFundItem {
  final String scheme;
  final String nav;
  final String date;
  final String change;
  final bool isUp;

  const MutualFundItem({
    required this.scheme,
    required this.nav,
    required this.date,
    required this.change,
    required this.isUp,
  });
}

class FuelCityRate {
  final String key;
  final String label;
  final String petrol;
  final String diesel;
  final String lpg;
  final String cng;

  const FuelCityRate({
    required this.key,
    required this.label,
    required this.petrol,
    required this.diesel,
    required this.lpg,
    required this.cng,
  });
}

class MarketDataModel {
  final List<MarketIndex> heroIndices;
  final List<MarketItem> miniIndices;
  final List<MarketItem> stockGainers;
  final List<MarketItem> stockLosers;
  final List<IpoItem> ipos;
  final List<MutualFundItem> mfGainers;
  final List<MutualFundItem> mfLosers;
  final List<FuelCityRate> fuelCities;

  const MarketDataModel({
    required this.heroIndices,
    required this.miniIndices,
    required this.stockGainers,
    required this.stockLosers,
    required this.ipos,
    required this.mfGainers,
    required this.mfLosers,
    required this.fuelCities,
  });
}
