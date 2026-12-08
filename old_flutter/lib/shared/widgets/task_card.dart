import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

class TaskCard extends StatefulWidget {
  final String category;
  final String budget;
  final String title;
  final String description;
  final String location;
  final String timeAgo;
  final VoidCallback? onTap;
  final bool useRecentServicesStyle;

  const TaskCard({
    super.key,
    required this.category,
    required this.budget,
    required this.title,
    required this.description,
    required this.location,
    required this.timeAgo,
    this.onTap,
    this.useRecentServicesStyle = false,
  });

  @override
  State<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends State<TaskCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isRecent = widget.useRecentServicesStyle;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0.0, _isHovered ? -3.0 : 0.0, 0.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isRecent ? 16 : AppDimens.radiusLg),
          border: Border.all(
            color: _isHovered
                ? const Color(0xFF0874F8)
                : const Color(0xFFE1ECF9),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF19466E).withValues(alpha: _isHovered ? 0.14 : 0.09),
              blurRadius: _isHovered ? 24 : 18,
              offset: Offset(0, _isHovered ? 12 : 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(isRecent ? 16 : AppDimens.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category badge + budget
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F7FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ReferralFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0874F8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppDimens.sm),
                    Text(
                      widget.budget,
                      style: ReferralFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF07134A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Title
                Text(
                  widget.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.poppins(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF07134A),
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 5),

                // Description
                Text(
                  widget.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ReferralFonts.roboto(
                    fontSize: 12.5,
                    color: const Color(0xFF66728A),
                    height: 1.4,
                  ),
                ),

                if (widget.useRecentServicesStyle)
                  const Spacer()
                else
                  const SizedBox(height: 14),

                // Footer with top border
                Container(
                  padding: const EdgeInsets.only(top: 10),
                  decoration: const BoxDecoration(
                    border: Border(
                      top: BorderSide(color: Color(0xFFEEF3FA), width: 1),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: Color(0xFF7B8AA3),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                widget.location,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: ReferralFonts.roboto(
                                  fontSize: 11,
                                  color: const Color(0xFF7B8AA3),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        flex: 0,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 14,
                              color: Color(0xFF7B8AA3),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.timeAgo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ReferralFonts.roboto(
                                fontSize: 11,
                                color: const Color(0xFF7B8AA3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
