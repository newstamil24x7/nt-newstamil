import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gold_rate_model.dart';
import '../models/market_model.dart';
import '../models/news_article.dart';

class ApiService {
  static const String baseUrl = 'https://newstamil.in/wp-json/wp/v2';

  // Fetch posts with optional category, search keyword, and pagination
  static Future<List<NewsArticle>> fetchPosts({
    int page = 1,
    int perPage = 10,
    int? categoryId,
    String? search,
  }) async {
    try {
      final queryParameters = <String, String>{
        '_embed': '1',
        'per_page': perPage.toString(),
        'page': page.toString(),
      };

      if (categoryId != null && categoryId > 0) {
        queryParameters['categories'] = categoryId.toString();
      }

      if (search != null && search.trim().isNotEmpty) {
        queryParameters['search'] = search.trim();
      }

      final uri = Uri.parse('$baseUrl/posts').replace(queryParameters: queryParameters);
      
      final response = await http.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'User-Agent': 'NewsTamilMobileApp/1.0',
        },
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        final articles = data.map((json) => NewsArticle.fromJson(json)).toList();

        // Auto-cache top 20 stories per category for offline reading
        if (page == 1 && (search == null || search.trim().isEmpty) && articles.isNotEmpty) {
          _cacheArticles('cached_feed_cat_${categoryId ?? 0}', articles.take(20).toList());
        }
        return articles;
      } else {
        throw Exception('Failed to load news posts: ${response.statusCode}');
      }
    } catch (e) {
      // Return offline-cached stories when in metro tunnels or low-network zones
      if (page == 1 && (search == null || search.trim().isEmpty)) {
        final cached = await _getCachedArticles('cached_feed_cat_${categoryId ?? 0}');
        if (cached.isNotEmpty) return cached;
      }
      return _getFallbackArticles();
    }
  }

  static Future<void> _cacheArticles(String key, List<NewsArticle> articles) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = articles.map((a) => jsonEncode(a.toJson())).toList();
      await prefs.setStringList(key, encoded);
    } catch (_) {}
  }

  static Future<List<NewsArticle>> _getCachedArticles(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(key) ?? [];
      return list.map((item) => NewsArticle.fromJson(jsonDecode(item))).toList();
    } catch (_) {
      return [];
    }
  }

  // Fetch top 5 recent posts specifically for breaking news marquee
  static Future<List<NewsArticle>> fetchBreakingNews() async {
    try {
      final uri = Uri.parse('$baseUrl/posts?_embed=1&per_page=5');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
        return data.map((json) => NewsArticle.fromJson(json)).toList();
      }
    } catch (_) {}
    return _getFallbackArticles().take(3).toList();
  }

  // Fetch live gold & silver rates directly from https://newstamil.in/gold-rate/
  static Future<GoldRateModel?> fetchGoldRates() async {
    try {
      final response = await http.get(
        Uri.parse('https://newstamil.in/gold-rate/'),
        headers: {'User-Agent': 'NewsTamilMobileApp/1.0'},
      ).timeout(const Duration(seconds: 12));

      if (response.statusCode != 200) return null;
      final html = utf8.decode(response.bodyBytes);

      final timeMatch = RegExp(r'class="nt-live-right"[\s\S]*?<span>(.*?)</span>').firstMatch(html);
      final updatedAt = timeMatch != null ? timeMatch.group(1)!.trim() : '';

      final cardExp = RegExp(
        r'class="nt-card-val"[^>]*>([\s\S]*?)</div>[\s\S]*?class="nt-card-footer"[^>]*>([\s\S]*?)</div>',
      );
      final matches = cardExp.allMatches(html).toList();
      if (matches.length < 4) return null;

      String strip(String s) => s.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
      String cleanPrice(String s) => strip(s).replaceAll(' ', '');

      final savaranRaw = matches[0];
      final gram22Raw = matches[1];
      final gram24Raw = matches[2];
      final silverRaw = matches[3];

      final silverVal = strip(silverRaw.group(1) ?? '').replaceAll('/ கிராம்', '').replaceAll(' ', '');

      return GoldRateModel(
        updatedAt: updatedAt,
        gold22kSavaran: cleanPrice(savaranRaw.group(1) ?? ''),
        gold22kSavaranChange: strip(savaranRaw.group(2) ?? ''),
        gold22kSavaranIsUp: !(savaranRaw.group(2) ?? '').contains('nt-down') && !(savaranRaw.group(2) ?? '').contains('குறைவு'),
        gold22kGram: cleanPrice(gram22Raw.group(1) ?? ''),
        gold22kGramChange: strip(gram22Raw.group(2) ?? ''),
        gold22kGramIsUp: !(gram22Raw.group(2) ?? '').contains('nt-down') && !(gram22Raw.group(2) ?? '').contains('குறைவு'),
        gold24kGram: cleanPrice(gram24Raw.group(1) ?? ''),
        gold24kGramChange: strip(gram24Raw.group(2) ?? ''),
        gold24kGramIsUp: !(gram24Raw.group(2) ?? '').contains('nt-down') && !(gram24Raw.group(2) ?? '').contains('குறைவு'),
        silverGram: silverVal,
        silverKg: strip(silverRaw.group(2) ?? ''),
      );
    } catch (_) {
      return null;
    }
  }

  // Fetch live stock market, IPO, Mutual Fund & Fuel data from https://newstamil.in/markets/
  static Future<MarketDataModel?> fetchMarketsData() async {
    try {
      final response = await http.get(
        Uri.parse('https://newstamil.in/markets/'),
        headers: {'User-Agent': 'NewsTamilMobileApp/1.0'},
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) return null;
      final html = utf8.decode(response.bodyBytes);

      String strip(String s) => s
          .replaceAll(RegExp(r'<[^>]*>'), ' ')
          .replaceAll('&amp;', '&')
          .replaceAll('&#8377;', '₹')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();

      String section(String startMarker, String endMarker) {
        final sIdx = html.indexOf(startMarker);
        if (sIdx < 0) return '';
        final eIdx = html.indexOf(endMarker, sIdx);
        return eIdx < 0 ? html.substring(sIdx) : html.substring(sIdx, eIdx);
      }

      // 1. Hero Indices (NIFTY 50 & SENSEX)
      final heroIndices = <MarketIndex>[];
      final heroExp = RegExp(
        r'class="nt-idx-label"[^>]*>([\s\S]*?)</div>[\s\S]*?class="nt-idx-val"[^>]*>([\s\S]*?)</div>[\s\S]*?class="nt-idx-chg([^"]*)"[^>]*>([\s\S]*?)</div>',
      );
      for (final m in heroExp.allMatches(html)) {
        heroIndices.add(MarketIndex(
          label: strip(m.group(1) ?? ''),
          value: strip(m.group(2) ?? ''),
          change: strip(m.group(4) ?? ''),
          isUp: !(m.group(3) ?? '').contains('nt-down'),
        ));
      }

      // Helper for .nt-mini-row lists
      List<MarketItem> parseMiniRows(String chunk) {
        final items = <MarketItem>[];
        final rowExp = RegExp(
          r'class="nt-mini-name"[^>]*>([\s\S]*?)</span>[\s\S]*?class="nt-mini-val([^"]*)"[^>]*>([\s\S]*?)</span>',
        );
        for (final m in rowExp.allMatches(chunk)) {
          final cls = m.group(2) ?? '';
          items.add(MarketItem(
            name: strip(m.group(1) ?? ''),
            value: strip(m.group(3) ?? ''),
            isUp: !cls.contains('nt-down'),
            hasDirection: cls.contains('nt-up') || cls.contains('nt-down'),
          ));
        }
        return items;
      }

      final miniIndices = parseMiniRows(section('குறியீடுகள்', 'Top Gainers'));
      final stockGainers = parseMiniRows(section('id="stk-gainers"', 'id="stk-losers"'));
      final stockLosers = parseMiniRows(section('id="stk-losers"', 'ntSearchStock'));

      // 2. IPO Table
      final ipos = <IpoItem>[];
      final ipoChunk = section('id="ntIpoTable"', '</table>');
      final trExp = RegExp(r'<tr[^>]*?(?:data-status="([^"]*)")?[^>]*>([\s\S]*?)</tr>');
      final tdExp = RegExp(r'<td[^>]*>([\s\S]*?)</td>');
      for (final tr in trExp.allMatches(ipoChunk)) {
        final cells = tdExp.allMatches(tr.group(2) ?? '').map((c) => strip(c.group(1) ?? '')).toList();
        if (cells.length >= 4) {
          ipos.add(IpoItem(
            company: cells[0],
            priceBand: cells[1],
            date: cells[2],
            statusLabel: cells[3],
            statusKey: tr.group(1) ?? 'open',
          ));
        }
      }

      // 3. Mutual Funds
      List<MutualFundItem> parseMf(String chunk) {
        final list = <MutualFundItem>[];
        for (final tr in trExp.allMatches(chunk)) {
          final cells = tdExp.allMatches(tr.group(2) ?? '').map((c) => strip(c.group(1) ?? '')).toList();
          if (cells.length >= 4) {
            list.add(MutualFundItem(
              scheme: cells[0],
              nav: cells[1],
              date: cells[2],
              change: cells[3],
              isUp: !cells[3].contains('-'),
            ));
          }
        }
        return list;
      }

      final mfGainers = parseMf(section('id="mf-gainers"', 'id="mf-losers"'));
      final mfLosers = parseMf(section('id="mf-losers"', 'MARKET NEWS'));

      // 4. Fuel Data JSON
      final fuelCities = <FuelCityRate>[];
      final fuelMatch = RegExp(r'const\s+ntFuelData\s*=\s*(\{[\s\S]*?\});').firstMatch(html);
      if (fuelMatch != null) {
        try {
          final Map<String, dynamic> decoded = jsonDecode(fuelMatch.group(1)!);
          decoded.forEach((key, val) {
            if (val is Map<String, dynamic>) {
              fuelCities.add(FuelCityRate(
                key: key,
                label: val['label']?.toString() ?? key,
                petrol: val['petrol']?.toString() ?? '-',
                diesel: val['diesel']?.toString() ?? '-',
                lpg: val['lpg']?.toString() ?? '-',
                cng: val['cng']?.toString() ?? '-',
              ));
            }
          });
        } catch (_) {}
      }

      return MarketDataModel(
        heroIndices: heroIndices,
        miniIndices: miniIndices,
        stockGainers: stockGainers,
        stockLosers: stockLosers,
        ipos: ipos,
        mfGainers: mfGainers,
        mfLosers: mfLosers,
        fuelCities: fuelCities,
      );
    } catch (_) {
      return null;
    }
  }

  // Local fallback mock articles if live server is temporarily unreachable
  static List<NewsArticle> _getFallbackArticles() {
    return [
      NewsArticle(
        id: 101,
        title: 'சென்னையில் மெட்ரோ ரயில் 2-ம் கட்ட பணிகள் தீவிரம்: முக்கிய வழித்தடங்கள் விரைவில் திறப்பு!',
        content: '<p>சென்னையில் பொது போக்குவரத்தை மேம்படுத்தும் நோக்கில் இரண்டாம் கட்ட மெட்ரோ ரயில் திட்ட பணிகள் தீவிரமாக நடைபெற்று வருகின்றன.</p>',
        excerpt: 'சென்னையில் இரண்டாம் கட்ட மெட்ரோ ரயில் திட்ட பணிகள் முழுவீச்சில் நடைபெற்று வருகின்றன...',
        date: DateTime.now().subtract(const Duration(minutes: 25)).toIso8601String(),
        link: 'https://newstamil.in/',
        imageUrl: 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=800&auto=format&fit=crop',
        categoryName: 'தமிழ்நாடு',
        authorName: 'NewsTamil நிருபர்',
      ),
      NewsArticle(
        id: 102,
        title: 'கூலி படத்தின் புதிய அதிரடி போஸ்டர் வெளியீடு: ரஜினி ரசிகர்களுக்கு மிகப்பெரிய கொண்டாட்டம்!',
        content: '<p>லோகேஷ் கனகராஜ் இயக்கத்தில் சூப்பர் ஸ்டார் ரஜினிகாந்த் நடிக்கும் கூலி திரைப்படத்தின் புதிய அப்டேட் இன்று வெளியாகியுள்ளது.</p>',
        excerpt: 'லோகேஷ் கனகராஜ் இயக்கத்தில் உருவாகும் கூலி படத்தின் எதிர்பார்ப்பு எகிறியுள்ளது...',
        date: DateTime.now().subtract(const Duration(hours: 1)).toIso8601String(),
        link: 'https://newstamil.in/',
        imageUrl: 'https://images.unsplash.com/photo-1517604931442-7e0c8ed2963c?w=800&auto=format&fit=crop',
        categoryName: 'சினிமா',
        authorName: 'சினிமா டெஸ்க்',
      ),
      NewsArticle(
        id: 103,
        title: 'இந்தியா-ஆஸ்திரேலியா டெஸ்ட் தொடர்: இந்திய அணியின் ஆடும் லெவன் அறிவிப்பு!',
        content: '<p>பார்டர்-கவாஸ்கர் கோப்பைக்கான டெஸ்ட் தொடரின் முதல் போட்டிக்கான இந்திய அணி தீவிர பயிற்சியில் ஈடுபட்டுள்ளது.</p>',
        excerpt: 'ஆஸ்திரேலியாவுக்கு எதிரான முதல் டெஸ்ட் போட்டிக்கான இந்திய அணியின் உத்தேச பட்டியல் வெளியீடு...',
        date: DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
        link: 'https://newstamil.in/',
        imageUrl: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=800&auto=format&fit=crop',
        categoryName: 'விளையாட்டு',
        authorName: 'ஸ்போர்ட்ஸ் டெஸ்க்',
      ),
    ];
  }
}
