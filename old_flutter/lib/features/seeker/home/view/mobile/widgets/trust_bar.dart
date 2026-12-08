import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';

class TrustBar extends StatelessWidget {
  const TrustBar({super.key});

  @override
  Widget build(BuildContext context) {
    const items = [
      _TrustItem(
        icon: Icons.shield_outlined,
        label: 'Verified Providers',
        description: 'Trusted and background-checked',
      ),
      _TrustItem(
        icon: Icons.star_rounded,
        label: 'Rated & Reviewed',
        description: 'Real feedback from customers',
      ),
      _TrustItem(
        icon: Icons.chat_bubble_outline,
        label: 'Secure Messaging',
        description: 'Chat and manage your tasks safely',
      ),
      _TrustItem(
        icon: Icons.credit_card_outlined,
        label: 'Safe Payment',
        description: 'Secure and protected transactions',
      ),
    ];

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0D5BC2), Color(0xFF124698), Color(0xFF163D82)],
        ),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.md,
        vertical: 14,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: items[0]),
              const SizedBox(width: AppDimens.smMd),
              Expanded(child: items[1]),
            ],
          ),
          const SizedBox(height: AppDimens.smMd),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: items[2]),
              const SizedBox(width: AppDimens.smMd),
              Expanded(child: items[3]),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrustItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;

  const _TrustItem({
    required this.icon,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 17, color: const Color(0xFF1469D7)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: AppDimens.fontSmMd,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: Colors.white,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppDimens.xxs),
              Text(
                description,
                style: GoogleFonts.inter(
                  fontSize: AppDimens.fontXs,
                  fontWeight: FontWeight.w400,
                  height: 1.25,
                  color: const Color(0xFFD8E8FF),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
