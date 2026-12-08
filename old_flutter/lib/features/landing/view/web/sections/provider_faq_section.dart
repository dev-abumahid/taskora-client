import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);

class ProviderFaqSection extends StatefulWidget {
  const ProviderFaqSection({super.key});

  @override
  State<ProviderFaqSection> createState() => _ProviderFaqSectionState();
}

class _ProviderFaqSectionState extends State<ProviderFaqSection> {
  // First item open by default, matching HTML
  int? _openIndex = 0;

  static const _faqItems = [
    (
      'What type of tasks are available?',
      'Providers can browse a wide range of local services, including home maintenance, cleaning, moving, gardening, creative work and more.',
    ),
    (
      'How do I get paid?',
      'Payments are processed securely through Taskora and released when the task is completed.',
    ),
    (
      'Who will I be working with?',
      'You will connect directly with service seekers who post tasks that fit your skills and service area.',
    ),
    (
      'Is there insurance?',
      'Taskora is built around secure payments, clear task details and a trusted community. Review the applicable protection information before accepting a task.',
    ),
    (
      'Can I get task notifications?',
      'Yes. Set up your profile and preferences to stay informed about tasks that match your services.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 1000;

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
          child: Column(
            children: [
              // Section Header
              Text(
                'FAQ',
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
                    TextSpan(text: 'Frequently '),
                    TextSpan(
                      text: 'Asked Questions',
                      style: TextStyle(color: _primaryBlue),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Find quick answers to common questions about getting started, finding work, payments and more.',
                textAlign: TextAlign.center,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 15 : 17,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF44526E),
                  height: 1.5,
                ),
              ),
              SizedBox(height: isMobile ? 26 : 40),

              // Content Layout (Support card + Accordion)
              isMobile
                  ? Column(
                      children: [
                        // Accordion on top in mobile
                        _buildAccordion(isMobile: true),
                        const SizedBox(height: 24),
                        // Support card below in mobile
                        _SupportCard(isMobile: true),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SupportCard(isMobile: false),
                        const SizedBox(width: 28),
                        Expanded(
                          child: _buildAccordion(isMobile: false),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccordion({required bool isMobile}) {
    return Column(
      children: _faqItems.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isOpen = _openIndex == index;

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _FaqAccordionItem(
            question: item.$1,
            answer: item.$2,
            isOpen: isOpen,
            isMobile: isMobile,
            onToggle: () {
              setState(() {
                _openIndex = isOpen ? null : index;
              });
            },
          ),
        );
      }).toList(),
    );
  }
}

class _FaqAccordionItem extends StatelessWidget {
  final String question;
  final String answer;
  final bool isOpen;
  final bool isMobile;
  final VoidCallback onToggle;

  const _FaqAccordionItem({
    required this.question,
    required this.answer,
    required this.isOpen,
    required this.isMobile,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      decoration: BoxDecoration(
        gradient: isOpen
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF063781), Color(0xFF0758CF)],
              )
            : null,
        color: isOpen ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isOpen ? const Color(0xFF063781) : const Color(0xFFD5E3F5),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1419466E),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header click area
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 24,
                vertical: isMobile ? 14 : 18,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      question,
                      style: ReferralFonts.poppins(
                        fontSize: isMobile ? 15 : 18,
                        fontWeight: FontWeight.w700,
                        color: isOpen ? Colors.white : _darkNavy,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Icon(
                    isOpen
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: isOpen ? const Color(0xFF8CCBFF) : _primaryBlue,
                    size: 26,
                  ),
                ],
              ),
            ),
          ),

          // Answer body
          if (isOpen)
            Padding(
              padding: EdgeInsets.fromLTRB(
                isMobile ? 16 : 24,
                0,
                isMobile ? 16 : 24,
                isMobile ? 16 : 20,
              ),
              child: Text(
                answer,
                style: ReferralFonts.roboto(
                  fontSize: isMobile ? 14 : 16,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFFE3EEFF),
                  height: 1.55,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final bool isMobile;

  const _SupportCard({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isMobile ? double.infinity : 310,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063781), Color(0xFF0758CF)],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x38063781),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        isMobile ? 20 : 22,
        isMobile ? 26 : 30,
        isMobile ? 20 : 22,
        0,
      ),
      child: Column(
        children: [
          Text(
            'Have a Question?',
            textAlign: TextAlign.center,
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 24 : 28,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            "Can't find what you're looking for? Our team is here to help.",
            textAlign: TextAlign.center,
            style: ReferralFonts.roboto(
              fontSize: isMobile ? 15 : 16,
              fontWeight: FontWeight.w400,
              color: const Color(0xFFDCEBFF),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),

          // Contact Support Button
          InkWell(
            onTap: () => context.push('/contact-us'),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(999),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x24000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Color(0xFF0857BD),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Contact Support',
                    style: ReferralFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0857BD),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFF0857BD),
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Support Girl Image
          SizedBox(
            height: isMobile ? 260 : 240,
            width: double.infinity,
            child: Image.asset(
              'assets/images/referral_program_girl.png',
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Colors.transparent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
