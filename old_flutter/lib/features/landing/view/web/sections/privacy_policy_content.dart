import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _sectionGap = AppDimens.xl2;

class PrivacyPolicyContent extends StatelessWidget {
  const PrivacyPolicyContent({super.key});

  @override
  Widget build(BuildContext context) {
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
                // Title
                SectionHeader(
                  alignment: CrossAxisAlignment.start,
                  title: 'Privacy Policy',
                  showBackButton: !isMobileOrTablet,
                ),
                const SizedBox(height: AppDimens.xs),
                const Text(
                  'Version 1.1 • Last Updated: 30/11/2026',
                  style: TextStyle(
                    fontSize: AppDimens.fontSm,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),

                const SizedBox(height: _sectionGap),

                // 1. INTRODUCTION
                _SectionTitle('1. INTRODUCTION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora Pty Ltd ("Taskora", "we", "our", or "us") respects your privacy and is committed to protecting the personal information of users of our Platform.\n\n'
                  'This Privacy Policy explains how we collect, use, store, disclose, and protect personal information when you access or use the Taskora website, mobile applications, and related services (collectively, the "Platform").\n\n'
                  'We are committed to handling personal information in accordance with applicable privacy laws and implementing reasonable measures to safeguard the information entrusted to us.\n\n'
                  'By accessing, registering for, or using the Platform, you acknowledge that you have read, understood, and agree to the collection, use, storage, disclosure, and handling of your personal information as described in this Privacy Policy.\n\n'
                  'If you do not agree with this Privacy Policy, you should discontinue use of the Platform.\n\n'
                  'This Privacy Policy should be read together with our Terms and Conditions and any other policies published on the Platform from time to time.',
                ),

                const SizedBox(height: _sectionGap),

                // 2. ABOUT TASKORA
                _SectionTitle('2. ABOUT TASKORA'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora is an online marketplace platform that connects customers ("Seekers") with independent service providers ("Providers") for the purpose of requesting, offering, and delivering services.\n\n'
                  'Taskora operates solely as a technology platform that facilitates connections, communications, and transactions between users. Taskora does not employ Providers and is not a party to agreements entered into between Seekers and Providers.\n\n'
                  'To operate, maintain, and improve the Platform, Taskora collects, uses, stores, and processes certain personal information relating to its users. This information enables us to:\n'
                  '• Create and manage user accounts.\n'
                  '• Verify user identities and credentials where applicable.\n'
                  '• Facilitate bookings, payments, and transactions.\n'
                  '• Enable communication between Seekers and Providers.\n'
                  '• Provide customer support and dispute resolution services.\n'
                  '• Maintain the security and integrity of the Platform.\n'
                  '• Comply with legal and regulatory obligations.\n'
                  '• Improve the functionality, performance, and user experience of the Platform.\n\n'
                  'The type of information we collect and the way it is handled depends on how users interact with the Platform and the services they access.',
                ),

                const SizedBox(height: _sectionGap),

                // 3. INFORMATION YOU PROVIDE
                _SectionTitle('3. INFORMATION YOU PROVIDE'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'When you register for an account, access, or use the Platform, Taskora may collect personal information and other details that you voluntarily provide to us.\n\n'
                  'Personal Information\n'
                  'We may collect personal information including:\n'
                  '• First name and last name.\n'
                  '• Date of birth.\n'
                  '• Email address.\n'
                  '• Mobile phone number.\n'
                  '• Residential or postal address.\n\n'
                  'Account Information\n'
                  'To create and manage your account, we may collect:\n'
                  '• Username.\n'
                  '• Password (stored in encrypted or securely hashed form).\n'
                  '• Profile photo.\n'
                  '• Account preferences and settings.\n\n'
                  'Provider Information\n'
                  'Where you register as a Provider, we may collect additional information relevant to the services you offer, including:\n'
                  '• Business name.\n'
                  '• Australian Business Number (ABN) or other business identifiers.\n'
                  '• Professional licences and registrations.\n'
                  '• Qualifications and certifications.\n'
                  '• Insurance policies and supporting documentation.\n'
                  '• Portfolio materials, work samples, service descriptions, and experience details.\n\n'
                  'Identity Verification Information\n'
                  'Where identity verification services are used, we may collect and process information such as:\n'
                  '• Driver licence details.\n'
                  '• Passport details.\n'
                  '• Visa or work entitlement information.\n'
                  '• Government-issued identification documents.\n'
                  '• Selfie photographs, facial matching information, or other verification materials where applicable and permitted by law.\n\n'
                  'Identity verification information may be collected directly by Taskora or through approved third-party verification providers acting on our behalf.\n\n'
                  'Payment Information\n'
                  'To facilitate payments and payouts, we may collect:\n'
                  '• Bank account details.\n'
                  '• Payment and payout information.\n'
                  '• Billing information.\n'
                  '• Transaction histories and records relating to Platform activities.\n\n'
                  'For security reasons, Taskora does not store full payment card details. Payment card transactions are processed by approved third-party payment service providers that manage and store payment information in accordance with their own security standards, privacy policies, and applicable legal requirements.\n\n'
                  'Referral Program and Wallet Information\n'
                  'Where you participate in the Taskora Referral Program, Rewards Wallet, cashback, or promotional reward features, we may collect and process additional information including:\n'
                  '• Referral codes, referral links, and records linking referring and referred user accounts.\n'
                  '• Contact information you provide when sending a referral invitation, such as a friend\'s email address and any optional invitation message.\n'
                  '• Rewards wallet balances, pending and available rewards, holding period records, cashback usage, redemption activity, administrative adjustments, and withdrawal or payout requests.\n\n'
                  'If you provide another person\'s email address to send a referral invitation, you confirm that you have an appropriate basis or their permission to share their contact details for that purpose.\n\n'
                  'You are responsible for ensuring that all information provided to Taskora is accurate, complete, and up to date. Providing inaccurate or misleading information may affect your ability to access or use certain Platform features and services.',
                ),

                const SizedBox(height: _sectionGap),

                // 4. INFORMATION COLLECTED AUTOMATICALLY
                _SectionTitle('4. INFORMATION COLLECTED AUTOMATICALLY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'When you access or use the Platform, Taskora may automatically collect certain information about your device, usage of the Platform, and technical interactions. This information helps us operate, secure, maintain, and improve the Platform and user experience.\n\n'
                  'Device Information\n'
                  'We may collect information relating to the device used to access the Platform, including:\n'
                  '• Device type and model.\n'
                  '• Browser type and version.\n'
                  '• Operating system and version.\n'
                  '• Device settings and configurations.\n'
                  '• Mobile network information and device capabilities.\n\n'
                  'Usage Information\n'
                  'We may automatically collect information about how users interact with the Platform, including:\n'
                  '• Login and account activity.\n'
                  '• Pages viewed and content accessed.\n'
                  '• Searches performed within the Platform.\n'
                  '• User preferences and settings.\n'
                  '• Transactions, bookings, and service-related interactions.\n'
                  '• Navigation patterns and usage behaviour.\n\n'
                  'Location Information\n'
                  'We may collect location-related information, including:\n'
                  '• Approximate geographic location derived from IP address or device information.\n'
                  '• Precise GPS or location data where a user has granted permission through their device settings.\n'
                  '• Location information used to facilitate service matching, search results, mapping features, and Platform functionality.\n\n'
                  'Users may manage location permissions through their device settings; however, some Platform features may not function correctly without location access.\n\n'
                  'Technical Information\n'
                  'We may automatically collect technical information relating to your use of the Platform, including:\n'
                  '• Internet Protocol (IP) address.\n'
                  '• Cookie and tracking technology data.\n'
                  '• Device identifiers and advertising identifiers.\n'
                  '• Session information and diagnostic data.\n'
                  '• Error reports, crash logs, and performance analytics.\n'
                  '• Network, connection, and security-related information.\n\n'
                  'This automatically collected information may be combined with other information we hold about a user and may be used for security, fraud prevention, analytics, troubleshooting, service improvement, personalization, and compliance purposes as described in this Privacy Policy.',
                ),

                const SizedBox(height: _sectionGap),

                // 5. HOW WE USE YOUR INFORMATION
                _SectionTitle('5. HOW WE USE YOUR INFORMATION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may collect, use, store, and process personal information for the purposes of operating the Platform, providing services, maintaining security, and complying with legal obligations.\n\n'
                  'Providing Platform Services\n'
                  'We may use personal information to:\n'
                  '• Create, maintain, and manage user accounts.\n'
                  '• Facilitate task postings, service listings, and bookings.\n'
                  '• Match Seekers with suitable Providers.\n'
                  '• Enable communications between users.\n'
                  '• Deliver Platform features and functionality.\n'
                  '• Personalise user experiences and recommendations.\n\n'
                  'Processing Transactions\n'
                  'We may use personal information to:\n'
                  '• Process payments and transactions.\n'
                  '• Facilitate Provider payouts and eligible reward wallet withdrawals.\n'
                  '• Manage refunds, cancellations, cashback redemptions, and chargebacks.\n'
                  '• Maintain transaction and financial records.\n'
                  '• Prevent payment fraud and unauthorized transactions.\n\n'
                  'Referral Program and Rewards\n'
                  'Where you use the Referral Program or Rewards Wallet, we may use personal information to:\n'
                  '• Generate, validate, and track referral codes, links, and invitations.\n'
                  '• Deliver email invitations sent through the Platform on your behalf.\n'
                  '• Determine referral eligibility, calculate registration or referral rewards, manage holding periods, and administer cashback or wallet balances.\n'
                  '• Process eligible reward redemptions, payouts, withdrawals, and administrative wallet adjustments.\n\n'
                  'Verification and Safety\n'
                  'We may use personal information to:\n'
                  '• Verify user identities, licences, qualifications, and insurance details.\n'
                  '• Detect, investigate, and prevent fraud, scams, self-referrals, duplicate or linked accounts, referral program abuse, and unauthorized activity (including through automated risk checks, matching verification signals, and manual review).\n'
                  '• Place holds on, reject, cancel, or reverse rewards or transactions where suspicious, fraudulent, or non-compliant activity is identified.\n'
                  '• Investigate disputes, complaints, and policy breaches.\n'
                  '• Monitor and improve the security, integrity, and reliability of the Platform.\n'
                  '• Protect users, Taskora, and third parties from harm or unlawful activity.\n\n'
                  'Customer Support\n'
                  'We may use personal information to:\n'
                  '• Respond to enquiries and support requests.\n'
                  '• Resolve complaints and disputes.\n'
                  '• Provide technical and account assistance.\n'
                  '• Communicate important service-related information.\n'
                  '• Improve customer service and user experience.\n\n'
                  'Marketing and Communications\n'
                  'We may use personal information to:\n'
                  '• Send service announcements, updates, and newsletters.\n'
                  '• Inform users about new features, products, or services.\n'
                  '• Deliver promotional offers, surveys, and marketing communications.\n'
                  '• Measure the effectiveness of marketing activities and improve engagement.\n\n'
                  'Users may opt out of receiving marketing communications at any time by using the unsubscribe mechanism included in communications or by updating their account preferences. Service-related and legal communications may still be sent where necessary.\n\n'
                  'Legal and Regulatory Compliance\n'
                  'We may use personal information to:\n'
                  '• Comply with applicable laws, regulations, court orders, and government requests.\n'
                  '• Enforce our Terms and Conditions, policies, and contractual rights.\n'
                  '• Establish, exercise, or defend legal claims.\n'
                  '• Conduct audits, risk assessments, and compliance activities.\n'
                  '• Protect the rights, property, safety, and legitimate interests of Taskora, its users, and third parties.\n\n'
                  'Taskora will only use personal information for purposes that are reasonably necessary for the operation of the Platform, permitted by law, or otherwise consented to by the user.',
                ),

                const SizedBox(height: _sectionGap),

                // 6. DISCLOSURE OF INFORMATION
                _SectionTitle('6. DISCLOSURE OF INFORMATION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may disclose personal information to third parties where reasonably necessary to operate the Platform, provide services, meet legal obligations, or protect the rights and safety of users and Taskora.\n\n'
                  'Other Users\n'
                  'To facilitate bookings, communications, and service delivery, limited information may be shared between Customers (Seekers) and Providers, including:\n'
                  '• Name and profile information.\n'
                  '• Service-related details.\n'
                  '• Contact information where necessary to perform services.\n'
                  '• Ratings, reviews, and verification status displayed on the Platform.\n\n'
                  'Where you register or participate through the Referral Program, Taskora may also display limited referral tracking information to the referring user (such as first name, partially masked email address, account role, registration or qualification status, relevant dates, and reward status) to enable referral transparency and reward tracking.\n\n'
                  'If you choose to share your referral link through third-party messaging or social platforms (such as Facebook Messenger), any information handled directly by those external platforms is governed by their respective terms and privacy policies.\n\n'
                  'Taskora will only share information necessary to facilitate transactions, referral tracking, and the provision of services.\n\n'
                  'Service Providers\n'
                  'Taskora may engage trusted third-party service providers to assist in operating and supporting the Platform. These providers may receive access to personal information where necessary to perform services on our behalf, including:\n'
                  '• Payment processing and financial services.\n'
                  '• Identity, licence, and verification services.\n'
                  '• Cloud hosting and data storage services.\n'
                  '• Analytics, reporting, and performance monitoring services.\n'
                  '• Communication, messaging, and customer support services.\n'
                  '• Security, fraud detection, and risk management services.\n\n'
                  'Third-party providers are required to handle personal information in accordance with applicable privacy laws and contractual confidentiality obligations.\n\n'
                  'Legal Authorities and Compliance\n'
                  'Taskora may disclose personal information where disclosure is required, authorised, or reasonably necessary under applicable law, including:\n'
                  '• Compliance with legal obligations.\n'
                  '• Court orders, warrants, subpoenas, or other legal processes.\n'
                  '• Requests from law enforcement agencies, regulators, or government authorities.\n'
                  '• The investigation, prevention, or detection of unlawful, fraudulent, or harmful activities.\n'
                  '• The protection of the rights, property, safety, or security of Taskora, its users, or third parties.\n\n'
                  'Business Transactions\n'
                  'If Taskora undergoes a business transaction, including a merger, acquisition, corporate restructure, investment, business sale, asset transfer, or similar transaction, personal information may be disclosed to advisers, investors, purchasers, or successor entities as part of due diligence and transaction processes.\n\n'
                  'In such circumstances, any recipient of personal information will be required to use and protect that information in a manner substantially consistent with this Privacy Policy and applicable legal requirements.\n\n'
                  'Taskora does not sell personal information to third parties for their independent marketing purposes unless permitted by law or with the user\'s consent.',
                ),

                const SizedBox(height: _sectionGap),

                // 7. PAYMENT PROCESSING
                _SectionTitle('7. PAYMENT PROCESSING'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora facilitates payments through approved third-party payment service providers. These providers are responsible for processing payment transactions, managing payment methods, and maintaining the security of payment information submitted through the Platform.\n\n'
                  'By using the Platform, users acknowledge and agree that payment processing services may be subject to the terms, conditions, privacy policies, and security practices of the relevant payment provider.\n\n'
                  'Taskora may receive and retain certain transaction-related information necessary to facilitate payments, manage payouts, maintain records, prevent fraud, resolve disputes, and comply with legal obligations. This information may include:\n'
                  '• Transaction amounts and dates.\n'
                  '• Payment status information.\n'
                  '• Payout and settlement details.\n'
                  '• Limited payment method information.\n'
                  '• Transaction identifiers and records.\n\n'
                  'For security reasons, Taskora does not store complete payment card numbers, card verification values (CVV), or other sensitive payment card data. Such information is processed and stored directly by approved third-party payment providers in accordance with applicable industry standards and legal requirements.\n\n'
                  'Users acknowledge that third-party payment providers maintain their own privacy policies, security procedures, and data handling practices. Taskora is not responsible for the privacy, security, availability, or performance of any third-party payment service, and users should review the applicable policies of those providers before submitting payment information.',
                ),

                const SizedBox(height: _sectionGap),

                // 8. COOKIES AND TRACKING TECHNOLOGIES
                _SectionTitle('8. COOKIES AND TRACKING TECHNOLOGIES'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora uses cookies, pixels, tags, log files, and similar tracking technologies to enhance the functionality, security, and performance of the Platform.\n\n'
                  'These technologies help us to:\n'
                  '• Improve and personalize the user experience.\n'
                  '• Remember user preferences, settings, and login sessions.\n'
                  '• Analyse Platform usage, traffic patterns, and user behaviour.\n'
                  '• Measure the effectiveness of features, communications, and marketing activities.\n'
                  '• Detect, prevent, and investigate security threats, fraud, and unauthorized access.\n'
                  '• Maintain the functionality, reliability, and performance of the Platform.\n\n'
                  'Cookies may be placed by Taskora or by approved third-party service providers that assist us with analytics, security, advertising, and Platform operations.\n\n'
                  'The information collected through cookies and similar technologies may include:\n'
                  '• IP address.\n'
                  '• Device identifiers.\n'
                  '• Browser type and settings.\n'
                  '• Operating system information.\n'
                  '• Pages visited and actions taken on the Platform.\n'
                  '• Session and usage data.\n\n'
                  'Most web browsers allow users to control, manage, block, or delete cookies through browser settings. Users may choose to disable cookies; however, doing so may affect the availability, functionality, or performance of certain features of the Platform.\n\n'
                  'By continuing to use the Platform, users consent to the use of cookies and similar technologies as described in this Privacy Policy, unless they have disabled such technologies through their browser or device settings where available.',
                ),

                const SizedBox(height: _sectionGap),

                // 9. DATA STORAGE AND SECURITY
                _SectionTitle('9. DATA STORAGE AND SECURITY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora takes the security of personal information seriously and implements reasonable technical, administrative, and organisational measures designed to protect personal information from unauthorized access, loss, misuse, interference, disclosure, alteration, or destruction.\n\n'
                  'Our security measures may include:\n'
                  '• SSL/TLS encryption to protect data transmitted between users and the Platform.\n'
                  '• Encrypted and securely hashed passwords to safeguard account credentials.\n'
                  '• Access controls and authentication measures to restrict access to personal information to authorized personnel only.\n'
                  '• Secure cloud hosting and data storage systems maintained by reputable service providers.\n'
                  '• Security monitoring, logging, auditing, and threat detection systems to identify and respond to potential security incidents.\n'
                  '• Regular security reviews and system maintenance designed to protect Platform infrastructure and user data.\n\n'
                  'While Taskora takes reasonable steps to protect personal information, no method of transmission over the internet, electronic storage system, or security measure can guarantee absolute security. As a result, Taskora cannot guarantee that personal information will be completely secure from unauthorized access, cyberattacks, data breaches, or other security risks.\n\n'
                  'Users are responsible for maintaining the confidentiality and security of their account credentials, including usernames, passwords, and authentication information. Users should:\n'
                  '• Use strong and unique passwords.\n'
                  '• Keep login credentials confidential.\n'
                  '• Log out of shared devices where appropriate.\n'
                  '• Notify Taskora immediately if they become aware of any unauthorized access to, or suspected compromise of, their account.\n\n'
                  'Taskora will take reasonable steps to investigate and respond to security incidents in accordance with applicable legal and regulatory requirements.',
                ),

                const SizedBox(height: _sectionGap),

                // 10. DATA RETENTION
                _SectionTitle('10. DATA RETENTION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora retains personal information only for as long as reasonably necessary to fulfil the purposes for which it was collected, including the operation of the Platform, compliance with legal obligations, and the protection of our legitimate business interests.\n\n'
                  'We may retain personal information for the purposes of:\n'
                  '• Providing and maintaining Platform services.\n'
                  '• Managing user accounts, referrals, and transactions.\n'
                  '• Processing payments, refunds, wallet rewards, cashback redemptions, and payouts.\n'
                  '• Meeting legal, regulatory, taxation, accounting, and compliance obligations.\n'
                  '• Resolving disputes, complaints, and investigations.\n'
                  '• Detecting and preventing fraud, security incidents, and unlawful activity.\n'
                  '• Enforcing our Terms and Conditions, agreements, and policies.\n'
                  '• Exercising or defending legal rights and claims.\n\n'
                  'The length of time information is retained may vary depending on the nature of the information, applicable legal requirements, and operational needs.\n\n'
                  'When personal information is no longer required, Taskora will take reasonable steps to securely delete, destroy, de-identify, or anonymise the information, unless retention is required or permitted by law.\n\n'
                  'Information may continue to be retained after an account has been closed, suspended, or terminated where such retention is necessary to:\n'
                  '• Comply with legal or regulatory obligations.\n'
                  '• Maintain financial, taxation, and audit records.\n'
                  '• Resolve ongoing disputes or investigations.\n'
                  '• Prevent fraud and protect Platform security.\n'
                  '• Enforce agreements and protect the rights, property, or interests of Taskora, its users, or third parties.',
                ),

                const SizedBox(height: _sectionGap),

                // 11. YOUR PRIVACY RIGHTS
                _SectionTitle('11. YOUR PRIVACY RIGHTS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Subject to applicable law, users may request:\n\n'
                  'Access\n'
                  'Access to personal information held by Taskora.\n\n'
                  'Correction\n'
                  'Correction of inaccurate or incomplete information.\n\n'
                  'Deletion\n'
                  'Deletion of certain personal information.\n\n'
                  'Restriction\n'
                  'Restriction of processing in certain circumstances.\n\n'
                  'Marketing Preferences\n'
                  'Opt-out of promotional communications.\n\n'
                  'Requests may be submitted using the contact details below.',
                ),

                const SizedBox(height: _sectionGap),

                // 12. CHILDREN'S PRIVACY
                _SectionTitle('12. CHILDREN\'S PRIVACY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora is intended for individuals aged 18 years or older.\n\n'
                  'We do not knowingly collect personal information from children.\n\n'
                  'If we become aware that information has been collected from a child without appropriate consent, we will take reasonable steps to remove it.',
                ),

                const SizedBox(height: _sectionGap),

                // 13. INTERNATIONAL DATA TRANSFERS
                _SectionTitle('13. INTERNATIONAL DATA TRANSFERS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may use service providers located outside Australia.\n\n'
                  'Where personal information is transferred internationally, Taskora will take reasonable steps to ensure information is protected in accordance with applicable privacy laws.',
                ),

                const SizedBox(height: _sectionGap),

                // 14. THIRD-PARTY LINKS
                _SectionTitle('14. THIRD-PARTY LINKS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'The Platform may contain links to third-party websites, applications, products, services, advertisements, or other external resources that are not owned, operated, or controlled by Taskora.\n\n'
                  'These links are provided for convenience only and do not constitute an endorsement, approval, or recommendation by Taskora of any third-party website, service, or content.\n\n'
                  'Users acknowledge and agree that:\n'
                  '• Access to and use of third-party websites and services is at their own risk.\n'
                  '• Taskora has no control over the content, security, availability, or practices of third-party websites or services.\n'
                  '• Taskora is not responsible for the privacy, data handling, security, or information management practices of any third party.\n'
                  '• Any information provided to third-party websites or services will be governed by the privacy policies and terms of those third parties, not this Privacy Policy.\n\n'
                  'Users are encouraged to carefully review the privacy policies, terms of use, and security practices of any third-party website or service before providing personal information or engaging in any transaction.\n\n'
                  'To the maximum extent permitted by law, Taskora disclaims all liability arising from or relating to a user\'s access to, use of, or reliance on any third-party website, service, content, or resource linked to or accessible through the Platform.',
                ),

                const SizedBox(height: _sectionGap),

                // 15. CHANGES TO THIS PRIVACY POLICY
                _SectionTitle('15. CHANGES TO THIS PRIVACY POLICY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may update this Privacy Policy from time to time.\n\n'
                  'Updated versions will be published on the Platform.\n\n'
                  'Continued use of the Platform after changes are published constitutes acceptance of the revised Privacy Policy.',
                ),

                const SizedBox(height: _sectionGap),

                // 16. CONTACT US
                _SectionTitle('16. CONTACT US'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'For privacy-related enquiries or requests, contact:\n\n'
                  'Privacy Officer\n'
                  'Taskora Pty Ltd\n'
                  'Email: privacy@taskoraservices.com.au\n'
                  'Website: www.taskoraservices.com.au\n'
                  'Address: Unit 9, 161 Princes Highway, Kogarah, NSW 2217',
                ),

                const SizedBox(height: _sectionGap),

                // 17. COMPLAINTS
                _SectionTitle('17. COMPLAINTS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'If you believe Taskora has breached applicable privacy laws, you may submit a complaint using the contact details above.\n\n'
                  'We will investigate complaints and respond within a reasonable timeframe.\n\n'
                  'If you are not satisfied with our response, you may be entitled to lodge a complaint with the Office of the Australian Information Commissioner (OAIC).',
                ),

                const SizedBox(height: AppDimens.xl2),
                const Center(
                  child: Text(
                    'END OF PRIVACY POLICY',
                    style: TextStyle(
                      fontSize: AppDimens.fontSm,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textSecondary,
                      letterSpacing: 1.2,
                    ),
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

Widget _SectionTitle(String text) {
  return Text(
    text,
    style: const TextStyle(
      fontSize: AppDimens.fontLg,
      fontWeight: FontWeight.bold,
      color: AppColors.textPrimary,
    ),
  );
}

Widget _Body(String text) {
  return Text(
    text,
    style: const TextStyle(
      fontSize: AppDimens.fontMd,
      color: AppColors.textSecondary,
      height: 1.5,
    ),
  );
}
