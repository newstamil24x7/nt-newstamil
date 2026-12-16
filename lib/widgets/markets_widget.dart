import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/market_model.dart';
import '../theme/app_theme.dart';

class MarketsWidget extends StatefulWidget {
  final MarketDataModel data;

  const MarketsWidget({super.key, required this.data});

  @override
  State<MarketsWidget> createState() => _MarketsWidgetState();
}

class _MarketsWidgetState extends State<MarketsWidget> {
  final TextEditingController _quoteCtrl = TextEditingController();
  bool _showStockGainers = true;
  bool _showMfGainers = true;
  String _ipoFilter = 'all';
  int _selectedFuelIdx = 0;

  static const Color _upGreen = Color(0xFF16A34A);
  static const Color _downRed = Color(0xFFDC2626);

  @override
  void dispose() {
    _quoteCtrl.dispose();
    super.dispose();
  }

  Future<void> _searchQuote() async {
    final q = _quoteCtrl.text.trim().toUpperCase();
    if (q.isEmpty) return;
    final uri = Uri.parse('https://www.google.com/finance/quote/${Uri.encodeComponent(q)}:NSE');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.darkCard : Colors.white;
    final borderCol = isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF0F172A);
    final textSecondary = isDark ? Colors.grey.shade400 : const Color(0xFF64748B);

    final filteredIpos = widget.data.ipos
        .where((i) => _ipoFilter == 'all' || i.statusKey == _ipoFilter)
        .toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Live Stock Market Header Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(color: _upGreen, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'பங்குச்சந்தை & நிதி நிலவரம் (LIVE)',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                ),
                const Text(
                  'NSE • BSE',
                  style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // 2. Hero Indices (NIFTY 50 & SENSEX)
          if (widget.data.heroIndices.isNotEmpty)
            Row(
              children: widget.data.heroIndices.take(2).map((idx) {
                final color = idx.isUp ? _upGreen : _downRed;
                return Expanded(
                  child: Container(
                    margin: EdgeInsets.only(
                      right: idx == widget.data.heroIndices.first && widget.data.heroIndices.length > 1 ? 8 : 0,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: color.withAlpha(80), width: 1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          idx.label,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          idx.value,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textPrimary),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withAlpha(25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            idx.change,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          const SizedBox(height: 10),

          // 3. Quick Stock Quote Search Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderCol),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 20, color: textSecondary),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _quoteCtrl,
                    onSubmitted: (_) => _searchQuote(),
                    style: const TextStyle(fontSize: 13),
                    decoration: const InputDecoration(
                      hintText: 'பங்கு தேடல் (எ.கா: RELIANCE, TCS, SBIN)',
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _searchQuote,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                  child: const Text('தேடு', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 4. Sectoral Indices & Crude Oil
          if (widget.data.miniIndices.isNotEmpty) ...[
            _buildSectionCard(
              cardBg: cardBg,
              borderCol: borderCol,
              title: 'குறியீடுகள் (Indices)',
              child: Column(
                children: widget.data.miniIndices.map((item) {
                  final color = item.hasDirection ? (item.isUp ? _upGreen : _downRed) : textPrimary;
                  return _buildKeyValueRow(item.name, item.value, color, textPrimary, borderCol);
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 5. Top Gainers & Top Losers
          if (widget.data.stockGainers.isNotEmpty || widget.data.stockLosers.isNotEmpty) ...[
            _buildSectionCard(
              cardBg: cardBg,
              borderCol: borderCol,
              title: 'பங்குச் சந்தை நகர்வுகள்',
              trailing: _buildTwoTabs(
                leftLabel: 'Top Gainers',
                rightLabel: 'Top Losers',
                leftActive: _showStockGainers,
                onSelect: (val) => setState(() => _showStockGainers = val),
              ),
              child: Column(
                children: (_showStockGainers ? widget.data.stockGainers : widget.data.stockLosers).map((item) {
                  final color = item.isUp ? _upGreen : _downRed;
                  return _buildKeyValueRow(item.name, item.value, color, textPrimary, borderCol);
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 6. New IPOs
          if (widget.data.ipos.isNotEmpty) ...[
            _buildSectionCard(
              cardBg: cardBg,
              borderCol: borderCol,
              title: 'புதிய IPO சந்தை (New IPOs)',
              trailing: Wrap(
                spacing: 4,
                children: [
                  _buildFilterChip('All', 'all'),
                  _buildFilterChip('Open', 'open'),
                  _buildFilterChip('Upcoming', 'upcoming'),
                ],
              ),
              child: Column(
                children: filteredIpos.map((ipo) {
                  final isOpen = ipo.statusKey == 'open';
                  final isUpcoming = ipo.statusKey == 'upcoming';
                  final badgeCol = isOpen ? _upGreen : (isUpcoming ? const Color(0xFFD97706) : textSecondary);
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: borderCol.withAlpha(120))),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(ipo.company, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: textPrimary)),
                              const SizedBox(height: 2),
                              Text('${ipo.priceBand}  •  ${ipo.date}', style: TextStyle(fontSize: 11.5, color: textSecondary)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: badgeCol.withAlpha(25),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            ipo.statusLabel,
                            style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: badgeCol),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 7. Mutual Funds
          if (widget.data.mfGainers.isNotEmpty || widget.data.mfLosers.isNotEmpty) ...[
            _buildSectionCard(
              cardBg: cardBg,
              borderCol: borderCol,
              title: 'மியூச்சுவல் ஃபண்ட்',
              trailing: _buildTwoTabs(
                leftLabel: 'Gainers',
                rightLabel: 'Losers',
                leftActive: _showMfGainers,
                onSelect: (val) => setState(() => _showMfGainers = val),
              ),
              child: Column(
                children: (_showMfGainers ? widget.data.mfGainers : widget.data.mfLosers).map((mf) {
                  final color = mf.isUp ? _upGreen : _downRed;
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: borderCol.withAlpha(120))),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(mf.scheme, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: textPrimary)),
                              const SizedBox(height: 2),
                              Text('NAV: ${mf.nav}  •  ${mf.date}', style: TextStyle(fontSize: 11, color: textSecondary)),
                            ],
                          ),
                        ),
                        Text(
                          mf.change,
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: color),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 8. City-wise Fuel Rates
          if (widget.data.fuelCities.isNotEmpty) ...[
            _buildFuelSection(cardBg, borderCol, textPrimary, textSecondary, isDark),
            const SizedBox(height: 12),
          ],

          // Header for Market News below
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 4),
            child: Row(
              children: [
                Container(width: 4, height: 18, color: AppTheme.primaryRed),
                const SizedBox(width: 8),
                Text(
                  'பங்குச்சந்தை & வணிகச் செய்திகள்',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: textPrimary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required Color cardBg,
    required Color borderCol,
    required String title,
    Widget? trailing,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
              ),
              if (trailing != null) trailing,
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildKeyValueRow(String name, String val, Color valColor, Color nameColor, Color borderCol) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: borderCol.withAlpha(110))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(name, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: nameColor)),
          ),
          Text(val, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: valColor)),
        ],
      ),
    );
  }

  Widget _buildTwoTabs({
    required String leftLabel,
    required String rightLabel,
    required bool leftActive,
    required ValueChanged<bool> onSelect,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tabBtn(leftLabel, leftActive, () => onSelect(true)),
        const SizedBox(width: 4),
        _tabBtn(rightLabel, !leftActive, () => onSelect(false)),
      ],
    );
  }

  Widget _tabBtn(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryRed : Colors.grey.withAlpha(30),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final active = _ipoFilter == key;
    return _tabBtn(label, active, () => setState(() => _ipoFilter = key));
  }

  Widget _buildFuelSection(Color cardBg, Color borderCol, Color textPrimary, Color textSecondary, bool isDark) {
    final city = widget.data.fuelCities[_selectedFuelIdx.clamp(0, widget.data.fuelCities.length - 1)];
    return _buildSectionCard(
      cardBg: cardBg,
      borderCol: borderCol,
      title: 'இன்றைய எரிபொருள் விலை',
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderCol),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _selectedFuelIdx.clamp(0, widget.data.fuelCities.length - 1),
                isExpanded: true,
                items: List.generate(widget.data.fuelCities.length, (i) {
                  return DropdownMenuItem(
                    value: i,
                    child: Text(widget.data.fuelCities[i].label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  );
                }),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedFuelIdx = val);
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _fuelBox('⛽ பெட்ரோல்', '₹${city.petrol}', 'லிட்டர்', isDark, borderCol, textPrimary, textSecondary)),
              const SizedBox(width: 8),
              Expanded(child: _fuelBox('🚛 டீசல்', '₹${city.diesel}', 'லிட்டர்', isDark, borderCol, textPrimary, textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: _fuelBox('🔥 LPG சிலிண்டர்', '₹${city.lpg}', '14.2 கிலோ', isDark, borderCol, textPrimary, textSecondary)),
              const SizedBox(width: 8),
              Expanded(child: _fuelBox('🌿 CNG', '₹${city.cng}', 'கிலோ', isDark, borderCol, textPrimary, textSecondary)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fuelBox(String title, String price, String unit, bool isDark, Color borderCol, Color textPrimary, Color textSecondary) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderCol),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: textSecondary)),
          const SizedBox(height: 4),
          Text(price, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: textPrimary)),
          Text(unit, style: TextStyle(fontSize: 10.5, color: textSecondary)),
        ],
      ),
    );
  }
}
