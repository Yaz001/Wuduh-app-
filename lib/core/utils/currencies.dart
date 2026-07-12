class CurrencyOption {
  const CurrencyOption({
    required this.code,
    required this.name,
    required this.decimals,
    required this.symbol,
  });

  final String code;
  final String name;
  final int decimals;
  final String symbol;
}

const appCurrencies = [
  CurrencyOption(code: 'OMR', name: 'Omani rial', decimals: 3, symbol: 'OMR'),
  CurrencyOption(code: 'AED', name: 'UAE dirham', decimals: 2, symbol: 'د.إ'),
  CurrencyOption(code: 'SAR', name: 'Saudi riyal', decimals: 2, symbol: '﷼'),
  CurrencyOption(code: 'QAR', name: 'Qatari riyal', decimals: 2, symbol: 'ر.ق'),
  CurrencyOption(
    code: 'BHD',
    name: 'Bahraini dinar',
    decimals: 3,
    symbol: 'BD',
  ),
  CurrencyOption(code: 'KWD', name: 'Kuwaiti dinar', decimals: 3, symbol: 'KD'),
  CurrencyOption(code: 'USD', name: 'US dollar', decimals: 2, symbol: r'$'),
  CurrencyOption(code: 'EUR', name: 'Euro', decimals: 2, symbol: '€'),
  CurrencyOption(code: 'GBP', name: 'British pound', decimals: 2, symbol: '£'),
];

int currencyDecimals(String code) {
  for (final option in appCurrencies) {
    if (option.code == code) return option.decimals;
  }
  return 2;
}

CurrencyOption currencyByCode(String code) {
  for (final option in appCurrencies) {
    if (option.code == code) return option;
  }
  return CurrencyOption(code: code, name: code, decimals: 2, symbol: code);
}

String currencyDisplayLabel(String code) {
  final option = currencyByCode(code);
  return '${option.code} · ${option.name}';
}
