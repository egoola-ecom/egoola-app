import 'package:flutter/material.dart';

import 'info_page_scaffold.dart';

/// Mirrors egoola-web's `/buyer/terms` page content.
class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return InfoPageScaffold(
      title: 'Terms & Conditions',
      children: const [
        InfoHeading('1. Introduction'),
        InfoParagraph('Welcome to Egoola! These Terms of Service govern your use of our website at www.egoola.com, operated by Egoola.'),
        InfoParagraph(
          'Our Privacy Policy also regulates your use of our Services and explains how we collect, protect and '
          'disclose information as a result of your use of our web pages.',
        ),
        InfoParagraph(
          'Your agreement with us includes these terms and our privacy policy. You acknowledge that you have '
          'read and understood the agreements and agree to abide by them.',
        ),
        InfoParagraph(
          'If you do not agree or abide by the agreement you may not use the service, please email us at '
          'info@egoola.com so we can try to find a solution. These Terms apply to all visitors, users and others '
          'who wish to access or use the Services.',
        ),
        InfoHeading('2. Communications'),
        InfoParagraph(
          'By using our Services, you agree to subscribe to marketing or promotional materials and other '
          'information we may send. However, you can opt out of receiving these contacts from us by following '
          'the unsubscribe link or by emailing info@egoola.com.',
        ),
        InfoHeading('3. Purchases'),
        InfoParagraph(
          'If you wish to purchase any of the products or services available through the Service, you may be '
          'asked to provide some information relevant to your purchase, including your Development, Rocket, '
          'Bkash, Stripe, Payoneer, Credit or Debit Card number, your card expiration date, your billing address, '
          'and your shipping information.',
        ),
        InfoParagraph(
          'You represent and warrant that: (i) you have the legal right to use any card(s) or other form of '
          'payment(s) for any purchase; and (ii) the information you provide to us is true, accurate and '
          'complete.',
        ),
        InfoParagraph(
          'We may use third party services to facilitate payments and complete purchases. By submitting your '
          'information, you grant this third party the right to disclose information subject to our privacy '
          'policy.',
        ),
        InfoParagraph(
          'We reserve the right to reject or cancel your order at any time for reasons not limited to the '
          'availability of the product or service, the description or price of the product or service, the '
          'error in your order or other reasons.',
        ),
        InfoHeading('4. Contests, Sweepstakes and Promotions'),
        InfoParagraph(
          'Any contests, sweepstakes or other promotions available through the Services may be governed by '
          'rules that are separate from the Terms of Service. If you participate in any campaigns, please '
          'review our Privacy Policy as well as the applicable rules. If the Terms of Service conflict with '
          'these Terms of Service, the Terms of Promotion will apply.',
        ),
        InfoHeading('5. Refunds'),
        InfoParagraph('We issue refunds for Contracts within 14 days of the original purchase of the Contract.'),
        InfoHeading('6. Content'),
        InfoParagraph(
          'Our Service allows you to post, link, store, share and otherwise make available certain information, '
          'text, graphics, videos, or other material. You are responsible for Content that you post on or '
          'through Service, including its legality, reliability, and appropriateness.',
        ),
        InfoParagraph(
          'By posting Content on or through Service, You represent and warrant that: (i) Content is yours (you '
          'own it) and/or you have the right to use it and the right to grant us the rights and license as '
          'provided in these Terms, and (ii) that the posting of your Content on or through Service does not '
          'violate the privacy rights, publicity rights, copyrights, contract rights or any other rights of any '
          'person or entity. We reserve the right to terminate the account of anyone found to be infringing on '
          'a copyright.',
        ),
        InfoParagraph(
          'You retain any and all of your rights to any Content you submit, post or display on or through '
          'Service and you are responsible for protecting those rights. We take no responsibility and assume no '
          'liability for Content you or any third party posts on or through Service. However, by posting Content '
          'using Service you grant us the right and license to use, modify, publicly perform, publicly display, '
          'reproduce, and distribute such Content on and through Service. You agree that this license includes '
          'the right for us to make your Content available to other users of Service, who may also use your '
          'Content subject to these Terms.',
        ),
        InfoParagraph('Egoola has the right but not the obligation to monitor and edit all Content provided by users.'),
        InfoParagraph(
          'Content found on or through this Service are the property of Egoola or used with permission. You may '
          'not distribute, modify, transmit, reuse, download, repost, copy, or use said Content, whether in '
          'whole or in part, for commercial purposes or for personal gain, without express advance written '
          'permission from us.',
        ),
        InfoHeading('7. Prohibited Uses'),
        InfoParagraph('You may use the Services only for legal purposes and in accordance with the Terms. You agree not to use the Services:'),
        InfoBulletList([
          '7.1 In no way violates any applicable national or international law or regulation.',
          '7.2 Uses any kind of fake information or documents.',
          '7.3 For the purpose of exploiting, harming, or exploiting or harming minors by exposing inappropriate '
              'content or otherwise.',
          '7.4 To send or receive any advertising or promotional material, including any "junk mail", "chain '
              'letter," "spam" or any other similar request.',
          '7.5 Trying to disguise or disguise a company, an employee of the company, another user, or any other '
              'person or entity.',
          '7.6 In any way infringes the rights of others, or in any way illegal, threatening, deceptive, or '
              'harmful, or related to any illegal, deceptive, or harmful purpose or activity.',
          '7.7 Involvement in any other conduct that restricts or hinders the use or enjoyment of the Services, '
              'or which, as determined by us, may cause harm or dissatisfaction to the users of the Company or '
              'Services or may result in liability.',
        ]),
        InfoHeading('8. Analytics'),
        InfoParagraph('We may use third-party Service Providers to monitor and analyze the use of our Service.'),
        InfoHeading('9. No Use By Minors'),
        InfoParagraph(
          'All for the formation of binding agreements in the Terms of Service of Egoola, the service provider / '
          'seller must be at least 18 years of age and of legal age. However, even if the client / buyer is '
          'below 18 years of age, he/she can avail all types of services.',
        ),
        InfoHeading('10. Accounts'),
        InfoParagraph(
          'When you create an account with us, you guarantee that you are over 18 years of age, and that the '
          'information you provide us is always accurate, complete and current. Incorrect, incomplete or '
          'obsolete information may result in immediate termination of your account with the Service.',
        ),
        InfoParagraph(
          'You are responsible for maintaining the privacy of your account and password, including but not '
          'limited to access to your computer and account. You agree to accept responsibility for any and all '
          'activities or actions that take place under your account and password, whether your password is with '
          'our Services or third party services. You must notify us as soon as you become aware of security '
          'breaches or unauthorized use of your account.',
        ),
        InfoParagraph(
          'You may not use the name, information or documents of another person or entity as a username or '
          'which is not legally available for use, a name or trademark which is subject to the rights of any '
          'person or entity other than you, without proper authorization. You may not use an offensive, obscene, '
          'or obscene name as a username.',
        ),
        InfoParagraph('We reserve the right to refuse service, close accounts, remove or edit content or cancel orders at our own discretion.'),
        InfoHeading('11. Intellectual Property'),
        InfoParagraph(
          'Service and its original content (excluding Content provided by users), features and functionality '
          'are and will remain the exclusive property of Egoola and its licensors. Service is protected by '
          'copyright, trademark, and other laws of and foreign countries. Our trademarks may not be used in '
          'connection with any product or service without the prior written consent of Egoola.',
        ),
        InfoHeading('12. Copyright Policy'),
        InfoParagraph(
          'We respect the intellectual property rights of others. It is our policy to respond to any claims '
          'that the content posted on the Service infringes the copyright or other intellectual property '
          'rights of any person or entity.',
        ),
        InfoParagraph(
          'If you own, or endorse, the rights of a copyright holder, and you believe that the copyrighted work '
          'has been copied in a manner that constitutes a copyright infringement, please submit your claim via '
          'email to info@egoola.com, including a detailed description of the alleged infringement under '
          '"Copyright Infringement" and "DMCA Notice and Procedure for Copyright Infringement Claim".',
        ),
        InfoParagraph(
          'You may be liable for damages, including the cost of damages and attorneys’ fees, for '
          'misrepresentation claims regarding the infringement of your copyright and any material obtained '
          'through the Services.',
        ),
        InfoHeading('13. DMCA Notice and Procedure for Copyright Infringement Claims'),
        InfoParagraph(
          'You may submit a notification pursuant to the Digital Millennium Copyright Act (DMCA) by providing '
          'our Copyright Agent with the following information in writing (see 17 U.S.C 512(c)(3) for further '
          'detail):',
        ),
        InfoBulletList([
          '13.1 An electronic or physical signature of the person authorized to act on behalf of the owner of '
              'the copyright’s interest.',
          '13.2 A description of the copyrighted work that you claim has been infringed, including the URL of '
              'the location where the copyrighted work exists or a copy of the copyrighted work.',
          '13.3 Identification of the URL or other specific location on Service where the material that you '
              'claim is infringing is located.',
          '13.4 Your address, telephone number, and email address.',
          '13.5 A statement by you that you have a good faith belief that the disputed use is not authorized by '
              'the copyright owner, its agent, or the law.',
          '13.6 A statement by you, made under penalty of perjury, that the above information in your notice is '
              'accurate and that you are the copyright owner or authorized to act on the copyright owner’s '
              'behalf.',
        ]),
        InfoParagraph('You can contact our Copyright Agent via email at info@egoola.com.'),
        InfoHeading('14. Error Reporting and Feedback'),
        InfoParagraph(
          'You may provide us either directly at info@egoola.com or via third party sites and tools with '
          'information and feedback concerning errors, suggestions for improvements, ideas, problems, '
          'complaints, and other matters related to our Service ("Feedback"). You acknowledge and agree that: '
          '(i) you shall not retain, acquire or assert any intellectual property right or other right, title or '
          'interest in or to the Feedback; (ii) Company may have development ideas similar to the Feedback; '
          '(iii) Feedback does not contain confidential information or proprietary information from you or any '
          'third party; and (iv) Company is not under any obligation of confidentiality with respect to the '
          'Feedback.',
        ),
        InfoHeading('15. Disclaimer of warranty'),
        InfoParagraph(
          'These services are provided by company on an "as is" and "as available" basis. Company makes no '
          'representations or warranties of any kind, express or implied, as to the operation of their '
          'services, or the information, content or materials included therein. You expressly agree that your '
          'use of these services, their content, and any services or items obtained from us is at your sole '
          'risk.',
        ),
        InfoParagraph(
          'Company hereby disclaims all warranties of any kind, whether express or implied, statutory, or '
          'otherwise, including but not limited to any warranties of merchantability, non-infringement, and '
          'fitness for particular purpose.',
        ),
        InfoHeading('16. Liability limitations'),
        InfoParagraph(
          'In addition to the protection provided by law, our liability for any indirect, punitive, special, '
          'incidental or consequential damages is limited to the maximum extent permitted by applicable law. '
          'Some jurisdictions do not allow the exclusion or limitation of certain damages, so the above '
          'limitation may not apply to you.',
        ),
        InfoHeading('17. Termination'),
        InfoParagraph(
          'We may terminate or suspend your account and bar access to Service immediately, without prior notice '
          'or liability, under our sole discretion, for any reason whatsoever and without limitation, including '
          'but not limited to a breach of Terms.',
        ),
        InfoParagraph('If you wish to terminate your account, you may simply discontinue using Service.'),
        InfoParagraph(
          'All provisions of Terms which by their nature should survive termination shall survive termination, '
          'including, without limitation, ownership provisions, warranty disclaimers, indemnity and limitations '
          'of liability.',
        ),
        InfoHeading('18. Governing Law'),
        InfoParagraph(
          'These Terms shall be governed and construed in accordance with the laws of Bangladesh, which '
          'governing law applies to agreement without regard to its conflict of law provisions.',
        ),
        InfoParagraph(
          'Our failure to enforce any right or provision of these Terms will not be considered a waiver of '
          'those rights. If any provision of these Terms is held to be invalid or unenforceable by a court, the '
          'remaining provisions of these Terms will remain in effect.',
        ),
        InfoHeading('19. Changes To Service'),
        InfoParagraph(
          'We reserve the right to withdraw or amend our Service, and any service or material we provide via '
          'Service, in our sole discretion without notice. We will not be liable if for any reason all or any '
          'part of Service is unavailable at any time or for any period.',
        ),
        InfoHeading('20. Amendments To Terms'),
        InfoParagraph('We may amend Terms at any time by posting the amended terms on this site. It is your responsibility to review these Terms periodically.'),
        InfoParagraph(
          'Your continued use of the Platform following the posting of revised Terms means that you accept and '
          'agree to the changes. If you do not agree to the new terms, you are no longer authorized to use '
          'Service.',
        ),
        InfoHeading('21. Waiver And Severability'),
        InfoParagraph(
          'No waiver by Company of any term or condition set forth in Terms shall be deemed a further or '
          'continuing waiver of such term or condition or a waiver of any other term or condition, and any '
          'failure of Company to assert a right or provision under Terms shall not constitute a waiver of such '
          'right or provision.',
        ),
        InfoParagraph(
          'If any provision of Terms is held by a court or other tribunal of competent jurisdiction to be '
          'invalid, illegal or unenforceable for any reason, such provision shall be eliminated or limited to '
          'the minimum extent such that the remaining provisions of Terms will continue in full force and '
          'effect.',
        ),
        InfoHeading('22. Acknowledgement'),
        InfoParagraph('By using service or other services provided by us, you acknowledge that you have read these terms of service and agree to be bound by them.'),
        InfoHeading('23. Contact Us'),
        InfoParagraph('Please send your feedback, comments and requests for technical support by email: info@egoola.com.'),
      ],
    );
  }
}
