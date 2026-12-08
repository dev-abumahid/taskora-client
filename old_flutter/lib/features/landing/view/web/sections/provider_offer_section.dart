import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/features/referral/model/public_referral_programs_model.dart';

const Color _primaryBlue = Color(0xFF0874F8);
const Color _darkNavy = Color(0xFF041256);
const Color _deepNavy = Color(0xFF06144E);

class ProviderOfferSection extends StatelessWidget {
  final PublicReferralProgramsData? programsData;

  const ProviderOfferSection({super.key, this.programsData});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isMobile = screenWidth < 1050;

    final providerProg = programsData?.providerProgram;
    final minAmount = (providerProg != null && providerProg.minimumTaskAmount > 0)
        ? providerProg.minimumTaskAmount
        : 200;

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
            padding: EdgeInsets.all(isMobile ? 22 : 44),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment(-1.0, -1.0),
                end: Alignment(1.0, 1.0),
                colors: [Color(0xFFE8F5FF), Color(0xFFDDEEFF)],
              ),
              border: Border.all(color: const Color(0xFFCFE3F8)),
              borderRadius: BorderRadius.circular(28),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildCopy(context, isMobile: true),
                      const SizedBox(height: 24),
                      _buildForm(minAmount: minAmount),
                      const SizedBox(height: 24),
                      _buildChecklist(isMobile: true),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 4,
                        child: _buildCopy(context, isMobile: false),
                      ),
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 4,
                        child: _buildForm(minAmount: minAmount),
                      ),
                      const SizedBox(width: 36),
                      Expanded(
                        flex: 3,
                        child: _buildChecklist(isMobile: false),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopy(BuildContext context, {required bool isMobile}) {
    return Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        RichText(
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          text: TextSpan(
            style: ReferralFonts.poppins(
              fontSize: isMobile ? 28 : 38,
              fontWeight: FontWeight.w700,
              color: _primaryBlue,
              height: 1.15,
              letterSpacing: -0.5,
            ),
            children: const [
              TextSpan(text: 'Set Your Price &\n'),
              TextSpan(
                text: 'Work Your Way',
                style: TextStyle(color: _darkNavy),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Found a task that fits your skills? Set your price, share your availability, and make an offer. You can also discuss details with the task poster before starting.',
          textAlign: isMobile ? TextAlign.center : TextAlign.left,
          style: ReferralFonts.roboto(
            fontSize: isMobile ? 15 : 16,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF33425F),
            height: 1.55,
          ),
        ),
        const SizedBox(height: 22),
        _BrowseTasksButton(
          onPressed: () => context.push(AppRoutes.browseServices),
        ),
      ],
    );
  }

  Widget _buildForm({required num minAmount}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F19466E),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Make an Offer',
            style: ReferralFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: _deepNavy,
            ),
          ),
          const SizedBox(height: 14),

          // Two-column row: Price + Time
          Row(
            children: [
              Expanded(
                child: _buildFormField(
                  label: 'Your Price (AUD)',
                  value: '\$ $minAmount',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildFormField(
                  label: 'Estimated Time',
                  value: 'Within 2 days',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Message field
          _buildFormField(
            label: 'Message (Optional)',
            value: 'I can complete this on your preferred date.',
          ),
          const SizedBox(height: 16),

          // Submit Offer Button
          Container(
            height: 46,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _primaryBlue,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'Submit Offer',
              style: ReferralFonts.poppins(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: ReferralFonts.roboto(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF405577),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFD9E4F0)),
          ),
          child: Text(
            value,
            style: ReferralFonts.roboto(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF8A9AB0),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChecklist({required bool isMobile}) {
    const items = [
      'Set your own price',
      'Be flexible with timing',
      'Discuss details with the client',
      'Build long-term clients',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: items.map((text) {
        return Padding(
          padding: EdgeInsets.only(bottom: isMobile ? 12 : 16),
          child: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: _primaryBlue,
                size: 26,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text,
                  style: ReferralFonts.poppins(
                    fontSize: isMobile ? 15 : 16,
                    fontWeight: FontWeight.w700,
                    color: _deepNavy,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _BrowseTasksButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _BrowseTasksButton({required this.onPressed});

  @override
  State<_BrowseTasksButton> createState() => _BrowseTasksButtonState();
}

class _BrowseTasksButtonState extends State<_BrowseTasksButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          transform: Matrix4.translationValues(0, _isHovered ? -2 : 0, 0),
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
          decoration: BoxDecoration(
            color: _isHovered ? const Color(0xFF065FCC) : _primaryBlue,
            borderRadius: BorderRadius.circular(999),
            boxShadow: _isHovered
                ? const [
                    BoxShadow(
                      color: Color(0x4D0874F8),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.arrow_forward_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'Browse Tasks',
                style: ReferralFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
