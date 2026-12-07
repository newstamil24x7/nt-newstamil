class GoldRateModel {
  final String updatedAt;
  final String gold22kSavaran;
  final String gold22kSavaranChange;
  final bool gold22kSavaranIsUp;
  final String gold22kGram;
  final String gold22kGramChange;
  final bool gold22kGramIsUp;
  final String gold24kGram;
  final String gold24kGramChange;
  final bool gold24kGramIsUp;
  final String silverGram;
  final String silverKg;

  const GoldRateModel({
    required this.updatedAt,
    required this.gold22kSavaran,
    required this.gold22kSavaranChange,
    required this.gold22kSavaranIsUp,
    required this.gold22kGram,
    required this.gold22kGramChange,
    required this.gold22kGramIsUp,
    required this.gold24kGram,
    required this.gold24kGramChange,
    required this.gold24kGramIsUp,
    required this.silverGram,
    required this.silverKg,
  });
}
