import 'package:flutter/material.dart';
import '../models/gold_rate_model.dart';
import '../theme/app_theme.dart';

class GoldRateWidget extends StatelessWidget {
  final GoldRateModel rate;

  const GoldRateWidget({super.key, required this.rate});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF78350F) : const Color(0xFFFDE68A),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Live Header Ribbon
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryRed,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'நேரலை: சென்னை தங்கம் & வெள்ளி விலை',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.amber.shade200 : const Color(0xFF78350F),
                  ),
                ),
              ),
            ],
          ),
          if (rate.updatedAt.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              'புதுப்பிக்கப்பட்டது: ${rate.updatedAt}',
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.grey.shade400 : const Color(0xFF92400E),
              ),
            ),
          ],
          const SizedBox(height: 10),

          // Row 1: 22K Savaran (Featured) + 22K 1g
          Row(
            children: [
              Expanded(
                child: _buildRateCard(
                  isDark: isDark,
                  title: '22K தங்கம் (1 சவரன்)',
                  price: rate.gold22kSavaran,
                  change: rate.gold22kSavaranChange,
                  isUp: rate.gold22kSavaranIsUp,
                  isFeatured: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildRateCard(
                  isDark: isDark,
                  title: '22K தங்கம் (1 கிராம்)',
                  price: rate.gold22kGram,
                  change: rate.gold22kGramChange,
                  isUp: rate.gold22kGramIsUp,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Row 2: 24K 1g + Silver
          Row(
            children: [
              Expanded(
                child: _buildRateCard(
                  isDark: isDark,
                  title: '24K சுத்த தங்கம் (1g)',
                  price: rate.gold24kGram,
                  change: rate.gold24kGramChange,
                  isUp: rate.gold24kGramIsUp,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSilverCard(isDark: isDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRateCard({
    required bool isDark,
    required String title,
    required String price,
    required String change,
    required bool isUp,
    bool isFeatured = false,
  }) {
    final bgColor = isFeatured
        ? (isDark ? const Color(0xFF451A03) : const Color(0xFFFEF3C7))
        : (isDark ? const Color(0xFF1E293B) : Colors.white);
    final borderColor = isFeatured
        ? (isDark ? const Color(0xFFD97706) : const Color(0xFFF59E0B))
        : (isDark ? AppTheme.darkBorder : const Color(0xFFE2E8F0));

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            price,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          if (change.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isUp
                    ? const Color(0xFFDC2626).withAlpha(25)
                    : const Color(0xFF16A34A).withAlpha(25),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${isUp ? '▲' : '▼'} $change',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: isUp ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSilverCard({required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppTheme.darkBorder : const Color(0xFFCBD5E1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'வெள்ளி விலை (சென்னை)',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.grey.shade300 : const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${rate.silverGram} / g',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          if (rate.silverKg.isNotEmpty)
            Text(
              rate.silverKg,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.grey.shade400 : const Color(0xFF475569),
              ),
            ),
        ],
      ),
    );
  }
}
