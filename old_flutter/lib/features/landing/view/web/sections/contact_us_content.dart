import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/network/api_client.dart';
import 'package:service_marketplace_au_frontend/core/network/endpoints.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _infoPanelWidth = 380.0;
const double _infoPanelRadius = AppDimens.radiusXl;
const double _fieldRadius = AppDimens.radiusMd;
const double _socialIconSize = AppDimens.iconLg;

class ContactUsContent extends StatelessWidget {
  const ContactUsContent({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final isMobileOrTablet = LayoutUtils.isMobileOrTablet(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isMobileOrTablet ? AppDimens.md : AppDimens.pageHPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: isMobileOrTablet ? AppDimens.lg : AppDimens.xl2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Title ────────────────────────────────────────
                SectionHeader(
                  alignment: CrossAxisAlignment.start,
                  title: 'Contact Us',
                  showBackButton: !isMobileOrTablet,
                ),
                const SizedBox(height: AppDimens.sm),
                const Text(
                  'Three simple steps to get your task done by a trusted local',
                  style: TextStyle(
                    fontSize: AppDimens.fontMd,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: AppDimens.xl2),

                // ── Card ─────────────────────────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(_infoPanelRadius),
                    border: Border.all(color: AppColors.cardBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(AppDimens.xl),
                  child: Flex(
                    // Use vertical alignment layout profile on mobile, horizontal on desktop
                    direction: isMobileOrTablet
                        ? Axis.vertical
                        : Axis.horizontal,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: isMobileOrTablet
                        ? [
                            // 1. Form layout profiles shift to the top position on mobile viewports
                            _ContactForm(formKey: formKey),
                            const SizedBox(
                              height: AppDimens.xl2,
                            ), // Use vertical spacing profile
                            _InfoPanel(), // Natural full width behavior takes effect without a constraints container
                          ]
                        : [
                            // Standard Desktop Layout Order Configuration
                            SizedBox(
                              width: _infoPanelWidth,
                              child: _InfoPanel(),
                            ),
                            const SizedBox(
                              width: AppDimens.xl2,
                            ), // Use horizontal spacing profile
                            Expanded(child: _ContactForm(formKey: formKey)),
                          ],
                  ),
                ),

                const SizedBox(height: AppDimens.xl4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.xl),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.heroBackgroundFilter, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(_infoPanelRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Contact Information',
            style: TextStyle(
              fontSize: AppDimens.fontXl,
              fontWeight: FontWeight.w700,
              color: AppColors.textWhite,
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          const Text(
            'Get in touch with us to get the best service',
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textWhite,
              height: 1.4,
            ),
          ),

          const SizedBox(height: AppDimens.xl),

          _InfoRow(icon: Icons.phone_outlined, text: '+61426 939 026'),
          const SizedBox(height: AppDimens.md),
          _InfoRow(
            icon: Icons.mail_outline_rounded,
            text: 'contact@taskoraservices.com.au',
          ),

          const SizedBox(height: AppDimens.xl),

          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textWhite,
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: 'Location'),
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.sm),
          _InfoRow(icon: Icons.location_on_outlined, text: 'Australia'),

          const SizedBox(height: AppDimens.xl),

          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontSize: AppDimens.fontMd,
                color: AppColors.textWhite,
                fontWeight: FontWeight.w600,
              ),
              children: [
                TextSpan(text: 'Chat with us'),
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.xs),
          const Text(
            'Speak to our friendly team 24/7',
            style: TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textWhite,
              height: 1.4,
            ),
          ),
          const SizedBox(height: AppDimens.md),
          Row(
            children: const [
              Icon(
                Icons.facebook,
                color: AppColors.textWhite,
                size: _socialIconSize,
              ),
              SizedBox(width: AppDimens.md),
              Icon(
                Icons.mail_outline,
                color: AppColors.textWhite,
                size: _socialIconSize,
              ),
              SizedBox(width: AppDimens.md),
              Icon(
                Icons.chat_bubble_outline,
                color: AppColors.textWhite,
                size: _socialIconSize,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.textWhite, size: AppDimens.iconMd),
        const SizedBox(width: AppDimens.sm),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: AppDimens.fontMd,
              color: AppColors.textWhite,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

// ─── Contact Form ─────────────────────────────────────────────────────────────

class _ContactForm extends StatefulWidget {
  final GlobalKey<FormState> formKey;
  const _ContactForm({required this.formKey});

  @override
  State<_ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<_ContactForm> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _isLoading = false;

  Future<void> _submitForm() async {
    if (!(widget.formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    try {
      await ApiClient.instance.post(
        AppEndpoints.contactUs,
        data: {
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'message': _messageCtrl.text.trim(),
        },
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Message sent successfully! We will get back to you soon.',
          ),
          backgroundColor: Colors.green,
        ),
      );

      _nameCtrl.clear();
      _emailCtrl.clear();
      _messageCtrl.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to send message. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Label(text: 'Your name', required: true),
          const SizedBox(height: AppDimens.sm),
          _Field(
            controller: _nameCtrl,
            hint: 'Andrew',
            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
          ),

          const SizedBox(height: AppDimens.lg),

          _Label(text: 'Email address', required: true),
          const SizedBox(height: AppDimens.sm),
          _Field(
            controller: _emailCtrl,
            hint: 'you@gmail.com',
            keyboardType: TextInputType.emailAddress,
            validator: (v) =>
                v == null || !v.contains('@') ? 'Enter a valid email' : null,
          ),

          const SizedBox(height: AppDimens.lg),

          const _Label(text: 'Your Message'),
          const SizedBox(height: AppDimens.sm),
          _Field(controller: _messageCtrl, hint: '', maxLines: 5),

          const SizedBox(height: AppDimens.xl),

          SizedBox(
            width: double.infinity,
            height: AppDimens.buttonHeight,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _submitForm,
              icon: _isLoading
                  ? const SizedBox(
                      width: AppDimens.iconMd,
                      height: AppDimens.iconMd,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.textWhite,
                      ),
                    )
                  : const Icon(Icons.arrow_forward, size: AppDimens.iconMd),
              iconAlignment: IconAlignment.end,
              label: Text(
                _isLoading ? 'Submitting...' : 'Submit',
                style: const TextStyle(
                  fontSize: AppDimens.fontMd,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(_fieldRadius),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final bool required;
  const _Label({required this.text, this.required = false});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontSize: AppDimens.fontMd,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
        children: [
          TextSpan(text: text),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.error),
            ),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const _Field({
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: AppColors.textHint),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimens.md,
          vertical: AppDimens.md,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_fieldRadius),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
    );
  }
}
