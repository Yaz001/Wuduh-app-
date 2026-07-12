import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wuduh/core/branding/brand_catalog.dart';
import 'package:wuduh/domain/models/transaction_entry.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('recognizes common Oman services and their categories', () {
    expect(
      BrandCatalog.merchantFor('TM DONE MUSCAT')?.category,
      TransactionCategory.food,
    );
    expect(
      BrandCatalog.merchantFor('THAWANI PAY')?.category,
      TransactionCategory.bills,
    );
    expect(
      BrandCatalog.merchantFor('NAMA WATER SERVICES')?.category,
      TransactionCategory.bills,
    );
    expect(
      BrandCatalog.merchantFor('OMAN OIL MABELLAH')?.category,
      TransactionCategory.transport,
    );
  });

  test('recognizes current CBO-listed bank names', () {
    for (final name in const [
      'Bank Muscat',
      'Bank Dhofar',
      'National Bank of Oman',
      'Oman Arab Bank',
      'Sohar International',
      'Ahli Bank',
      'Bank Nizwa',
      'Alizz Islamic Bank',
      'Oman Housing Bank',
      'Development Bank Oman',
      'Standard Chartered',
      'State Bank of India',
      'Bank of Beirut',
      'First Abu Dhabi Bank',
      'Mashreq Bank',
      'Gulf International Bank',
      'Oman Investment Bank',
      'QNB Oman',
    ]) {
      expect(
        BrandCatalog.bankFor(message: name),
        isNotNull,
        reason: '$name should be recognized',
      );
    }
  });

  test('every configured logo asset is bundled', () async {
    final paths = <String>{
      for (final merchant in BrandCatalog.merchants)
        if (merchant.assetPath != null) merchant.assetPath!,
      for (final bank in BrandCatalog.banks)
        if (bank.assetPath != null) bank.assetPath!,
    };
    for (final path in paths) {
      final data = await rootBundle.load(path);
      expect(data.lengthInBytes, greaterThan(100), reason: path);
    }
  });
}
