import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:service_marketplace_au_frontend/app/app_routes.dart';

class MobileSafetyView extends StatefulWidget {
  const MobileSafetyView({super.key});

  @override
  State<MobileSafetyView> createState() => _MobileSafetyViewState();
}

class _MobileSafetyViewState extends State<MobileSafetyView> {
  bool _isLegalExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Safety',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
        child: Column(
          children: [
            // Insurance Protection
            _SupportListItem(
              title: 'Insurance Protection',
              icon: Icons.verified_user_outlined,
              onTap: () {
                context.push(AppRoutes.insurancePolicy);
              },
            ),

            const SizedBox(height: 12),

            // Legal (Dropdown)
            _ExpandableLegalItem(
              isExpanded: _isLegalExpanded,
              onToggle: () {
                setState(() {
                  _isLegalExpanded = !_isLegalExpanded;
                });
              },
              subItems: [
                _SubMenuItem(
                  title: 'Terms of Service',
                  onTap: () {
                    context.push(AppRoutes.termsOfService);
                  },
                ),
                _SubMenuItem(
                  title: 'Privacy Policies',
                  onTap: () {
                    context.push(AppRoutes.privacyPolicy);
                  },
                ),
                _SubMenuItem(
                  title: 'GST Information',
                  onTap: () {
                    context.push(AppRoutes.gstInformation);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Single List Item Widget
class _SupportListItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _SupportListItem({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            child: Row(
              children: [
                Icon(icon, size: 22, color: Colors.black87),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  size: 16,
                  color: Colors.grey.shade400,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Expandable Legal Dropdown Container
class _ExpandableLegalItem extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggle;
  final List<_SubMenuItem> subItems;

  const _ExpandableLegalItem({
    required this.isExpanded,
    required this.onToggle,
    required this.subItems,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      child: Column(
        children: [
          // Header Row
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onToggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 16.0,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.gavel_outlined,
                      size: 22,
                      color: Colors.black87,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Legal',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    AnimatedRotation(
                      turns: isExpanded ? 0.25 : 0.0, // Rotates arrow down
                      duration: const Duration(milliseconds: 200),
                      child: Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 16,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Sub Items List (Animated Expansion)
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Column(
              children: [
                Divider(height: 1, color: Colors.grey.shade200),
                ...subItems,
              ],
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}

// Sub-item Widget for dropdown list
class _SubMenuItem extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _SubMenuItem({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
          child: Row(
            children: [
              const SizedBox(width: 34),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey.shade800,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
