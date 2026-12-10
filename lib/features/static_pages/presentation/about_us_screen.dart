import 'package:flutter/material.dart';

import 'info_page_scaffold.dart';

/// Mirrors egoola-web's `/buyer/about-us` page content.
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return InfoPageScaffold(
      title: 'About Us',
      children: const [
        InfoParagraph(
          'Egoola Ltd. is the first Sales & Service Company in the Bangladesh. Egoola Ltd. started its journey on '
          'September 14, 2021 with an in-depth understanding of the needs of job seekers and employers in the '
          'country context and those interested in getting the easiest service and to have a strong impact on '
          'e-business or e-services.',
        ),
        InfoParagraph(
          'Our goal and objective is to improve the quality of service and mainstream business and internet '
          'technology in the society.',
        ),
        InfoParagraph(
          'The goal of our web site is to ensure that a business, service provider and customer using the '
          'Internet can access its maximum benefits in the easiest and fastest time possible. We believe our '
          'services will help people from all walks of life manage their careers and business lives more '
          'efficiently. This site will help service providers and clients and businesses to create opportunities '
          'for everyone to express their own work and talents, help people of all classes to solve all problems '
          'according to their needs and save their time and money. Since its launch, egoola.com has been able to '
          'attract Internet users across the country. The site regularly updates all information, providing '
          'information on service providers and posting online applications. The site has also been able to get '
          'good response from all classes of people and organizations in the country. Egoola.com has been able to '
          'assist those who are interested in online / offline full time or part time business, employment, '
          'services and services.',
        ),
        InfoHeading('Company Management'),
        _Person('Md. Anowar Matubbar', 'Managing Director'),
        _Person('Istiak Mohammad Mim', 'Director, Developer'),
        _Person('Jannat Akter Mukta', 'Chief Executive Officer (CEO)'),
        InfoHeading('Technical Team'),
        _Person('Mehedi Hassan Abid', 'Technology and Product'),
        _Person('Md. Emon', 'Designer'),
        InfoHeading('Sales & Marketing Team'),
        _Person('Md. Abdur Rahman Sojib', 'Marketing & Sales'),
      ],
    );
  }
}

class _Person extends StatelessWidget {
  const _Person(this.name, this.role);

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(role),
        ],
      ),
    );
  }
}
