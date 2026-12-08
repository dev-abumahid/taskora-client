import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

/// What We Do Section (#p-about .wwd)
class AboutWhatWeDoSection extends StatelessWidget {
  const AboutWhatWeDoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);
    final hpad = isMobile ? 16.0 : 48.0;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: hpad),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Padding(
            padding: EdgeInsets.only(top: isMobile ? 44 : 84),
            child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F8FF),
              borderRadius: BorderRadius.circular(isMobile ? 24 : 32),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 18 : 64,
              vertical: isMobile ? 26 : 56,
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildLeftContent(context, isMobile: true),
                      const SizedBox(height: 36),
                      _buildRightPhone(context, isMobile: true),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 11,
                        child: _buildLeftContent(context, isMobile: false),
                      ),
                      const SizedBox(width: 64),
                      Expanded(
                        flex: 10,
                        child: _buildRightPhone(context, isMobile: false),
                      ),
                    ],
                  ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLeftContent(BuildContext context, {required bool isMobile}) {
    const steps = [
      ('1', 'Post a Task', 'Describe what you need in clear details.'),
      ('2', 'Find a Provider', 'Compare bids and choose the right match.'),
      ('3', 'Get It Done', 'Your provider completes the task as agreed.'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Eyebrow
        Text(
          'WHAT WE DO',
          style: ReferralFonts.poppins(
            fontSize: isMobile ? 13 : 15,
            fontWeight: FontWeight.w700,
            letterSpacing: isMobile ? 2.0 : 2.2,
            color: const Color(0xFF0874F8),
          ),
        ),
        const SizedBox(height: 8),
        // Heading
        RichText(
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              height: 1.15,
              letterSpacing: -0.5,
              color: const Color(0xFF041256),
            ),
            children: const [
              TextSpan(text: 'Bringing People\n'),
              TextSpan(
                text: 'and Skills Together',
                style: TextStyle(color: Color(0xFF025FE0)),
              ),
            ],
          ),
        ),
        SizedBox(height: isMobile ? 8 : 14),
        // Subtitle
        Text(
          'Whether it\'s a one-off task, regular help or a specialist job, Taskora makes it easy to post a task, find the right provider, and get it done.',
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 17,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF27365A),
            height: 1.55,
          ),
        ),
        SizedBox(height: isMobile ? 20 : 28),
        // Steps list
        Column(
          children: steps.map((s) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 14 : 20,
                  vertical: isMobile ? 12 : 16,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFDCEBFC)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D19466E),
                      blurRadius: 18,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0874F8),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          s.$1,
                          style: ReferralFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$2,
                            style: ReferralFonts.poppins(
                              fontSize: isMobile ? 16 : 17,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF041256),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            s.$3,
                            style: ReferralFonts.roboto(
                              fontSize: isMobile ? 13 : 14,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF44526E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRightPhone(BuildContext context, {required bool isMobile}) {
    return SizedBox(
      height: isMobile ? 424 : 415,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Floating Icon 1 (House)
          Positioned(
            left: 0,
            top: 150,
            child: _buildFloatingIcon(
              Icons.home_rounded,
              isMobile: isMobile,
            ),
          ),
          // Floating Icon 2 (Wrench)
          Positioned(
            right: 0,
            top: 20,
            child: _buildFloatingIcon(
              Icons.handyman_rounded,
              isMobile: isMobile,
            ),
          ),
          // Floating Icon 3 (Calendar Check)
          Positioned(
            right: isMobile ? 0 : -6,
            top: 230,
            child: _buildFloatingIcon(
              Icons.event_available_rounded,
              isMobile: isMobile,
            ),
          ),
          // Phone frame (.ph1)
          _buildPhoneFrame(isMobile: isMobile),
        ],
      ),
    );
  }

  Widget _buildFloatingIcon(IconData icon, {required bool isMobile}) {
    final size = isMobile ? 58.0 : 76.0;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isMobile ? 17 : 22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2419466E), // rgba(25,70,110,.14)
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Center(
        child: Icon(
          icon,
          size: isMobile ? 24 : 32,
          color: const Color(0xFF0874F8),
        ),
      ),
    );
  }

  Widget _buildPhoneFrame({required bool isMobile}) {
    final phoneWidth = isMobile ? 224.0 : 236.0;
    final phoneHeight = isMobile ? 410.0 : 408.0;

    return Container(
      width: phoneWidth,
      height: phoneHeight,
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAFF),
        borderRadius: BorderRadius.circular(38),
        border: Border.all(color: const Color(0xFF0874F8), width: 6),
        boxShadow: const [
          BoxShadow(
            color: Color(0x380874F8), // rgba(8,116,248,.22)
            blurRadius: 36,
            offset: Offset(0, 18),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          color: const Color(0xFFF7FAFF),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Phone Notch (.nt)
              Align(
                alignment: Alignment.topCenter,
                child: Container(
                  width: 70,
                  height: 18,
                  margin: const EdgeInsets.only(bottom: 4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF0874F8),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(14),
                      bottomRight: Radius.circular(14),
                    ),
                  ),
                ),
              ),
              // Status Bar (.sb)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '9:41',
                      style: ReferralFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF071451),
                      ),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.signal_cellular_alt, size: 9, color: Color(0xFF071451)),
                        SizedBox(width: 4),
                        Icon(Icons.wifi, size: 9, color: Color(0xFF071451)),
                        SizedBox(width: 4),
                        Icon(Icons.battery_full, size: 9, color: Color(0xFF071451)),
                      ],
                    ),
                  ],
                ),
              ),
              // App Bar header (.hd)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'taskora',
                      style: ReferralFonts.poppins(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0874F8),
                        letterSpacing: -1,
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x1F19466E), // rgba(25,70,110,.12)
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.notifications_none_rounded,
                          size: 14,
                          color: Color(0xFF071451),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Greeting (.gr)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome back',
                      style: ReferralFonts.roboto(
                        fontSize: 11,
                        color: const Color(0xFF44526E),
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      'What do you need today?',
                      style: ReferralFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF071451),
                      ),
                    ),
                  ],
                ),
              ),
              // 3 mini items (.it)
              _buildPhoneItem(
                icon: Icons.search_rounded,
                title: 'Post a Task',
                subtitle: 'Describe what you need',
              ),
              _buildPhoneItem(
                icon: Icons.groups_rounded,
                title: 'Find a Provider',
                subtitle: 'Compare bids, pick the best',
              ),
              _buildPhoneItem(
                icon: Icons.check_circle_rounded,
                title: 'Get It Done',
                subtitle: 'Completed as agreed',
              ),
              // Progress Card (.pg)
              Container(
                margin: const EdgeInsets.fromLTRB(14, 10, 14, 0),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF063781), Color(0xFF0758CF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Home cleaning',
                          style: ReferralFonts.poppins(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'In progress',
                            style: ReferralFonts.roboto(
                              fontSize: 9,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: 0.7,
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF8CCBFF),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Bottom Navigation Bar (.nv)
              Container(
                padding: const EdgeInsets.fromLTRB(6, 10, 6, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: Color(0xFFE6EEF8), width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: const [
                    Icon(Icons.home_rounded, size: 16, color: Color(0xFF0874F8)),
                    Icon(Icons.checklist_rounded, size: 16, color: Color(0xFF9AA9C7)),
                    Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Color(0xFF9AA9C7)),
                    Icon(Icons.person_outline_rounded, size: 16, color: Color(0xFF9AA9C7)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 0),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1419466E), // rgba(25,70,110,.08)
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Icon(
                icon,
                size: 14,
                color: const Color(0xFF0874F8),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ReferralFonts.poppins(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF071451),
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.roboto(
                    fontSize: 9.5,
                    color: const Color(0xFF6B7A99),
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 14,
            color: Color(0xFF9AA9C7),
          ),
        ],
      ),
    );
  }
}
