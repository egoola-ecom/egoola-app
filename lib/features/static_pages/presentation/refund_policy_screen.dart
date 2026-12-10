import 'package:flutter/material.dart';

import 'info_page_scaffold.dart';

/// Mirrors egoola-web's `/buyer/refund-policy` page content.
class RefundPolicyScreen extends StatelessWidget {
  const RefundPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return InfoPageScaffold(
      title: 'Refund Policy',
      children: const [
        InfoParagraph(
          'Egoola.com tries its best to serve the users. But if under any circumstances, we fail to fulfill our '
          'commitment or to provide the service, we will notify you within 24 hours via phone/text/email. If the '
          'service, that Egoola.com fails to complete, requires any refund, it’ll be done within 7 Days after '
          'our acknowledgement.',
        ),
        InfoHeading('Refund requests will be processed under mentioned situation:'),
        InfoBulletList([
          'Unable to serve with any service.',
          'Seller cancel any service from a paid order.',
          'Buyer cancels a paid order before it has been accept by seller.',
        ]),
        InfoParagraph(
          'For all the above three scenarios, the refund amount will be sent to Egoola.com Balance of the '
          'customer. And the balance can only be used to purchase at Egoola.com. Upon customer’s request, '
          'Egoola.com will transfer the refund amount to the user’s original payment source within 7 days. '
          'Refund is only allowed for customers who have paid via bKash or card or other electronic method. For '
          'the orders that are paid via Cash, refund is only to be given through Egoola.com Credits.',
        ),
      ],
    );
  }
}
