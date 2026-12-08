import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// About Stats Section (#p-about .stats)
class AboutStatsSection extends StatelessWidget {
  const AboutStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final hpad = isMobile ? 16.0 : 48.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hpad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Transform.translate(
            offset: Offset(0, isMobile ? -24 : -34),
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF063781), Color(0xFF0758CF)],
                ),
                borderRadius: BorderRadius.circular(isMobile ? 18 : 24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x42063781),
                    blurRadius: 36,
                    offset: Offset(0, 16),
                  ),
                ],
              ),
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 6 : 12,
                vertical: isMobile ? 12 : 16,
              ),
              child: isMobile
                  ? Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatItem(
                                value: 'AU',
                                label: 'Proudly Australian marketplace',
                                isMobile: true,
                                hasRightBorder: true,
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                value: 'ABN',
                                label: 'Registered business · 14 696 072 189',
                                isMobile: true,
                                hasRightBorder: false,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatItem(
                                value: '2026',
                                label: 'The year our story begins',
                                isMobile: true,
                                hasRightBorder: true,
                              ),
                            ),
                            Expanded(
                              child: _buildStatItem(
                                value: '3',
                                label: 'Kinds of help: one-off, regular, specialist',
                                isMobile: true,
                                hasRightBorder: false,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : IntrinsicHeight(
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatItem(
                              value: 'AU',
                              label: 'Proudly Australian marketplace',
                              isMobile: false,
                              hasRightBorder: true,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              value: 'ABN',
                              label: 'Registered business · 14 696 072 189',
                              isMobile: false,
                              hasRightBorder: true,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              value: '2026',
                              label: 'The year our story begins',
                              isMobile: false,
                              hasRightBorder: true,
                            ),
                          ),
                          Expanded(
                            child: _buildStatItem(
                              value: '3',
                              label: 'Kinds of help: one-off, regular, specialist',
                              isMobile: false,
                              hasRightBorder: false,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required bool isMobile,
    required bool hasRightBorder,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 16),
      decoration: BoxDecoration(
        border: hasRightBorder
            ? const Border(
                right: BorderSide(
                  color: Color(0x40FFFFFF), // rgba(255,255,255,.25)
                  width: 1,
                ),
              )
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            textAlign: TextAlign.center,
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 24 : 30,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -1,
              height: 1.0,
            ),
          ),
          SizedBox(height: isMobile ? 3 : 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 11.5 : 13,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFD8E8FF),
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
