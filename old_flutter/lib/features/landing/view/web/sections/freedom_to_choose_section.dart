import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/features/auth/view/web/widgets/auth_role_selector.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';
import 'package:service_marketplace_au_frontend/routing/route_names.dart';

class FreedomToChooseSection extends StatelessWidget {
  const FreedomToChooseSection({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = LayoutUtils.isMobileOrTablet(context);

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimens.md : AppDimens.pageHPadding,
        vertical: isMobile ? AppDimens.mdLg : AppDimens.sectionSpacing,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimens.landingMaxWidth,
          ),
          child: Container(
            padding: EdgeInsets.all(isMobile ? AppDimens.mdLg : 65),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(isMobile ? 24 : 34),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF063781), Color(0xFF0758CF)],
              ),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FreedomCopy(isMobile: true),
                      const SizedBox(height: AppDimens.xl2),
                      _FreedomVisual(isMobile: true),
                    ],
                  )
                : SizedBox(
                    height: 450,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Expanded(child: _FreedomCopy(isMobile: false)),
                        const SizedBox(width: 55),
                        Expanded(child: _FreedomVisual(isMobile: false)),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _FreedomCopy extends StatelessWidget {
  final bool isMobile;
  const _FreedomCopy({this.isMobile = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FREEDOM TO CHOOSE',
          style: ReferralFonts.poppins(
            color: Colors.white,
            fontSize: isMobile ? 12 : 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 15),
        RichText(
          text: TextSpan(
            style: ReferralFonts.poppins(
              color: Colors.white,
              fontSize: isMobile ? 28 : 44,
              fontWeight: FontWeight.w700,
              height: 1.05,
              letterSpacing: isMobile ? -1 : -2,
            ),
            children: const [
              TextSpan(text: 'Pick the Work\nThat '),
              TextSpan(
                text: 'Works for You.',
                style: TextStyle(color: Color(0xFF8CCBFF)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Join Taskora as a provider, find local jobs, and grow your income on your own schedule.',
          style: ReferralFonts.roboto(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w400,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 16),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _freedomBenefits,
        ),
        const SizedBox(height: 16),
        Builder(
          builder: (context) => ElevatedButton.icon(
            onPressed: () => context.go(
              RouteNames.register,
              extra: {'initialRole': AuthRole.provider},
            ),
            icon: const Icon(Icons.arrow_forward, size: 22),
            iconAlignment: IconAlignment.end,
            label: const Text('Join as a Provider'),
            style: ElevatedButton.styleFrom(
              foregroundColor: const Color(0xFF0753C3),
              backgroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              minimumSize: const Size(189, 44),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              textStyle: ReferralFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Benefit extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _Benefit({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        children: [
          Container(
            width: 41,
            height: 41,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Center(
              child: Icon(icon, color: const Color(0xFF0874F8), size: 20),
            ),
          ),
          const SizedBox(width: 13),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: ReferralFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: ReferralFonts.roboto(
                    color: const Color(0xFFDCEAFF),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FreedomVisual extends StatelessWidget {
  final bool isMobile;

  const _FreedomVisual({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final image = Container(
      width: double.infinity,
      height: isMobile ? 260 : 450,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        image: const DecorationImage(
          image: AssetImage(
            'assets/images/pic_for_freedom_to_choose_section.png',
          ),
          fit: BoxFit.cover,
        ),
      ),
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          image,
          const SizedBox(height: AppDimens.md),
          const Wrap(
            spacing: AppDimens.md,
            runSpacing: AppDimens.md,
            alignment: WrapAlignment.center,
            children: [_EarningsCard(), _JobRequestCard()],
          ),
        ],
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        image,
        const Positioned(top: 35, right: -24, child: _JobRequestCard()),
        const Positioned(left: -68, bottom: 20, child: _EarningsCard()),
      ],
    );
  }
}

class _JobRequestCard extends StatelessWidget {
  const _JobRequestCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF0874F8),
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Icon(Icons.notifications_none, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Job Request',
                style: ReferralFonts.poppins(
                  color: const Color(0xFF07154F),
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Furniture Assembly',
                style: ReferralFonts.roboto(
                  color: const Color(0xFF647189),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(width: 18),
          const Icon(Icons.chevron_right, color: Color(0xFF07154F)),
        ],
      ),
    );
  }
}

class _EarningsCard extends StatelessWidget {
  const _EarningsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Earnings',
            style: ReferralFonts.roboto(
              color: const Color(0xFF07154F),
              fontSize: 13.33,
            ),
          ),
          Text(
            '\$1,240',
            style: ReferralFonts.poppins(
              color: const Color(0xFF07154F),
              fontSize: 26,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '↑ 20% this month',
            style: ReferralFonts.roboto(
              color: const Color(0xFF2CB84A),
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

const _freedomBenefits = [
  _Benefit(
    icon: Icons.work_outline_rounded,
    title: 'Find Local Jobs',
    description: 'Get tasks from people near you.',
  ),
  _Benefit(
    icon: Icons.schedule_rounded,
    title: 'Work on Your Schedule',
    description: 'Choose the jobs that fit your time.',
  ),
  _Benefit(
    icon: Icons.payments_outlined,
    title: 'Grow Your Income',
    description: 'Build your reputation and get more opportunities.',
  ),
];
