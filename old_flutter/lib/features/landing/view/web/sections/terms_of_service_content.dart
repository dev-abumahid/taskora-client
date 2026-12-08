import 'package:flutter/material.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_dimens.dart';
import 'package:service_marketplace_au_frontend/core/utils/layout_utils.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/section_header.dart';

// ─── Constants ────────────────────────────────────────────────────────────────

const double _maxWidth = AppDimens.landingMaxWidth;
const double _sectionGap = AppDimens.xl2;

class TermsOfServiceContent extends StatelessWidget {
  const TermsOfServiceContent({super.key});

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
                  title: 'Terms of Service',
                  highlightedWord: '',
                  showBackButton: !isMobileOrTablet,
                ),
                const SizedBox(height: AppDimens.xs),
                const Text(
                  'Version 1.0 • Effective Date: 07/07/2026',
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
                  'Welcome to Taskora ("Taskora", the "Platform", "we", "our", or "us").\n\n'
                  'These Terms and Conditions govern your access to and use of the Taskora website, mobile applications, and all related services provided through the Platform.\n\n'
                  'By creating an account, accessing, or using the Platform, you acknowledge that you have read, understood, and agree to be bound by these Terms and Conditions, as well as any policies referenced here in.\n\n'
                  'If you do not agree to these Terms and Conditions, you must not access or use the Platform.',
                ),

                const SizedBox(height: _sectionGap),

                // 2. DEFINITIONS
                _SectionTitle('2. DEFINITIONS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Customer (Seeker) means a user who posts tasks and engages providers through the Platform.\n\n'
                  'Provider means a user who offers and performs services through the Platform.\n\n'
                  'Task means any service request posted on the Platform.\n\n'
                  'Platform Fees means fees charged by Taskora for facilitating services.\n\n'
                  'Escrow Funds means payments held by Taskora or its payment processor pending completion of a task.\n\n'
                  'Content means text, images, videos, reviews, messages, and other material uploaded to the Platform.',
                ),

                const SizedBox(height: _sectionGap),

                // 3. ELIGIBILITY
                _SectionTitle('3. ELIGIBILITY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'To use the Platform, you must:\n'
                  '• Be at least 18 years of age.\n'
                  '• Have the legal capacity and authority to enter binding contracts.\n'
                  '• Provide accurate, current, and complete information when registering and using your account.\n'
                  '• Maintain the confidentiality and security of your account credentials and be responsible for all activities conducted through your account.\n\n'
                  'You must promptly update any information associated with your account to ensure it remains accurate and current.\n\n'
                  'Taskora reserves the right to verify user information and may suspend, restrict, or terminate any account that provides false, misleading, inaccurate, or incomplete information, or otherwise breaches these Terms and Conditions.',
                ),

                const SizedBox(height: _sectionGap),

                // 4. ACCOUNT REGISTRATION
                _SectionTitle('4. ACCOUNT REGISTRATION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Users may register for an account on the Platform in one of the following capacities:\n'
                  '• Customer (Seeker): A user who posts, requests, or purchases services.\n'
                  '• Provider: A user who offers, performs, or delivers services through the Platform.\n\n'
                  'By registering for and maintaining an account, you agree to:\n'
                  '• Provide accurate, current, and complete account information.\n'
                  '• Always keep your account information up to date.\n'
                  '• Maintain the confidentiality and security of your login credentials, including your username and password.\n'
                  '• Notify Taskora immediately of any unauthorized access to, use of, or suspected breach of your account.\n'
                  '• Accept responsibility for all activities, actions, and transactions conducted through your account, whether authorized by you or not.\n\n'
                  'You must not share, transfer, sell, or permit any other person to use your account without our prior written consent.\n\n'
                  'Taskora reserves the right to suspend, restrict, or terminate any account that violates these Terms and Conditions or that we reasonably believe has been compromised, misused, or used for fraudulent or unlawful purposes.',
                ),

                const SizedBox(height: _sectionGap),

                // 5. PLATFORM SERVICES
                _SectionTitle('5. PLATFORM SERVICES'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora provides an online marketplace platform that enables Customers (Seekers) and Providers to connect, communicate, and enter into arrangements for the provision of services.\n\n'
                  'Taskora\'s role is limited to facilitating these connections and transactions through the Platform. Unless expressly stated otherwise, Taskora:\n'
                  '• Is not a provider, contractor, subcontractor, agent, or supplier of any services listed or performed through the Platform.\n'
                  '• Does not employ, engage, supervise, or control Providers.\n'
                  '• Does not guarantee the quality, suitability, safety, legality, reliability, availability, or completion of any services offered by Providers.\n'
                  '• Does not make any representations or warranties regarding the qualifications, licenses, skills, experience, or conduct of any user.\n'
                  '• Is not a party to any agreement, contract, arrangement, or dispute that may arise between a Customer and a Provider.\n\n'
                  'Any service agreement, engagement, or transaction entered into through the Platform is made directly between the Customer and the Provider. The Customer and Provider are solely responsible for negotiating, agreeing upon, and fulfilling the terms of their arrangement, including service scope, pricing, delivery, timelines, warranties, and dispute resolution.\n\n'
                  'Taskora is not responsible for the acts, omissions, conduct, performance, or failure of any Customer or Provider and disclaims all liability arising from interactions or transactions between users to the maximum extent permitted by applicable law.',
                ),

                const SizedBox(height: _sectionGap),

                // 6. TASK POSTING
                _SectionTitle('6. TASK POSTING'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Customers may post tasks and service requests through the Platform provided that such tasks:\n'
                  '• Comply with all applicable laws, regulations, and industry requirements.\n'
                  '• Accurately and truthfully describe the services required.\n'
                  '• Do not contain false, misleading, deceptive, or fraudulent information.\n'
                  '• Do not infringe the rights of any person or entity, including intellectual property, privacy, or contractual rights.\n'
                  '• Are not intended to facilitate unlawful, harmful, dangerous, or prohibited activities.\n\n'
                  'By posting a task, the Customer represents and warrants that the information provided is accurate, complete, and submitted in good faith.\n\n'
                  'Taskora reserves the right, at its sole discretion and without prior notice, to review, reject, edit, suspend, or remove any task listing that:\n'
                  '• Is false, misleading, inaccurate, or deceptive.\n'
                  '• Contains offensive, abusive, discriminatory, defamatory, or inappropriate content.\n'
                  '• Promotes or involves illegal, fraudulent, or prohibited activities.\n'
                  '• Presents a risk to the health, safety, or wellbeing of users or the public.\n'
                  '• Violates these Terms and Conditions or any applicable law.\n'
                  '• May expose Taskora, its users, or third parties to legal, regulatory, reputational, or security risks.\n\n'
                  'Taskora is under no obligation to publish or maintain any task listing on the Platform and may remove content at any time where it reasonably believes such action is necessary to protect users, comply with legal obligations, or maintain the integrity of the Platform.',
                ),

                const SizedBox(height: _sectionGap),

                // 7. PROVIDER OBLIGATIONS
                _SectionTitle('7. PROVIDER OBLIGATIONS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Providers using the Platform agree to:\n'
                  '• Perform all services with reasonable care, skill, diligence, and professionalism.\n'
                  '• Hold and maintain all licences, permits, registrations, certifications, and qualifications required to lawfully provide their services.\n'
                  '• Maintain any insurance coverage required by law or reasonably necessary for the services being provided, including public liability insurance where applicable.\n'
                  '• Ensure that all information contained in their profile, qualifications, experience, and service listings is accurate, current, and not misleading.\n'
                  '• Comply with all applicable laws, regulations, industry standards, and workplace health and safety requirements.\n'
                  '• Deliver services in accordance with the descriptions, specifications, timelines, and commitments agreed with the Customer.\n'
                  '• Conduct themselves in a respectful, lawful, and professional manner when interacting with Customers and other users of the Platform.\n\n'
                  'Providers represent and warrant that they possess the skills, experience, qualifications, and legal authority necessary to perform the services they offer through the Platform.\n\n'
                  'Providers are solely responsible for the services they perform, including the quality, safety, legality, execution, and completion of those services. Taskora does not supervise, direct, control, or endorse the services provided and accepts no responsibility for the acts, omissions, conduct, or performance of any Provider.\n\n'
                  'Providers indemnify and hold Taskora harmless from any claims, losses, damages, liabilities, costs, or expenses arising from their provision of services, breach of these Terms and Conditions, or failure to comply with applicable laws or professional obligations.',
                ),

                const SizedBox(height: _sectionGap),

                // 8. PAYMENTS
                _SectionTitle('8. PAYMENTS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may facilitate and process payments made through the Platform using third-party payment service providers. By using the Platform, Customers and Providers acknowledge and agree that payment processing may be subject to the terms, conditions, and policies of those third-party providers.\n\n'
                  'Customers authorize Taskora, and any payment service providers engaged by Taskora, to:\n'
                  '• Collect and process payments for services booked or purchased through the Platform.\n'
                  '• Hold funds in escrow, trust, or a similar payment-holding arrangement where applicable and permitted by law.\n'
                  '• Deduct applicable Platform fees, service charges, transaction fees, taxes, or other amounts disclosed to users.\n'
                  '• Release, transfer, or refund funds in accordance with these Terms and Conditions, Platform policies, and any applicable dispute resolution procedures.\n\n'
                  'All applicable fees, charges, and payment amounts will be clearly displayed before a Customer confirms and submits payment.\n\n'
                  'Users are responsible for ensuring that their payment details are accurate, valid, and up to date. Failure to provide valid payment information may result in delays, suspension of services, or cancellation of transactions.\n\n'
                  'Taskora is not responsible for delays, errors, failed transactions, or other issues caused by third-party payment providers, financial institutions, banks, or payment networks. However, Taskora will use reasonable efforts to assist users in resolving payment-related issues where practicable.\n\n'
                  'Unless otherwise stated, all payments made through the Platform are final and subject to any refund, cancellation, or dispute resolution policies published by Taskora from time to time.',
                ),

                const SizedBox(height: _sectionGap),

                // 9. PLATFORM FEES
                _SectionTitle('9. PLATFORM FEES'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may charge fees for the use of certain Platform features and services, including but not limited to:\n'
                  '• Service Fees payable for facilitating transactions through the Platform.\n'
                  '• Transaction Fees associated with payments, bookings, or completed services.\n'
                  '• Subscription Fees for access to premium features, memberships, or enhanced account services.\n'
                  '• Advertising and Promotional Fees for featured listings, marketing campaigns, or other promotional opportunities offered through the Platform.\n\n'
                  'All applicable fees, charges, and payment terms will be displayed on the Platform and disclosed to users before they incur any financial obligation, unless otherwise stated.\n\n'
                  'Taskora reserves the right to modify, introduce, remove, or adjust its fees and pricing structure at any time. Any changes to fees will become effective upon publication on the Platform or as otherwise notified to users in accordance with applicable law.\n\n'
                  'By continuing to access or use the Platform after updated fees take effect, you agree to be bound by the revised fee structure.\n\n'
                  'Unless expressly stated otherwise, all fees are non-refundable and are exclusive of applicable taxes, duties, levies, or government charges, which may be added where required by law.',
                ),

                const SizedBox(height: _sectionGap),

                // 10. ESCROW ARRANGEMENTS
                _SectionTitle('10. ESCROW ARRANGEMENTS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Where Taskora offers escrow or payment-holding services, the following terms apply:\n'
                  '• Funds paid by a Customer may be held in escrow, trust, or a similar payment-holding arrangement pending completion of the relevant task or service.\n'
                  '• Escrowed funds will generally be released to the Provider once the task has been completed and approved by the Customer, or otherwise in accordance with the agreed service terms and Platform policies.\n'
                  '• Customers must review completed work within any timeframes specified by Taskora. If no dispute is raised within the applicable review period, Taskora may release the funds to the Provider.\n'
                  '• Taskora may withhold, delay, or suspend the release of funds where a dispute, chargeback, suspected fraud, policy breach, legal claim, or other issue requiring investigation arises.\n'
                  '• Where a dispute is lodged, funds may remain on hold until the dispute has been resolved in accordance with Taskora\'s dispute resolution procedures.\n'
                  '• Refunds, partial refunds, or payment reversals may be issued where permitted under these Terms and Conditions and in accordance with Taskora\'s Refund Policy.\n'
                  '• Taskora reserves the right to take any action reasonably necessary to protect users, comply with legal obligations, or ensure the fair administration of escrow arrangements.\n\n'
                  'To the maximum extent permitted by law, Taskora\'s decisions regarding the holding, release, or refund of escrowed funds made in accordance with its policies shall be final, subject to any rights available under applicable consumer protection laws.',
                ),

                const SizedBox(height: _sectionGap),

                // 11. CANCELLATIONS
                _SectionTitle('11. CANCELLATIONS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Customers may cancel tasks, bookings, or service requests in accordance with Taskora\'s Cancellation Policy and any applicable terms agreed with the Provider.\n\n'
                  'Providers may only cancel a task after acceptance where reasonable circumstances exist, including but not limited to:\n'
                  '• Illness, injury, or other unforeseen personal circumstances.\n'
                  '• Safety concerns or risks associated with the task.\n'
                  '• The Customer providing inaccurate, misleading, or incomplete information regarding the services required.\n'
                  '• Circumstances beyond the Provider\'s reasonable control that prevent the proper completion of the task.\n'
                  '• Any other valid reason determined by Taskora in its reasonable discretion.\n\n'
                  'Where a cancellation occurs, Taskora may determine the treatment of any payments, deposits, escrowed funds, fees, or refunds in accordance with these Terms and Conditions, the Cancellation Policy, and the Refund Policy.\n\n'
                  'Taskora reserves the right to investigate cancellations and may impose penalties, restrictions, temporary suspensions, reduced account visibility, additional fees, or account termination where it determines that a user has engaged in excessive, unreasonable, abusive, or repeated cancellations.\n\n'
                  'Nothing in this clause limits any rights or remedies available to users under applicable consumer protection laws.',
                ),

                const SizedBox(height: _sectionGap),

                // 12. REVIEWS AND RATINGS
                _SectionTitle('12. REVIEWS AND RATINGS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may enable users to submit reviews, ratings, feedback, and comments regarding their experiences with other users and services provided through the Platform.\n\n'
                  'By submitting a review or rating, you agree that it:\n'
                  '• Is based on a genuine, first-hand experience.\n'
                  '• Is honest, accurate, and made in good faith.\n'
                  '• Reflects your personal experience and opinion.\n'
                  '• Complies with these Terms and Conditions and all applicable laws.\n\n'
                  'Reviews, ratings, and feedback must not:\n'
                  '• Contain false, misleading, deceptive, or inaccurate statements.\n'
                  '• Include abusive, threatening, harassing, discriminatory, offensive, or unlawful content.\n'
                  '• Contain defamatory, malicious, or harmful statements about any person or business.\n'
                  '• Violate the privacy, intellectual property, or other rights of any third party.\n'
                  '• Be submitted for fraudulent purposes, including in exchange for payment, incentives, or other benefits unless clearly disclosed where permitted by law.\n\n'
                  'Users are solely responsible for the content of any reviews, ratings, or feedback they submit.\n\n'
                  'Taskora reserves the right, but is not obligated, to monitor, moderate, edit, refuse, or remove any review, rating, or feedback that it reasonably believes:\n'
                  '• Violates these Terms and Conditions.\n'
                  '• Is false, misleading, abusive, defamatory, or otherwise inappropriate.\n'
                  '• Has been manipulated, fabricated, or submitted in bad faith.\n'
                  '• Creates legal, regulatory, reputational, or security risks for users or the Platform.\n\n'
                  'Taskora does not endorse, verify, or guarantee the accuracy of reviews and ratings and is not responsible for the opinions expressed by users through the review system.',
                ),

                const SizedBox(height: _sectionGap),

                // 13. USER CONDUCT
                _SectionTitle('13. USER CONDUCT'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'All users of the Platform must conduct themselves lawfully, honestly, and respectfully. By accessing or using Taskora, you agree that you will not:\n'
                  '• Violate any applicable law, regulation, court order, or legal obligation.\n'
                  '• Harass, threaten, intimidate, abuse, discriminate against, or otherwise harm other users or third parties.\n'
                  '• Engage in fraudulent, deceptive, misleading, or dishonest conduct.\n'
                  '• Upload, transmit, distribute, or introduce any malware, viruses, malicious code, spyware, ransomware, or other harmful software.\n'
                  '• Attempt to circumvent, avoid, or evade Taskora\'s fees, payment systems, or transaction processes, including by encouraging transactions outside the Platform where prohibited.\n'
                  '• Create, operate, or control multiple accounts for fraudulent, misleading, abusive, or deceptive purposes.\n'
                  '• Impersonate another person or entity or falsely represent your identity, qualifications, experience, licences, certifications, or authority.\n'
                  '• Provide false, inaccurate, or misleading information to Taskora or other users.\n'
                  '• Interfere with, disrupt, damage, or compromise the security, functionality, or integrity of the Platform.\n'
                  '• Use the Platform for any unlawful, harmful, prohibited, or unauthorized purpose.\n\n'
                  'Users are solely responsible for their conduct and activities on the Platform.\n\n'
                  'Taskora reserves the right to investigate suspected breaches of this clause and may, at its sole discretion, remove content, suspend or restrict access, cancel transactions, withhold payments, terminate accounts, or take any other action it considers appropriate to protect users, the Platform, or comply with legal obligations.\n\n'
                  'Serious or repeated violations may result in permanent account termination and referral to relevant law enforcement or regulatory authorities where appropriate.',
                ),

                const SizedBox(height: _sectionGap),

                // 14. PROHIBITED ACTIVITIES
                _SectionTitle('14. PROHIBITED ACTIVITIES'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'The Platform must not be used to request, offer, promote, facilitate, or perform any service that is unlawful, harmful, or prohibited by these Terms and Conditions. This includes, but is not limited to:\n'
                  '• Illegal activities or services that violate any applicable law or regulation.\n'
                  '• Drug-related services, including the manufacture, distribution, sale, transportation, or procurement of illegal drugs or controlled substances.\n'
                  '• Fraudulent, deceptive, or unlawful schemes, including scams, identity fraud, financial fraud, or other dishonest conduct.\n'
                  '• Weapons-related services involving illegal firearms, prohibited weapons, ammunition, explosives, or similar items.\n'
                  '• Adult services or any services involving sexually explicit, pornographic, or unlawful adult content.\n'
                  '• Money laundering, terrorism financing, or activities designed to conceal, transfer, or process proceeds of crime.\n'
                  '• Dangerous, unsafe, or high-risk activities that may cause injury, death, property damage, or environmental harm.\n'
                  '• Any activity that infringes intellectual property rights, privacy rights, or other legal rights of any person or entity.\n'
                  '• Any service that Taskora reasonably determines may expose users, third parties, or the Platform to legal, regulatory, reputational, or safety risks.\n\n'
                  'Users are solely responsible for ensuring that any task posted, offered, accepted, or performed through the Platform complies with all applicable laws and these Terms and Conditions.\n\n'
                  'Taskora reserves the right, in its sole discretion and without prior notice, to review, reject, suspend, remove, or report any task, service listing, account, communication, or content that it believes violates this clause. Taskora may also suspend or terminate the accounts of users involved in prohibited activities and cooperate with law enforcement or regulatory authorities where required or permitted by law.\n\n'
                  'Repeated or serious violations may result in immediate account termination, forfeiture of applicable fees, cancellation of transactions, and any other action Taskora considers necessary to protect the Platform and its users.',
                ),

                const SizedBox(height: _sectionGap),

                // 15. VERIFICATION
                _SectionTitle('15. VERIFICATION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may, at its discretion, offer verification services to assist users in making informed decisions when interacting on the Platform. Such verification services may include:\n'
                  '• Identity Verification – verification of a user\'s identity using information or documentation provided by the user.\n'
                  '• Licence Verification – verification of professional licences, registrations, certifications, or permits where relevant to the services offered.\n'
                  '• Insurance Verification – verification that a Provider holds certain insurance policies or coverage documentation.\n\n'
                  'Any verification conducted by Taskora is limited to the information available at the time of verification and should not be relied upon as a guarantee of a user\'s ongoing status, qualifications, or conduct.\n\n'
                  'Verification does not constitute a representation, warranty, endorsement, or guarantee by Taskora regarding:\n'
                  '• The quality of services provided.\n'
                  '• A Provider\'s competence, skill, experience, qualifications, or suitability.\n'
                  '• The reliability, honesty, or conduct of any user.\n'
                  '• The accuracy or completeness of information supplied by a user.\n'
                  '• A user\'s continued compliance with licensing, registration, or insurance requirements.\n\n'
                  'Users acknowledge and agree that they remain solely responsible for conducting their own independent enquiries, assessments, and due diligence before engaging with another user or entering into any service arrangement through the Platform.\n\n'
                  'To the maximum extent permitted by law, Taskora accepts no liability for any loss, damage, claim, or dispute arising from a user\'s reliance on any verification status or verification-related information displayed on the Platform.',
                ),

                const SizedBox(height: _sectionGap),

                // 16. DISPUTES
                _SectionTitle('16. DISPUTES'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Users are encouraged to make reasonable efforts to resolve any disputes directly with one another before seeking assistance through the Platform.\n\n'
                  'If a dispute cannot be resolved between the parties, either the Customer or the Provider may lodge a dispute through Taskora\'s dispute resolution process by providing relevant information and supporting evidence.\n\n'
                  'Where a dispute is lodged:\n'
                  '• Either party may submit documents, communications, photographs, invoices, work records, or other evidence relevant to the dispute.\n'
                  '• Taskora may review the information and evidence provided by the parties.\n'
                  '• Taskora may request additional information or clarification from either party where reasonably necessary.\n'
                  '• Taskora may facilitate communication between the parties in an attempt to achieve a mutually acceptable resolution.\n'
                  '• Taskora may determine how any escrowed or Platform-held funds should be allocated, released, refunded, or otherwise dealt with in accordance with these Terms and Conditions and applicable Platform policies.\n\n'
                  'Users acknowledge that Taskora acts solely as a facilitator of the dispute resolution process and is not a court, tribunal, arbitrator, or provider of legal advice.\n\n'
                  'To the maximum extent permitted by law, Taskora may make determinations regarding Platform-held or escrowed funds based on the information available to it, and such decisions may be final and binding in relation to those funds. Nothing in this clause limits any legal rights, remedies, or dispute resolution options available to users under applicable law.\n\n'
                  'Taskora reserves the right to suspend transactions, delay fund releases, restrict account activity, or take other reasonable measures while a dispute is being investigated and resolved.',
                ),

                const SizedBox(height: _sectionGap),

                // 17. INTELLECTUAL PROPERTY
                _SectionTitle('17. INTELLECTUAL PROPERTY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'All intellectual property rights in and relating to the Platform, including its content, software, source code, designs, layouts, graphics, logos, trademarks, branding, text, images, databases, features, functionality, and other materials, are owned by or licensed to Taskora and are protected by applicable intellectual property and proprietary rights laws.\n\n'
                  'Subject to these Terms and Conditions, Taskora grants users a limited, non-exclusive, non-transferable, revocable licence to access and use the Platform for its intended purpose.\n\n'
                  'Users must not, without the prior written consent of Taskora:\n'
                  '• Copy, reproduce, republish, or duplicate any Platform content or materials.\n'
                  '• Modify, adapt, translate, create derivative works from, or otherwise alter Platform materials.\n'
                  '• Reverse engineer, decompile, disassemble, or attempt to discover the source code, underlying structure, or functionality of the Platform.\n'
                  '• Distribute, sell, licence, lease, transfer, display, publish, or commercially exploit any Platform content or intellectual property.\n'
                  '• Remove, obscure, or alter any copyright, trademark, proprietary, or other legal notices displayed on the Platform.\n'
                  '• Use any Taskora trademarks, logos, branding, or other intellectual property in a manner that may cause confusion or imply endorsement without authorization.\n\n'
                  'Nothing in these Terms and Conditions transfers ownership of any intellectual property rights from Taskora or its licensors to users.\n\n'
                  'Any unauthorized use of the Platform or its intellectual property may result in suspension or termination of access, legal action, and any other remedies available to Taskora under applicable law.\n\n'
                  'For the avoidance of doubt, users retain ownership of content they create or upload to the Platform, but grant Taskora the rights necessary to host, display, reproduce, and use such content for the operation, administration, promotion, and improvement of the Platform in accordance with these Terms and Conditions and the Privacy Policy.',
                ),

                const SizedBox(height: _sectionGap),

                // 18. PRIVACY
                _SectionTitle('18. PRIVACY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora is committed to protecting the privacy and personal information of its users. All collection, use, storage, disclosure, and handling of personal information is governed by the Taskora Privacy Policy, which forms part of these Terms and Conditions.\n\n'
                  'By registering for an account, accessing, or using the Platform, you acknowledge and agree that Taskora may collect, use, store, process, and disclose your personal information in the manner described in the Privacy Policy and as permitted or required by applicable law.\n\n'
                  'Without limiting the Privacy Policy, users consent to Taskora:\n'
                  '• Collecting information provided during registration, verification, transactions, and use of the Platform.\n'
                  '• Using personal information to operate, maintain, improve, and secure the Platform and its services.\n'
                  '• Communicating with users regarding accounts, transactions, support requests, updates, and important notices.\n'
                  '• Sharing information with third-party service providers, payment processors, verification providers, and other parties where reasonably necessary to provide Platform services.\n'
                  '• Using and disclosing information where required or permitted by law, regulation, court order, or government authority.\n\n'
                  'Users are responsible for ensuring that any personal information they provide is accurate, current, and complete.\n\n'
                  'For further information regarding how personal information is collected, used, stored, disclosed, and protected, users should review the Taskora Privacy Policy available on the Platform.',
                ),

                const SizedBox(height: _sectionGap),

                // 19. LIMITATION OF LIABILITY
                _SectionTitle('19. LIMITATION OF LIABILITY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'To the maximum extent permitted by applicable law, Taskora provides the Platform on an “as is” and “as available” basis and makes no representations or warranties regarding the availability, suitability, reliability, quality, or performance of services offered by users through the Platform.\n\n'
                  'Taskora shall not be liable for any loss, damage, claim, cost, expense, or liability arising from or relating to:\n'
                  '• The conduct, actions, omissions, negligence, or misconduct of any Customer, Provider, or other user.\n'
                  '• The quality, safety, legality, suitability, performance, or completion of services provided through the Platform.\n'
                  '• Delays, interruptions, cancellations, service failures, or inability to access or use the Platform.\n'
                  '• Property damage, loss, theft, or destruction arising from or related to services arranged through the Platform.\n'
                  '• Personal injury, death, or harm suffered by any person in connection with services provided through the Platform.\n'
                  '• Loss of profits, loss of revenue, loss of business opportunities, loss of goodwill, loss of data, or business interruption.\n'
                  '• Any indirect, incidental, special, exemplary, punitive, or consequential loss or damage, whether arising in contract, tort (including negligence), statute, or otherwise.\n\n'
                  'To the maximum extent permitted by law, Taskora\'s total aggregate liability arising out of or in connection with the Platform, these Terms and Conditions, or any transaction facilitated through the Platform shall be limited to the total amount of Platform fees actually paid by the affected user to Taskora in connection with the relevant transaction giving rise to the claim.\n\n'
                  'Users acknowledge and agree that Taskora acts solely as an intermediary marketplace facilitating connections between Customers and Providers and is not responsible for the performance of services or the conduct of users.\n\n'
                  'Nothing in these Terms and Conditions excludes, restricts, or modifies any consumer guarantees, statutory rights, remedies, or other protections that cannot be excluded, restricted, or modified under the Competition and Consumer Act 2010 (Cth), including the Australian Consumer Law, or any other applicable legislation. Where liability cannot be excluded, Taskora\'s liability will be limited to the maximum extent permitted by law.',
                ),

                const SizedBox(height: _sectionGap),

                // 20. INDEMNITY
                _SectionTitle('20. INDEMNITY'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'To the maximum extent permitted by law, users agree to indemnify, defend, and hold harmless Taskora, its directors, officers, employees, contractors, agents, affiliates, licensors, and service providers from and against any and all claims, demands, actions, proceedings, liabilities, losses, damages, judgments, penalties, fines, costs, and expenses (including reasonable legal fees and costs) arising out of or relating to:\n'
                  '• Any breach of these Terms and Conditions by the user.\n'
                  '• Any violation of applicable laws, regulations, industry standards, or third-party rights.\n'
                  '• The user\'s conduct, acts, omissions, negligence, misconduct, or misuse of the Platform.\n'
                  '• Any services offered, requested, provided, or performed through the Platform.\n'
                  '• Any dispute between a Customer and a Provider.\n'
                  '• Any false, misleading, inaccurate, or unlawful content, information, or materials submitted by the user.\n'
                  '• Any infringement of intellectual property rights, privacy rights, or other rights of any person or entity by the user.\n\n'
                  'Taskora reserves the right, at its own expense, to assume the exclusive defence and control of any matter otherwise subject to indemnification by a user. In such circumstances, the user agrees to cooperate fully with Taskora in the defence and resolution of the claim.\n\n'
                  'This indemnity survives the suspension, termination, or expiry of a user\'s account and these Terms and Conditions.',
                ),

                const SizedBox(height: _sectionGap),

                // 21. SUSPENSION AND TERMINATION
                _SectionTitle('21. SUSPENSION AND TERMINATION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora reserves the right, at its sole discretion, to suspend, restrict, or terminate a user\'s account, access to the Platform, or use of any Platform services where it reasonably believes that the user has:\n'
                  '• Breached these Terms and Conditions or any related Platform policies.\n'
                  '• Engaged in fraudulent, deceptive, unlawful, or dishonest conduct.\n'
                  '• Compromised, threatened, or attempted to compromise the security, integrity, functionality, or reputation of the Platform.\n'
                  '• Received repeated, substantiated complaints regarding their conduct, services, or use of the Platform.\n'
                  '• Provided false, misleading, inaccurate, or incomplete information.\n'
                  '• Engaged in conduct that may expose Taskora, its users, or third parties to legal, regulatory, financial, reputational, or safety risks.\n\n'
                  'Taskora may also suspend or restrict access to an account while investigating suspected breaches of these Terms, complaints, disputes, security incidents, or unlawful activity.\n\n'
                  'Where permitted by law, Taskora may suspend or terminate an account immediately and without prior notice if it considers such action necessary to:\n'
                  '• Protect the Platform, its systems, data, or users.\n'
                  '• Prevent fraud, abuse, or unauthorized activity.\n'
                  '• Comply with legal or regulatory obligations.\n'
                  '• Mitigate security, operational, or reputational risks.\n\n'
                  'Upon suspension or termination, Taskora may remove or disable access to account content, listings, messages, transactions, or other Platform features. Any rights or obligations that by their nature should survive termination, including provisions relating to payments, disputes, intellectual property, indemnities, liability limitations, and enforcement rights, will remain in effect.\n\n'
                  'Termination of an account does not relieve a user of any outstanding obligations owed to Taskora or other users arising before the date of termination.',
                ),

                const SizedBox(height: _sectionGap),

                // 22. THIRD-PARTY SERVICES
                _SectionTitle('22. THIRD-PARTY SERVICES'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora may integrate with, rely upon, or provide access to services supplied by third-party providers in order to operate and enhance the Platform. Such third-party services may include, but are not limited to:\n'
                  '• Payment gateways and payment processing services\n'
                  '• Mapping, geolocation, and navigation services\n'
                  '• Communication and messaging services\n'
                  '• Identity, licence, and verification services\n'
                  '• Cloud hosting, analytics, security, and technology services\n'
                  '• Other third-party tools or services made available through the Platform from time to time\n\n'
                  'Use of third-party services may be subject to the terms, conditions, privacy policies, and practices of the relevant third-party provider. Users are responsible for reviewing and complying with any applicable third-party terms.\n\n'
                  'Taskora does not own, operate, or control third-party services and does not guarantee:\n'
                  '• The accuracy, reliability, availability, security, or performance of any third-party service.\n'
                  '• The continued availability of integrations with third-party providers.\n'
                  '• The suitability of any third-party service for a user\'s particular needs or circumstances.\n\n'
                  'To the maximum extent permitted by law, Taskora is not responsible or liable for any loss, damage, delay, error, interruption, data loss, security incident, or other issue arising from or relating to the use of, reliance upon, or unavailability of any third-party service, product, website, application, or platform.\n\n'
                  'Taskora reserves the right to add, modify, suspend, replace, or remove third-party integrations or services at any time without liability to users.',
                ),

                const SizedBox(height: _sectionGap),

                // 23. CHANGES TO TERMS
                _SectionTitle('23. CHANGES TO TERMS'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora reserves the right to modify, update, or amend these Terms and Conditions at any time to reflect changes in legal requirements, business practices, Platform features, or operational needs.\n\n'
                  'Where a change is considered material, Taskora will take reasonable steps to notify users by one or more of the following methods:\n'
                  '• Publishing the updated Terms and Conditions on the Platform.\n'
                  '• Providing notice through a user\'s account dashboard.\n'
                  '• Sending notifications by email or other communication methods associated with the user\'s account.\n'
                  '• Displaying notices within the website or mobile application.\n\n'
                  'Unless otherwise stated, any amendments will take effect from the date they are published on the Platform.\n\n'
                  'By continuing to access or use the Platform after updated Terms and Conditions become effective, users acknowledge and agree to be bound by the revised Terms and Conditions.\n\n'
                  'If a user does not agree with any amendment to these Terms and Conditions, they must discontinue use of the Platform and may terminate their account in accordance with the applicable account closure procedures.\n\n'
                  'Taskora encourages users to review these Terms and Conditions periodically to remain informed of any updates or changes.',
                ),

                const SizedBox(height: _sectionGap),

                // 24. GOVERNING LAW
                _SectionTitle('24. GOVERNING LAW'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'These Terms and Conditions are governed by and construed in accordance with the laws of Australia.\n\n'
                  'By accessing or using the Platform, you agree that any dispute, claim, controversy, or legal proceeding arising out of or relating to these Terms and Conditions, the Platform, or any services provided through the Platform shall be governed by the laws of Australia.\n\n'
                  'Subject to any rights and remedies available under applicable law, the parties irrevocably submit to the exclusive jurisdiction of the courts of Australia in respect of any dispute arising out of or in connection with these Terms and Conditions, the Platform, or its use.\n\n'
                  'Each party waives any objection to the jurisdiction, venue, or forum of such courts to the fullest extent permitted by law.',
                ),

                const SizedBox(height: _sectionGap),

                // 25. CONTACT INFORMATION
                _SectionTitle('25. CONTACT INFORMATION'),
                const SizedBox(height: AppDimens.sm),
                _Body(
                  'Taskora\n'
                  'Email: support@taskoraservices.com.au\n'
                  'Website: www.taskoraservices.com.au\n'
                  'Address: Unit 9, 161 Princes Highway, Kogarah, NSW - 2217\n\n'
                  'By using Taskora, you acknowledge that you have read, understood, and agree to these Terms and Conditions.',
                ),

                const SizedBox(height: AppDimens.xl2),
                const Center(
                  child: Text(
                    'END OF TERMS AND CONDITIONS',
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

// ─── Shared helpers ───────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: AppDimens.fontLg,
        fontWeight: FontWeight.bold,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _Body extends StatelessWidget {
  final String text;
  const _Body(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: AppDimens.fontMd,
        color: AppColors.textSecondary,
        height: 1.5,
      ),
    );
  }
}
