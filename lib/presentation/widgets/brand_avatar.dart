import 'package:flutter/material.dart';

import '../../core/branding/brand_catalog.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/bank_account.dart';
import '../../domain/models/transaction_entry.dart';
import 'category_icon.dart';

class MerchantBrandAvatar extends StatelessWidget {
  const MerchantBrandAvatar({
    required this.merchant,
    required this.category,
    super.key,
    this.size = 46,
  });

  final String merchant;
  final TransactionCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = BrandCatalog.merchantFor(merchant);
    if (brand == null) return CategoryIcon(category: category, size: size);
    return _BrandBox(
      size: size,
      color: brand.color,
      foreground: brand.foreground,
      semanticLabel: brand.name,
      child: _AssetOrFallback(
        assetPath: brand.assetPath,
        size: size,
        fallback: _MerchantMark(profile: brand, size: size),
      ),
    );
  }
}

class BankBrandAvatar extends StatelessWidget {
  const BankBrandAvatar({required this.account, super.key, this.size = 46});

  final BankAccount account;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = BrandCatalog.bankById(account.bankId);
    if (brand == null) {
      return _BrandBox(
        size: size,
        color: AppColors.inkSoft,
        foreground: Colors.white,
        semanticLabel: account.bankName,
        child: Icon(
          account.kind == AccountKind.cash
              ? Icons.account_balance_wallet_rounded
              : Icons.account_balance_rounded,
          color: Colors.white,
          size: size * .48,
        ),
      );
    }
    return _BrandBox(
      size: size,
      color: brand.color,
      foreground: brand.foreground,
      semanticLabel: brand.name,
      child: _AssetOrFallback(
        assetPath: brand.assetPath,
        size: size,
        fallback: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: EdgeInsets.all(size * .17),
            child: Text(
              brand.shortName,
              style: TextStyle(
                color: brand.foreground,
                fontSize: size * .28,
                fontWeight: FontWeight.w900,
                letterSpacing: -.3,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AssetOrFallback extends StatelessWidget {
  const _AssetOrFallback({
    required this.assetPath,
    required this.size,
    required this.fallback,
  });

  final String? assetPath;
  final double size;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final path = assetPath;
    if (path == null) return fallback;
    return Image.asset(
      path,
      width: size,
      height: size,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      cacheHeight: (size * MediaQuery.devicePixelRatioOf(context)).round(),
      fit: BoxFit.cover,
      filterQuality: FilterQuality.low,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

class _BrandBox extends StatelessWidget {
  const _BrandBox({
    required this.size,
    required this.color,
    required this.foreground,
    required this.semanticLabel,
    required this.child,
  });

  final double size;
  final Color color;
  final Color foreground;
  final String semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: '$semanticLabel logo',
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * .32),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .17),
              blurRadius: size * .25,
              offset: Offset(0, size * .08),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}

class _MerchantMark extends StatelessWidget {
  const _MerchantMark({required this.profile, required this.size});

  final MerchantBrandProfile profile;
  final double size;

  @override
  Widget build(BuildContext context) {
    return switch (profile.style) {
      BrandMarkStyle.shell => Icon(
        Icons.wb_sunny_rounded,
        color: profile.foreground,
        size: size * .65,
      ),
      BrandMarkStyle.ooredoo => Wrap(
        alignment: WrapAlignment.center,
        spacing: size * .035,
        runSpacing: size * .035,
        children: List.generate(
          5,
          (_) => Container(
            width: size * .14,
            height: size * .14,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ),
      BrandMarkStyle.omanOil => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * .58,
            height: size * .58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFC928), width: 3),
            ),
          ),
          Text(
            'O',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * .33,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
      BrandMarkStyle.omantel => Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * .60,
            height: size * .60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF74C043), width: 3),
            ),
          ),
          Text(
            'O',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * .32,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
      BrandMarkStyle.text => FittedBox(
        fit: BoxFit.scaleDown,
        child: Padding(
          padding: EdgeInsets.all(size * .12),
          child: Text(
            profile.mark,
            style: TextStyle(
              color: profile.foreground,
              fontSize: size * (profile.mark.length > 2 ? .24 : .42),
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
        ),
      ),
    };
  }
}
