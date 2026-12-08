import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);

class ProviderProcessSection extends StatelessWidget {
  const ProviderProcessSection({super.key});

  static const _steps = [
    (
      Icons.person_add_alt_1_rounded,
      'Create Provider Profile',
      'Sign up, add your skills, experience and service areas.',
    ),
    (
      Icons.search_rounded,
      'Browse\nAvailable Tasks',
      'Find tasks that match your skills, location and schedule.',
    ),
    (
      Icons.handshake_rounded,
      'Submit Your\nBid',
      'Send a competitive offer with your price, timeline and details.',
    ),
    (
      Icons.task_alt_rounded,
      'Get Hired & Do\nthe Job',
      'Get selected, complete the task and deliver great work.',
    ),
    (
      Icons.payments_rounded,
      'Receive Your\nPayment',
      'Get paid securely once the task is completed.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 1000;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 44 : 84,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1280),
          child: Column(
            children: [
              // Section Header
              Text(
                'GET STARTED',
                textAlign: TextAlign.center,
                style: ReferralFonts.poppins(
                  fontSize: isMobile ? 13 : 15,
                  fontWeight: FontWeight.w700,
                  color: _primaryBlue,
                  letterSpacing: isMobile ? 2.0 : 2.2,
                ),
              ),
              const SizedBox(height: 8),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: ReferralFonts.poppins(
                    fontSize: isMobile ? 28 : 38,
                    fontWeight: FontWeight.w700,
                    color: _darkNavy,
                    height: 1.15,
                    letterSpacing: -0.5,
                  ),
                  children: const [
                    TextSpan(text: 'A Simple Process to '),
                    TextSpan(
                      text: 'Start Earning',
                      style: TextStyle(color: _primaryBlue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Get started in minutes and turn your skills into real income.',
                textAlign: TextAlign.center,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 15 : 17,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF44526E),
                  height: 1.5,
                ),
              ),
              SizedBox(height: isMobile ? 28 : 44),

              // Steps Layout
              isMobile
                  ? Column(
                      children: _steps.asMap().entries.map((entry) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _MobileProcessCard(
                            number: entry.key + 1,
                            icon: entry.value.$1,
                            title: entry.value.$2.replaceAll('\n', ' '),
                            desc: entry.value.$3,
                          ),
                        );
                      }).toList(),
                    )
                  : IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _steps.asMap().entries.map((entry) {
                          final isLast = entry.key == _steps.length - 1;
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(right: isLast ? 0 : 16),
                              child: _DesktopProcessCard(
                                number: entry.key + 1,
                                icon: entry.value.$1,
                                title: entry.value.$2,
                                desc: entry.value.$3,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DesktopProcessCard extends StatefulWidget {
  final int number;
  final IconData icon;
  final String title;
  final String desc;

  const _DesktopProcessCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  State<_DesktopProcessCard> createState() => _DesktopProcessCardState();
}

class _DesktopProcessCardState extends State<_DesktopProcessCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.translationValues(0, _isHovered ? -3 : 0, 0),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          fit: StackFit.expand,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 38, 16, 26),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: _isHovered
                      ? _primaryBlue.withValues(alpha: 0.35)
                      : const Color(0xFFDCEBFC),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _isHovered
                        ? const Color(0x1F06144E)
                        : const Color(0x1206144E),
                    blurRadius: _isHovered ? 28 : 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: _primaryBlue,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      widget.icon,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 50,
                    child: Center(
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: ReferralFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: _darkNavy,
                          height: 1.25,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.desc,
                    textAlign: TextAlign.center,
                    style: ReferralFonts.roboto(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF44526E),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),

            // Number Badge
            Positioned(
              top: -16,
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _darkNavy,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33041256),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  '${widget.number}',
                  style: ReferralFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileProcessCard extends StatelessWidget {
  final int number;
  final IconData icon;
  final String title;
  final String desc;

  const _MobileProcessCard({
    required this.number,
    required this.icon,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCEBFC)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0F06144E),
                blurRadius: 16,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _primaryBlue,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: ReferralFonts.poppins(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: _darkNavy,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: ReferralFonts.roboto(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: const Color(0xFF44526E),
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Number Badge
        Positioned(
          top: -10,
          left: -8,
          child: Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _darkNavy,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33041256),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              '$number',
              style: ReferralFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
