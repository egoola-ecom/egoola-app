import 'package:flutter/material.dart';

import 'info_page_scaffold.dart';

/// Mirrors egoola-web's `/buyer/privacy-policy` page content.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return InfoPageScaffold(
      title: 'Privacy Policy',
      children: const [
        InfoParagraph(
          'Egoola Limited ("EGOOLA.COM") values your privacy. We know that protecting the privacy and '
          'confidentiality of your personal information is important. Please read this privacy policy carefully '
          'to understand how Egoola ltd. uses personal information.',
        ),
        InfoParagraph(
          'We will only collect information where it is necessary for us to do so and if it is relevant to our '
          'dealings with you. We will only keep your information for as long as we are either required to by law '
          'or as is relevant for the purposes for which it was collected.',
        ),
        InfoParagraph(
          'Egoola.com will not be liable under any circumstances for any damages whatsoever, direct or indirect, '
          'resulting from any use of egoola.com or any other third party website linked to egoola.com.',
        ),
        InfoParagraph(
          'So, please read this Privacy Policy carefully and check back periodically as we update it from time '
          'to time. By submitting your personal information to egoola.com and visiting egoola.com, you are '
          'signing your agreement to the terms of this privacy Policy.',
        ),
        InfoHeading('What Information do we collect & why?'),
        InfoBulletList([
          'We collect contact information (for example: phone number, name, address, email address, NID copy '
              '(only Seller) etc) when you register at egoola.com. This information is used to complete your '
              'account or booking any service or provide any service and respond to your inquiries.',
          'You must only submit to us, or our authorized user (Seller), information which is accurate and not '
              'misleading and you must keep it up to date and inform us of any changes. We reserve the right to '
              'request for documentation to verify the information provided by you.',
          'If you provide personal information of any third party to us, we assume that you have obtained the '
              'required consent from the relevant third party to share and transfer his/her personal information '
              'to us.',
          'We collect billing and payment information as needed to process payments for egoola all services. We '
              'do not permanently store your payment information.',
          'We collect, use and store your location history to establish your location, improve your experience '
              'and from time to time to send you information, such as promotional offers, that are most relevant '
              'to your geographic location.',
          'If you are a service provider, we collect your National Identity Card number for verification.',
        ]),
        InfoHeading('Collection of computer Data'),
        InfoParagraph(
          'Egoola.com may use cookies, web beacons, and other similar technologies for storing information to '
          'help provide you with a better, faster, safer and personalized experience when you use the Services '
          'or access the website.',
        ),
        InfoParagraph(
          'When you visit our website, our company servers will automatically record information that your '
          'browser sends whenever you visit a website. This data may include:',
        ),
        InfoBulletList([
          'Your computer’s IP address',
          'Browser type',
          'The pages within egoola.com which you visit',
          'The time spent on those pages, items and information searched for on egoola.com, access times and '
              'data, and other statistics.',
        ]),
        InfoParagraph(
          'This information is collected for analysis and evaluation in order to help us improve our website and '
          'the services and products we provide.',
        ),
        InfoHeading('Security of Your Personal Information'),
        InfoParagraph(
          'Egoola.com maintains personal information in a combination of paper and electronic files. We take '
          'technical, contractual, administrative and physical security measures to protect your personal '
          'information. Not all egoola interactions require that credit card information be provided. If you '
          'provide credit card information to us, we work to help protect the security of your credit card '
          'information by using industry standard secure sockets layer (SSL) encryption technology.',
        ),
        InfoParagraph(
          'Your password is the key to your account. Please use unique numbers, letters and special characters, '
          'and do not share your egoola password to anyone. If you do share your password with others, you will '
          'be responsible for all actions taken in the name of your account and the consequences. If you lose '
          'control of your password, you may lose substantial control over your personal information and other '
          'information submitted to egoola. You could also be subject to legally binding actions taken on your '
          'behalf.',
        ),
        InfoParagraph(
          'Therefore, if your password has been compromised for any reason or if you have grounds to believe '
          'that your password has compromised, you should immediately contact us and change your password. You '
          'are reminded to log out of your account and close the browser when finished using a shared computer.',
        ),
        InfoHeading('How long do we keep personal information?'),
        InfoParagraph(
          'We apply a general rule of keeping personal information only for as long as is required to fulfil '
          'the purpose for which it was collected. However, in some circumstances, we will retain your personal '
          'information for the following purposes:',
        ),
        InfoBulletList([
          'As long as it is necessary and relevant for our operations, e.g. so that we have an accurate record '
              'of your dealings with using the event of any complaints or challenge.',
          'In relation to personal information from closed accounts to comply with applicable laws, prevent '
              'fraud, collect any fees owed, resolve disputes, troubleshoot problems, assist with any '
              'investigation, enforce our Site terms and take other actions as permitted by law.',
        ]),
        InfoHeading('No Spam, Spyware or Virus'),
        InfoParagraph(
          'Spam, spyware or virus is not allowed on egoola. Please set and maintain your communication '
          'preferences so that we send communications to you as you prefer. You are not licensed or otherwise '
          'allowed to add other users to your mailing list (email or physical mail) without their express '
          'consent. You should not send any messages which contain spam, spyware or virus via egoola. If you '
          'would like to report any suspicious messages, please contact us at our email address below.',
        ),
        InfoHeading('User Generated Content'),
        InfoParagraph(
          'We invite you to post content on our website, including your comments, feedback, pictures, and any '
          'other information that you would like to be available on our website. If you post content to our '
          'website, all of the information that you post will be available to all visitors to our website. If '
          'you post your own content on our website or services, your posting may become public and egoola.com '
          'cannot prevent such information from being used in a manner that may violate this Policy, the law, or '
          'your personal privacy.',
        ),
        InfoHeading('Changes to the Privacy Policy'),
        InfoParagraph(
          'Egoola.com shall regularly review the sufficiency of this Privacy Policy. We reserve the right to '
          'modify and change the Privacy policy at any time. Egoola.com encourages you to review this policy '
          'regularly for any changes. Your continued use of this website or continued provision of personal '
          'information to us will be subject to the terms of the then current policy.',
        ),
        InfoParagraph('Any changes to this policy will be published on this Privacy Policy page.'),
        SizedBox(height: 8),
      ],
    );
  }
}
