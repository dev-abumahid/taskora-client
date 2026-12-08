import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';

class AboutBenefitsSection extends StatelessWidget {
  const AboutBenefitsSection({super.key});

  static const _items = [
    (
      'Safe & Reliable',
      'Verified users and secure payments',
      FontAwesomeIcons.shieldHalved,
    ),
    (
      'Flexible & Convenient',
      'Get help or find work on your schedule',
      FontAwesomeIcons.clock,
    ),
    (
      'A Growing Community',
      'People helping people across different needs',
      FontAwesomeIcons.users,
    ),
    (
      'Built for You',
      'Simple, transparent and easy to use',
      FontAwesomeIcons.handSparkles,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final mobile = LayoutUtils.isMobileOrTablet(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? AppDimens.md : 70,
        vertical: mobile ? 48 : 70,
      ),
      child: Column(
        children: [
          Text(
            'WHY TASKORA',
            style: GoogleFonts.montserrat(
              color: const Color(0xFF1172EA),
              fontSize: 14,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'A Better Task Experience',
            textAlign: TextAlign.center,
            style: GoogleFonts.montserrat(
              color: const Color(0xFF0D3377),
              fontSize: mobile ? 30 : 39,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 32),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Flex(
              direction: mobile ? Axis.vertical : Axis.horizontal,
              children: _items.map((item) {
                final content = Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: mobile
                        ? null
                        : const Border(
                            right: BorderSide(color: Color(0xFFC5D8E9)),
                          ),
                  ),
                  child: Column(
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: const Color(0xFFD9EDFF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: FaIcon(
                            item.$3,
                            color: const Color(0xFF1172EA),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.$1,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF112E5B),
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.$2,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.montserrat(
                          color: const Color(0xFF253959),
                          fontSize: 11,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                );
                return mobile ? content : Expanded(child: content);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
