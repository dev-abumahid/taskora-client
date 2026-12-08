import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../../../app/theme/app_colors.dart';
import '../../../../../../routing/route_names.dart';

class RequestServiceCard extends StatelessWidget {
  const RequestServiceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        image: DecorationImage(
          image: AssetImage('assets/images/hero_secctoin_final_tatu.png'),
          fit: BoxFit.cover,
        ),
      ),
      alignment: .topLeft,
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: .start,
        mainAxisAlignment: .start,
        children: [
          Text(
            'Request a service',
            style: GoogleFonts.inter(
              fontWeight: .w700,
              color: AppColors.textPrimary,
              fontSize: 18,
            ),
          ),
          Text(
            'Get things done \nwith Trusted Locals',
            style: GoogleFonts.inter(
              fontWeight: .w500,
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),

          Spacer(),

          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.primary,
            ),
            padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            child: InkWell(
              onTap: () => context.push(RouteNames.postTask),
              child: Row(
                mainAxisSize: .min,
                crossAxisAlignment: .center,
                mainAxisAlignment: .center,
                children: [
                  Text(
                    'Request for Service',
                    style: GoogleFonts.inter(
                      fontWeight: .w600,
                      color: AppColors.textWhite,
                      fontSize: 14,
                    ),
                  ),

                  SizedBox(width: 10),

                  Icon(Icons.arrow_forward, color: AppColors.textWhite),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
