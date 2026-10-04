import 'package:flutter/material.dart';

import 'widgets/app_footer.dart';
import 'widgets/categories_section.dart';
import 'widgets/featured_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/how_it_works_section.dart';
import 'widgets/promo_cta_section.dart';
import 'widgets/trending_section.dart';

/// Buyer app landing page: hero/search, categories, featured & trending
/// listings, a how-it-works explainer, a seller promo, and the footer.
///
/// Every section pulls its data through a Riverpod provider backed by
/// `MockCatalogRepository` for now (see `features/catalog/data`), so wiring
/// up the real API later only means swapping that one provider.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.zero,
          children: const [
            HeroSection(),
            CategoriesSection(),
            FeaturedSection(),
            TrendingSection(),
            HowItWorksSection(),
            PromoCtaSection(),
            SizedBox(height: 28),
            AppFooter(),
          ],
        ),
      ),
    );
  }
}
