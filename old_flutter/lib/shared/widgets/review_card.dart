import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// Review card matching `.rcard` in `Taskora Final Preview 7 Pages.html`.
/// Displays category chip, avatar, task title, description, location, time, rating, and price.
class ReviewCard extends StatefulWidget {
  final double rating;
  final String review;
  final String avatarUrl;
  final String name;
  final String timeAgo;
  final String? category;
  final String? title;
  final String? location;
  final String? price;
  final VoidCallback? onTap;

  const ReviewCard({
    super.key,
    required this.rating,
    required this.review,
    this.avatarUrl = '',
    required this.name,
    required this.timeAgo,
    this.category,
    this.title,
    this.location,
    this.price,
    this.onTap,
  });

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final cat = (widget.category != null && widget.category!.trim().isNotEmpty)
        ? widget.category!.trim()
        : null;
    final cardTitle = (widget.title != null && widget.title!.trim().isNotEmpty)
        ? widget.title!.trim()
        : null;
    final loc = (widget.location != null && widget.location!.trim().isNotEmpty)
        ? widget.location!.trim()
        : null;
    final cost = (widget.price != null && widget.price!.trim().isNotEmpty)
        ? (widget.price!.trim().startsWith('\$')
            ? widget.price!.trim()
            : '\$${widget.price!.trim()}')
        : null;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
          width: 300,
          height: 226,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: _isHovered
                  ? const Color(0xFFC7DEFA)
                  : const Color(0xFFE1ECF9),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? const Color(0x1F19466E) // rgba(25,70,110,.12)
                    : const Color(0x1419466E), // rgba(25,70,110,.08)
                blurRadius: _isHovered ? 24 : 18,
                offset: Offset(0, _isHovered ? 10 : 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Top row: User Info (Avatar + Name + Verified Badge) and Category / Quote Icon
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Avatar (.av)
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFC9DDF6), Color(0xFF9DBFEA)],
                      ),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26000000), // rgba(0,0,0,.15)
                          blurRadius: 4,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: widget.avatarUrl.isNotEmpty
                        ? Image.network(
                            widget.avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Center(
                              child: Text(
                                widget.name.isNotEmpty
                                    ? widget.name[0].toUpperCase()
                                    : 'A',
                                style: ReferralFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              widget.name.isNotEmpty
                                  ? widget.name[0].toUpperCase()
                                  : 'A',
                              style: ReferralFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),

                  // Name + Verified Badge
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ReferralFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF07134A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 12,
                              color: Color(0xFF0874F8),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Verified Customer',
                              style: ReferralFonts.roboto(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF5A6C8C),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Top right: Category Chip (if present) OR decorative quote icon
                  if (cat != null) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 112),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF3FF),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            cat.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ReferralFonts.poppins(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: const Color(0xFF2F5F9E),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ] else
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Color(0xFFF0F6FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.format_quote_rounded,
                        size: 16,
                        color: Color(0xFF0874F8),
                      ),
                    ),
                ],
              ),

              // 2. Title (.tt) - if available
              if (cardTitle != null) ...[
                const SizedBox(height: 10),
                Text(
                  cardTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                    color: const Color(0xFF07134A),
                  ),
                ),
              ],

              // 3. Description / Review (.dd)
              if (widget.review.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  widget.review,
                  maxLines: cardTitle != null ? 3 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.roboto(
                    fontSize: 13,
                    height: 1.45,
                    color: const Color(0xFF4A5568),
                  ),
                ),
              ],

              const Spacer(),

              // 4. Meta row: Location (if available) + Time (if cost is also present)
              if (loc != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: Color(0xFF0874F8),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              loc,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ReferralFonts.roboto(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF5A6C8C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (cost != null && widget.timeAgo.trim().isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: Color(0xFF0874F8),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.timeAgo,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ReferralFonts.roboto(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF5A6C8C),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
              ],

              // 5. Bottom row: Rating Badge (left) + Price or Time (right)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Rating Badge (.rt)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4.5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFE6EEF8)),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x1419466E), // rgba(25,70,110,.08)
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: Color(0xFFF7B500),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${widget.rating.toStringAsFixed(1)} rating',
                          style: ReferralFonts.roboto(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF07134A),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Right side: Price (if present) OR Time (if cost is null)
                  if (cost != null)
                    Flexible(
                      child: Text(
                        cost,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ReferralFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF07134A),
                        ),
                      ),
                    )
                  else if (widget.timeAgo.trim().isNotEmpty)
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: Color(0xFF0874F8),
                          ),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              widget.timeAgo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ReferralFonts.roboto(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF5A6C8C),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
