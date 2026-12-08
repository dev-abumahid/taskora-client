import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);

class ProviderCategoriesSection extends StatelessWidget {
  const ProviderCategoriesSection({super.key});

  static const _categories = [
    (Icons.handyman_outlined, 'Handyman'),
    (Icons.cleaning_services_outlined, 'Cleaning'),
    (Icons.local_shipping_outlined, 'Moving'),
    (Icons.yard_outlined, 'Gardening'),
    (Icons.format_paint_outlined, 'Painting'),
    (Icons.chair_outlined, 'Assembly'),
    (Icons.pets_outlined, 'Pet Care'),
    (Icons.more_horiz_rounded, '& More'),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 1050;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 48,
        isMobile ? 44 : 84,
        isMobile ? 16 : 48,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 72,
              vertical: isMobile ? 22 : 30,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF8FF),
              border: Border.all(color: const Color(0xFFD5E7F8)),
              borderRadius: BorderRadius.circular(28),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildCopy(isMobile: true),
                      const SizedBox(height: 20),
                      _buildGrid(isMobile: true),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: _buildCopy(isMobile: false),
                        ),
                      ),
                      const SizedBox(width: 36),
                      _buildGrid(isMobile: false),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopy({required bool isMobile}) {
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          'POPULAR TASK CATEGORIES',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.w700,
            color: _primaryBlue,
            letterSpacing: isMobile ? 2.0 : 2.2,
          ),
        ),
        const SizedBox(height: 8),
        RichText(
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              color: _darkNavy,
              height: 1.15,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Tasks You Can\n'),
              TextSpan(
                text: 'Offer Your Skills In',
                style: TextStyle(color: _primaryBlue),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'From home services to everyday tasks, there are plenty of opportunities to showcase what you do best.',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF44526E),
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildGrid({required bool isMobile}) {
    if (isMobile) {
      // 4-column grid matching HTML mobile
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.85,
        ),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          return _CategoryTile(
            icon: cat.$1,
            label: cat.$2,
            isMobile: true,
          );
        },
      );
    }

    // 4x2 grid of 128px tiles matching HTML desktop
    return SizedBox(
      width: (128.0 * 4) + (12.0 * 3),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: _categories.map((cat) {
          return SizedBox(
            width: 128,
            child: _CategoryTile(
              icon: cat.$1,
              label: cat.$2,
              isMobile: false,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CategoryTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isMobile;

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.isMobile,
  });

  @override
  State<_CategoryTile> createState() => _CategoryTileState();
}

class _CategoryTileState extends State<_CategoryTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        padding: EdgeInsets.symmetric(
          vertical: widget.isMobile ? 12 : 16,
          horizontal: widget.isMobile ? 2 : 6,
        ),
        decoration: BoxDecoration(
          color: _primaryBlue,
          borderRadius: BorderRadius.circular(widget.isMobile ? 14 : 18),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? const Color(0x660874F8)
                  : const Color(0x470874F8),
              blurRadius: _isHovered ? 26 : 22,
              offset: Offset(0, _isHovered ? 12 : 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: widget.isMobile ? 30 : 44,
              height: widget.isMobile ? 30 : 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(widget.isMobile ? 9 : 12),
              ),
              child: Icon(
                widget.icon,
                color: _primaryBlue,
                size: widget.isMobile ? 16 : 22,
              ),
            ),
            SizedBox(height: widget.isMobile ? 6 : 8),
            Text(
              widget.label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: ReferralFonts.poppins(
                fontSize: widget.isMobile ? 12 : 15,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
