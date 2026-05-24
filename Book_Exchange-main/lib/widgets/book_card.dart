import 'dart:io';
import 'package:flutter/material.dart';
import '../models/book_listing_model.dart';
import '../services/asset_service.dart';
import '../utils/app_theme.dart';

class BookCard extends StatelessWidget {
  final BookListingModel listing;
  final VoidCallback onTap;

  const BookCard({super.key, required this.listing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Image ──────────────────────────────────────────
            Expanded(
              flex: 11,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _BookImage(listing: listing),
                  // Type badge top-left only
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _TypeBadge(type: listing.listingType),
                  ),
                  // Condition badge REMOVED
                ],
              ),
            ),

            // ── Info ───────────────────────────────────────────
            Expanded(
              flex: 8,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      listing.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppTheme.textDark,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      listing.author,
                      style: const TextStyle(
                          color: AppTheme.textGrey, fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    // Price + views row  (course code REMOVED)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          listing.priceDisplay,
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.remove_red_eye_outlined,
                                size: 11, color: AppTheme.textGrey),
                            const SizedBox(width: 2),
                            Text(
                              '${listing.views}',
                              style: const TextStyle(
                                  fontSize: 10, color: AppTheme.textGrey),
                            ),
                          ],
                        ),
                      ],
                    ),
                    // Course line REMOVED
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookImage extends StatelessWidget {
  final BookListingModel listing;
  const _BookImage({required this.listing});

  @override
  Widget build(BuildContext context) {
    if (listing.images.isNotEmpty) {
      final raw = listing.images.first;
      final img = AssetService().resolve(raw);
      if (img.startsWith('/')) {
        return Image.file(
          File(img),
          fit: BoxFit.cover, // ← full cover, centered
          alignment: Alignment.center,
          errorBuilder: (_, __, ___) => _Placeholder(title: listing.title),
        );
      }
      return Image.network(
        img,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        errorBuilder: (_, __, ___) => _Placeholder(title: listing.title),
      );
    }
    return _Placeholder(title: listing.title);
  }
}

class _Placeholder extends StatelessWidget {
  final String title;
  const _Placeholder({required this.title});

  static const _colors = [
    Color(0xFF1565C0),
    Color(0xFF2E7D32),
    Color(0xFF6A1B9A),
    Color(0xFFBF360C),
    Color(0xFF00695C),
    Color(0xFF4527A0),
  ];

  @override
  Widget build(BuildContext context) {
    final color = _colors[title.length % _colors.length];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.08),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.menu_book_rounded,
                size: 38, color: color.withValues(alpha: 0.5)),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  color: color.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Type badge — new distinct colors ──────────────────────────────
// Sell  → deep blue
// Exchange → deep purple
// Both  → teal
class _TypeBadge extends StatelessWidget {
  final String type;
  const _TypeBadge({required this.type});

  static const _sellColor = Color(0xFF1565C0); // deep blue
  static const _exchangeColor = Color(0xFF6A1B9A); // deep purple
  static const _bothColor = Color(0xFF00695C); // teal

  Color get _color {
    switch (type) {
      case 'Sell':
        return _sellColor;
      case 'Exchange':
        return _exchangeColor;
      case 'Both':
        return _bothColor;
      default:
        return _sellColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        type,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
