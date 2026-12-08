import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/features/blog/data/blog_repository.dart';
import 'package:service_marketplace_au_frontend/features/blog/view/blog_widgets.dart';
import 'package:service_marketplace_au_frontend/features/landing/view/web/referral_typography.dart';

class BlogCard extends StatelessWidget {
  final BlogArticle article;
  final VoidCallback? onTap;

  const BlogCard({super.key, required this.article, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE1ECF9)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1419466E),
                blurRadius: 26,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
                child: BlogCover(
                  article.coverImage,
                  height: 200,
                  width: double.infinity,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4EEFC),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        article.category,
                        style: ReferralFonts.poppins(
                          color: const Color(0xFF1B55C9),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      article.metadata,
                      style: ReferralFonts.roboto(
                        color: const Color(0xFF5B677E),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.title,
                      style: ReferralFonts.poppins(
                        color: const Color(0xFF07134A),
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      article.shortDesc,
                      style: ReferralFonts.roboto(
                        color: const Color(0xFF5B677E),
                        fontSize: 15,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Read more',
                          style: ReferralFonts.poppins(
                            color: const Color(0xFF0874F8),
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(
                          Icons.arrow_forward,
                          size: 16,
                          color: Color(0xFF0874F8),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
