import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';

class AboutMissionSection extends StatelessWidget {
  const AboutMissionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = LayoutUtils.isMobileOrTablet(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? AppDimens.md : 20,
        vertical: mobile ? 14 : 17,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1174),
          child: Container(
            height: mobile ? null : 248,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF1FAFE), Color(0xFFEAF5FE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(36),
            ),
            child: mobile
                ? Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _missionText(mobile),
                        const SizedBox(height: 18),
                        SizedBox(
                          height: 190,
                          width: double.infinity,
                          child: _MissionArtwork(),
                        ),
                      ],
                    ),
                  )
                : Row(
                    children: [
                      SizedBox(
                        width: 430,
                        height: 210,
                        child: _MissionArtwork(),
                      ),
                      Container(
                        width: 2,
                        height: 178,
                        color: const Color(0xFF88BCE9),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 65, right: 66),
                          child: _missionText(mobile),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _missionText(bool mobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'OUR MISSION',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF1172EA),
            fontSize: mobile ? 14 : 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: mobile ? 14 : 8),
        Text(
          'Make Everyday Tasks Easier',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF0D3377),
            fontSize: mobile ? 30 : 38,
            fontWeight: FontWeight.w800,
            height: 1.07,
            letterSpacing: mobile ? -1.2 : -1.6,
          ),
        ),
        SizedBox(height: mobile ? 18 : 15),
        Text(
          'To create a simple, safe and flexible platform where people can find the right help, get tasks done, and earn opportunities in their own time.',
          style: GoogleFonts.montserrat(
            color: const Color(0xFF273758),
            fontSize: mobile ? 16 : 18,
            fontWeight: FontWeight.w500,
            height: mobile ? 1.45 : 1.45,
          ),
        ),
      ],
    );
  }
}

class _MissionArtwork extends StatelessWidget {
  const _MissionArtwork();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned(
          left: 0,
          top: 34,
          width: 300,
          height: 150,
          child: Transform.rotate(
            angle: -3 * 3.141592653589793 / 180,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xD2DBEFFD),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(126),
                  topRight: Radius.circular(116),
                  bottomLeft: Radius.circular(86),
                  bottomRight: Radius.circular(131),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 30,
          top: -20,
          width: 300,
          height: 200,
          child: Image.asset(
            'assets/images/about_page_Target with an arrow in the center.png',
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}

class AboutWhatWeDoSection extends StatelessWidget {
  const AboutWhatWeDoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = LayoutUtils.isMobileOrTablet(context);
    return _TextImageSection(
      eyebrow: 'What We Do',
      title: 'Bringing People\nand Skills Together',
      body:
          'Whether it\'s a one-off task, or long term scheduled task, regular help or a specialist job, Taskora makes it easy to post a task, find the right provider, and get it done.',
      image: 'assets/images/about_us_oage_mobile_view.png',
      imageOnRight: true,
      desktopHeight: 416,
      desktopImageHeight: 416,
      desktopTextFontSize: 44,
      desktopBodyFontSize: 20,
      desktopEyebrowWithRule: true,
      mobile: mobile,
    );
  }
}

class _TextImageSection extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String body;
  final String image;
  final bool imageOnRight;
  final double desktopHeight;
  final double desktopImageHeight;
  final double desktopTextFontSize;
  final double desktopBodyFontSize;
  final bool desktopEyebrowWithRule;
  final bool? mobile;

  const _TextImageSection({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.image,
    required this.imageOnRight,
    required this.desktopHeight,
    required this.desktopImageHeight,
    this.desktopTextFontSize = 22,
    this.desktopBodyFontSize = 11,
    this.desktopEyebrowWithRule = false,
    this.mobile,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = mobile ?? LayoutUtils.isMobileOrTablet(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (desktopEyebrowWithRule && !isMobile)
          Row(
            children: [
              Container(width: 36, height: 2, color: const Color(0xFF2B8ADF)),
              const SizedBox(width: 14),
              _eyebrowText(isMobile),
            ],
          )
        else
          _eyebrowText(isMobile),
        SizedBox(
          height: isMobile
              ? 14
              : desktopEyebrowWithRule
              ? 18
              : 6,
        ),
        Text(
          title,
          style: GoogleFonts.montserrat(
            color: const Color(0xFF0D3377),
            fontSize: isMobile ? 30 : desktopTextFontSize,
            fontWeight: FontWeight.w800,
            height: isMobile ? 1.08 : 1.08,
            letterSpacing: isMobile ? -1.3 : -1.6,
          ),
        ),
        SizedBox(height: isMobile ? 18 : 19),
        Text(
          body,
          style: GoogleFonts.montserrat(
            color: const Color(0xFF273758),
            fontSize: isMobile ? 16 : desktopBodyFontSize,
            fontWeight: FontWeight.w500,
            height: isMobile ? 1.45 : 1.52,
          ),
        ),
      ],
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? AppDimens.md : 20,
        vertical: isMobile ? 14 : 17,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1174),
          child: Container(
            clipBehavior: Clip.antiAlias,
            padding: EdgeInsets.all(isMobile ? 18 : 0),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF1FAFE), Color(0xFFEAF5FE)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(36),
            ),
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      text,
                      const SizedBox(height: 20),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Image.asset(
                          image,
                          height: 240,
                          width: double.infinity,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  )
                : SizedBox(
                    height: desktopHeight,
                    child: Row(
                      children: imageOnRight
                          ? [
                              Expanded(
                                flex: 563,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    42,
                                    52,
                                    20,
                                    45,
                                  ),
                                  child: text,
                                ),
                              ),
                              Expanded(
                                flex: 610,
                                child: _DesktopPhoneArtwork(
                                  image: image,
                                  imageHeight: desktopImageHeight,
                                ),
                              ),
                            ]
                          : [
                              Expanded(child: _desktopImage(image)),
                              Container(
                                width: 2,
                                height: 178,
                                color: const Color(0xFF88BCE9),
                              ),
                              Expanded(child: text),
                            ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _eyebrowText(bool isMobile) {
    return Text(
      eyebrow.toUpperCase(),
      style: GoogleFonts.montserrat(
        color: const Color(0xFF1172EA),
        fontSize: isMobile ? 14 : 17,
        fontWeight: FontWeight.w800,
        letterSpacing: isMobile ? 1.5 : 0,
      ),
    );
  }

  Widget _desktopImage(String asset) {
    return Image.asset(asset, fit: BoxFit.contain);
  }
}

class _DesktopPhoneArtwork extends StatelessWidget {
  final String image;
  final double imageHeight;

  const _DesktopPhoneArtwork({required this.image, required this.imageHeight});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned(
          left: 20,
          top: -55,
          width: 520,
          height: 520,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Color(0x2E5AA9EB)),
              boxShadow: const [
                BoxShadow(color: Color(0x1FC7E2F9), spreadRadius: 42),
                BoxShadow(color: Color(0x19C7E2F9), spreadRadius: 90),
              ],
            ),
          ),
        ),
        Positioned(
          left: 105,
          top: -35,
          width: 355,
          height: 532,
          child: Center(
            child: SizedBox(
              // width: 296,
              // height: 500,
              child: Image.asset(image, fit: BoxFit.fill),
            ),
          ),
        ),
        const Positioned(
          left: 0,
          top: 186,
          child: _FloatingIconCard(
            asset: 'assets/icons/about_float_home.svg',
            angle: -8,
          ),
        ),
        const Positioned(
          left: 470,
          top: 59,
          child: _FloatingIconCard(
            asset: 'assets/icons/about_float_tools.svg',
            angle: 7,
          ),
        ),
        const Positioned(
          left: 451,
          top: 280,
          child: _FloatingIconCard(
            asset: 'assets/icons/about_float_calendar.svg',
            angle: 8,
          ),
        ),
      ],
    );
  }
}

class _FloatingIconCard extends StatelessWidget {
  final String asset;
  final double angle;

  const _FloatingIconCard({required this.asset, required this.angle});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle * 3.141592653589793 / 180,
      child: Container(
        width: 98,
        height: 98,
        decoration: BoxDecoration(
          color: const Color(0xF5FFFFFF),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2E2C5D8E),
              blurRadius: 25,
              offset: Offset(0, 11),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(asset, width: 55, height: 55),
      ),
    );
  }
}
