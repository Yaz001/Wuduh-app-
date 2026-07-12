import 'package:flutter/material.dart';

import '../../core/branding/brand_catalog.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/transaction_entry.dart';
import '../widgets/app_card.dart';
import '../widgets/brand_avatar.dart';

class SupportedBrandsScreen extends StatelessWidget {
  const SupportedBrandsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supported brands')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: AppColors.mint.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(19),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.verified_outlined,
                  color: AppColors.mintDark,
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Wuduh recognizes common names and statement aliases, then shows the matching logo entirely offline.',
                    style: TextStyle(fontWeight: FontWeight.w600, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle(
            title: 'Banks in Oman',
            subtitle: 'Licensed banks and common Islamic banking brands',
          ),
          const SizedBox(height: 11),
          _BrandGrid(
            children: [
              for (final bank in BrandCatalog.banks) _BankBrandItem(bank: bank),
            ],
          ),
          const SizedBox(height: 26),
          const _SectionTitle(
            title: 'Fuel & transport',
            subtitle: 'Stations, taxis, buses, and mobility',
          ),
          const SizedBox(height: 11),
          _MerchantGrid(category: TransactionCategory.transport),
          const SizedBox(height: 26),
          const _SectionTitle(
            title: 'Telecom & utilities',
            subtitle: 'Mobile, internet, subscriptions, and bill payments',
          ),
          const SizedBox(height: 11),
          _MerchantGrid(category: TransactionCategory.bills),
          const SizedBox(height: 26),
          const _SectionTitle(
            title: 'Shopping & grocery',
            subtitle: 'Oman retailers and popular online stores',
          ),
          const SizedBox(height: 11),
          _MerchantGrid(category: TransactionCategory.shopping),
          const SizedBox(height: 26),
          const _SectionTitle(
            title: 'Food, delivery & cafés',
            subtitle: 'Popular local and international names',
          ),
          const SizedBox(height: 11),
          _MerchantGrid(category: TransactionCategory.food),
          const SizedBox(height: 25),
          Text(
            'Brand names and logos belong to their respective owners and are shown only to identify the user’s transactions. Coverage grows through local app updates.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _MerchantGrid extends StatelessWidget {
  const _MerchantGrid({required this.category});

  final TransactionCategory category;

  @override
  Widget build(BuildContext context) {
    final brands = BrandCatalog.merchants
        .where((brand) => brand.category == category)
        .where((brand) => brand.id != 'carrefour')
        .toList();
    return _BrandGrid(
      children: [for (final brand in brands) _MerchantBrandItem(brand: brand)],
    );
  }
}

class _BrandGrid extends StatelessWidget {
  const _BrandGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 9,
      crossAxisSpacing: 9,
      childAspectRatio: 2.65,
      children: children,
    );
  }
}

class _MerchantBrandItem extends StatelessWidget {
  const _MerchantBrandItem({required this.brand});

  final MerchantBrandProfile brand;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          MerchantBrandAvatar(
            merchant: brand.name,
            category: brand.category,
            size: 38,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              brand.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _BankBrandItem extends StatelessWidget {
  const _BankBrandItem({required this.bank});

  final BankBrandProfile bank;

  @override
  Widget build(BuildContext context) {
    final account = BankAccount(
      id: bank.id,
      bankId: bank.id,
      bankName: bank.name,
      kind: AccountKind.bankAccount,
    );
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(
        children: [
          BankBrandAvatar(account: account, size: 38),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              bank.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
