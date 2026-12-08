import 'dart:async';
import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);

class ProviderTestimonialsSection extends StatefulWidget {
  const ProviderTestimonialsSection({super.key});

  @override
  State<ProviderTestimonialsSection> createState() =>
      _ProviderTestimonialsSectionState();
}

class _ProviderTestimonialsSectionState
    extends State<ProviderTestimonialsSection> {
  final ScrollController _scrollController = ScrollController();
  Timer? _autoScrollTimer;
  bool _isHovered = false;

  static const _reviews = [
    (
      'J',
      'James R.',
      'Handyman',
      "A great platform! I've been getting consistent tasks in my area and the payment process is easy.",
    ),
    (
      'S',
      'Sarah K.',
      'Cleaner',
      'I love the flexibility. I can choose the tasks that fit my schedule and build my own client base.',
    ),
    (
      'D',
      'Daniel M.',
      'Mover',
      'Taskora makes it simple to find real local jobs. The communication tools are also very helpful.',
    ),
    (
      'P',
      'Priya S.',
      'Gardener',
      'Setting my own price and talking details before the job made every booking feel clear and fair.',
    ),
    (
      'T',
      'Tom W.',
      'Painter',
      'Clients post exactly what they need, so I can bid with confidence and plan my week around real work.',
    ),
    (
      'A',
      'Aisha N.',
      'Cleaner',
      'Getting paid securely through the platform means I can focus on doing a great job.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _startAutoScroll();
  }

  void _startAutoScroll() {
    _autoScrollTimer?.cancel();
    _autoScrollTimer =
        Timer.periodic(const Duration(milliseconds: 40), (timer) {
      if (!mounted || _isHovered || !_scrollController.hasClients) return;
      final maxScroll = _scrollController.position.maxScrollExtent;
      final current = _scrollController.offset;
      if (current >= maxScroll - 1) {
        _scrollController.jumpTo(0);
      } else {
        _scrollController.jumpTo(current + 1);
      }
    });
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 760;

    // Double the items for seamless infinite marquee loop
    final infiniteList = [..._reviews, ..._reviews];

    return Padding(
      padding: EdgeInsets.only(top: isMobile ? 44 : 84),
      child: Column(
        children: [
          // Section Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 20 : 48),
            child: Column(
              children: [
                Text(
                  'TESTIMONIALS',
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
                      TextSpan(text: 'What Providers '),
                      TextSpan(
                        text: 'Are Saying',
                        style: TextStyle(color: _primaryBlue),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Real stories from providers who are growing with Taskora.',
                  textAlign: TextAlign.center,
                  style: ReferralFonts.roboto(
                    fontSize: isMobile ? 15 : 17,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF44526E),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isMobile ? 24 : 34),

          // Marquee Carousel Track
          MouseRegion(
            onEnter: (_) => setState(() => _isHovered = true),
            onExit: (_) => setState(() => _isHovered = false),
            child: SizedBox(
              height: isMobile ? 215 : 205,
              child: ListView.builder(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 16 : 48,
                  vertical: 8,
                ),
                itemCount: infiniteList.length,
                itemBuilder: (context, index) {
                  final item = infiniteList[index];
                  return Padding(
                    padding: EdgeInsets.only(right: isMobile ? 14 : 18),
                    child: _TestimonialCard(
                      initial: item.$1,
                      name: item.$2,
                      role: item.$3,
                      quote: item.$4,
                      isMobile: isMobile,
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  final String initial;
  final String name;
  final String role;
  final String quote;
  final bool isMobile;

  const _TestimonialCard({
    required this.initial,
    required this.name,
    required this.role,
    required this.quote,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMobile ? 290 : 350,
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 20,
        isMobile ? 13 : 15,
        isMobile ? 16 : 20,
        isMobile ? 11 : 13,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCEBFC)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF19466E).withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.expand,
        children: [
          // Giant decorative quote mark
          Positioned(
            right: 12,
            top: -24,
            child: Text(
              '“',
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 80,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFEAF2FF),
                height: 1,
              ),
            ),
          ),

          // Card Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User info row
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF063781), Color(0xFF0758CF)],
                      ),
                    ),
                    child: Text(
                      initial,
                      style: ReferralFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        style: ReferralFonts.poppins(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: _darkNavy,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          role,
                          style: ReferralFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0B5FD0),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Star rating
              const Text(
                '★★★★★',
                style: TextStyle(
                  color: Color(0xFFF7B500),
                  fontSize: 13,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 5),

              // Review text
              Text(
                quote,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 13.5 : 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF33425F),
                  height: 1.45,
                ),
              ),
              const Spacer(),

              // Verified provider badge
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.verified_rounded,
                    color: Color(0xFF16A34A),
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Verified provider',
                    style: ReferralFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF16A34A),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
