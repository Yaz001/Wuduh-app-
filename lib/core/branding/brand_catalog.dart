import 'package:flutter/material.dart';

import '../../domain/models/transaction_entry.dart';

class MerchantBrandProfile {
  const MerchantBrandProfile({
    required this.id,
    required this.name,
    required this.mark,
    required this.color,
    required this.aliases,
    required this.category,
    this.foreground = Colors.white,
    this.style = BrandMarkStyle.text,
    this.assetPath,
  });

  final String id;
  final String name;
  final String mark;
  final Color color;
  final Color foreground;
  final List<String> aliases;
  final TransactionCategory category;
  final BrandMarkStyle style;
  final String? assetPath;
}

enum BrandMarkStyle { text, shell, ooredoo, omanOil, omantel }

class BankBrandProfile {
  const BankBrandProfile({
    required this.id,
    required this.name,
    required this.shortName,
    required this.color,
    required this.aliases,
    this.foreground = Colors.white,
    this.assetPath,
  });

  final String id;
  final String name;
  final String shortName;
  final Color color;
  final Color foreground;
  final List<String> aliases;
  final String? assetPath;
}

abstract final class BrandCatalog {
  static const merchants = <MerchantBrandProfile>[
    MerchantBrandProfile(
      id: 'talabat',
      name: 'Talabat',
      mark: 't',
      color: Color(0xFFFF5A00),
      assetPath: 'assets/brands/talabat.jpg',
      aliases: ['talabat', 'طلبات'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'tm_done',
      name: 'TM DONE',
      mark: 'TM',
      color: Color(0xFFED1C24),
      assetPath: 'assets/brands/tm_done.jpg',
      aliases: ['tm done', 'tmdone', 'tm taxi'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'oman_oil',
      name: 'Omanoil',
      mark: 'oo',
      color: Color(0xFFB51F2E),
      assetPath: 'assets/brands/oman_oil.jpg',
      aliases: ['omanoil', 'oman oil', 'oomco', 'ahlan'],
      category: TransactionCategory.transport,
      style: BrandMarkStyle.omanOil,
    ),
    MerchantBrandProfile(
      id: 'shell',
      name: 'Shell',
      mark: '',
      color: Color(0xFFFFD500),
      assetPath: 'assets/brands/shell.png',
      foreground: Color(0xFFD71920),
      aliases: ['shell oman', 'shell select', 'shell'],
      category: TransactionCategory.transport,
      style: BrandMarkStyle.shell,
    ),
    MerchantBrandProfile(
      id: 'al_maha',
      name: 'Al Maha',
      mark: 'M',
      color: Color(0xFF007A4D),
      assetPath: 'assets/brands/al_maha.jpg',
      aliases: ['al maha', 'almaha', 'المها'],
      category: TransactionCategory.transport,
    ),
    MerchantBrandProfile(
      id: 'lulu',
      name: 'LuLu Hypermarket',
      mark: 'LuLu',
      color: Color(0xFF008C44),
      assetPath: 'assets/brands/lulu.jpg',
      aliases: ['lulu hyper', 'lulu market', 'lulu', 'اللولو'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'hypermax',
      name: 'HyperMax',
      mark: 'H',
      color: Color(0xFF5A2380),
      assetPath: 'assets/brands/hypermax.jpg',
      aliases: ['hypermax', 'hyper max'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'carrefour',
      name: 'Carrefour',
      mark: 'C',
      color: Color(0xFF0050AA),
      aliases: ['carrefour', 'كارفور'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'nesto',
      name: 'Nesto',
      mark: 'N',
      color: Color(0xFF1D5D3B),
      assetPath: 'assets/brands/nesto.png',
      aliases: ['nesto'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'spar',
      name: 'SPAR',
      mark: 'S',
      color: Color(0xFF00843D),
      assetPath: 'assets/brands/spar.png',
      aliases: ['spar oman', 'spar'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'sultan_center',
      name: 'The Sultan Center',
      mark: 'TSC',
      color: Color(0xFF0067A0),
      assetPath: 'assets/brands/sultan_center.jpg',
      aliases: ['the sultan center', 'sultan center', 'tsc'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'km_trading',
      name: 'KM Trading',
      mark: 'KM',
      color: Color(0xFFE31D2B),
      aliases: ['km trading', 'k m trading'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'omantel',
      name: 'Omantel',
      mark: 'O',
      color: Color(0xFF124A72),
      assetPath: 'assets/brands/omantel.jpg',
      aliases: ['omantel', 'oman tel', 'عمانتل'],
      category: TransactionCategory.bills,
      style: BrandMarkStyle.omantel,
    ),
    MerchantBrandProfile(
      id: 'ooredoo',
      name: 'Ooredoo',
      mark: '',
      color: Color(0xFFED1C24),
      assetPath: 'assets/brands/ooredoo.jpg',
      aliases: ['ooredoo', 'nawras', 'أوريدو'],
      category: TransactionCategory.bills,
      style: BrandMarkStyle.ooredoo,
    ),
    MerchantBrandProfile(
      id: 'vodafone',
      name: 'Vodafone Oman',
      mark: 'V',
      color: Color(0xFFE60000),
      assetPath: 'assets/brands/vodafone.jpg',
      aliases: ['vodafone oman', 'vodafone'],
      category: TransactionCategory.bills,
    ),
    MerchantBrandProfile(
      id: 'awasr',
      name: 'Awasr',
      mark: 'A',
      color: Color(0xFF6F2C91),
      assetPath: 'assets/brands/awasr.png',
      aliases: ['awasr', 'أواصر'],
      category: TransactionCategory.bills,
    ),
    MerchantBrandProfile(
      id: 'friendi',
      name: 'FRiENDi Mobile',
      mark: 'F',
      color: Color(0xFFF58220),
      assetPath: 'assets/brands/friendi.jpg',
      aliases: ['friendi mobile', 'friendi'],
      category: TransactionCategory.bills,
    ),
    MerchantBrandProfile(
      id: 'renna',
      name: 'Renna Mobile',
      mark: 'R',
      color: Color(0xFFE91E63),
      assetPath: 'assets/brands/renna.jpg',
      aliases: ['renna mobile', 'renna'],
      category: TransactionCategory.bills,
    ),
    MerchantBrandProfile(
      id: 'starbucks',
      name: 'Starbucks',
      mark: '★',
      color: Color(0xFF00754A),
      assetPath: 'assets/brands/starbucks.png',
      aliases: ['starbucks', 'ستاربكس'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'costa',
      name: 'Costa Coffee',
      mark: 'C',
      color: Color(0xFF6D1F37),
      assetPath: 'assets/brands/costa.jpg',
      aliases: ['costa coffee', 'costa'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'caribou',
      name: 'Caribou Coffee',
      mark: 'C',
      color: Color(0xFF006B68),
      assetPath: 'assets/brands/caribou.png',
      aliases: ['caribou coffee', 'caribou'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'tim_hortons',
      name: 'Tim Hortons',
      mark: 'Tim',
      color: Color(0xFFC8102E),
      assetPath: 'assets/brands/tim_hortons.jpg',
      aliases: ['tim hortons', 'timhortons'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'dose',
      name: 'Dose Café',
      mark: 'D',
      color: Color(0xFF111111),
      aliases: ['dose cafe', 'dose café', 'dose'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'kaldi',
      name: 'Kaldi 850',
      mark: 'K',
      color: Color(0xFF202020),
      aliases: ['kaldi 850', 'kaldi'],
      category: TransactionCategory.food,
    ),
    MerchantBrandProfile(
      id: 'otaxi',
      name: 'OTaxi',
      mark: 'OT',
      color: Color(0xFFF6C900),
      assetPath: 'assets/brands/otaxi.jpg',
      foreground: Color(0xFF111111),
      aliases: ['otaxi', 'o taxi'],
      category: TransactionCategory.transport,
    ),
    MerchantBrandProfile(
      id: 'mwasalat',
      name: 'Mwasalat',
      mark: 'M',
      color: Color(0xFFD21F2B),
      assetPath: 'assets/brands/mwasalat.jpg',
      aliases: ['mwasalat', 'مواصلات'],
      category: TransactionCategory.transport,
    ),
    MerchantBrandProfile(
      id: 'careem',
      name: 'Careem',
      mark: 'C',
      color: Color(0xFF00B14F),
      assetPath: 'assets/brands/careem.jpg',
      aliases: ['careem', 'كريم'],
      category: TransactionCategory.transport,
    ),
    MerchantBrandProfile(
      id: 'amazon',
      name: 'Amazon',
      mark: 'a',
      color: Color(0xFF131921),
      assetPath: 'assets/brands/amazon.jpg',
      aliases: ['amazon', 'amzn'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'aliexpress',
      name: 'AliExpress',
      mark: 'Ali',
      color: Color(0xFFFF4747),
      assetPath: 'assets/brands/aliexpress.jpg',
      aliases: ['aliexpress', 'ali express'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'shein',
      name: 'SHEIN',
      mark: 'S',
      color: Color(0xFF111111),
      assetPath: 'assets/brands/shein.jpg',
      aliases: ['shein'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'temu',
      name: 'Temu',
      mark: 'T',
      color: Color(0xFFFF4B00),
      assetPath: 'assets/brands/temu.jpg',
      aliases: ['temu'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'ebay',
      name: 'eBay',
      mark: 'e',
      color: Color(0xFF3665F3),
      assetPath: 'assets/brands/ebay.jpg',
      aliases: ['ebay'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'apple',
      name: 'Apple',
      mark: '●',
      color: Color(0xFF111111),
      assetPath: 'assets/brands/apple.jpg',
      aliases: ['apple com', 'apple.com', 'apple store', 'itunes'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'google',
      name: 'Google',
      mark: 'G',
      color: Color(0xFF4285F4),
      assetPath: 'assets/brands/google.jpg',
      aliases: ['google play', 'google one', 'google'],
      category: TransactionCategory.shopping,
    ),
    MerchantBrandProfile(
      id: 'netflix',
      name: 'Netflix',
      mark: 'N',
      color: Color(0xFFE50914),
      assetPath: 'assets/brands/netflix.jpg',
      aliases: ['netflix'],
      category: TransactionCategory.bills,
    ),
    MerchantBrandProfile(
      id: 'thawani',
      name: 'Thawani Pay',
      mark: 'ث',
      color: Color(0xFF6BB83F),
      assetPath: 'assets/brands/thawani.jpg',
      aliases: ['thawani pay', 'thawani', 'ثواني'],
      category: TransactionCategory.bills,
    ),
    MerchantBrandProfile(
      id: 'nama',
      name: 'Nama Services',
      mark: 'N',
      color: Color(0xFF5B8E3B),
      assetPath: 'assets/brands/nama.jpg',
      aliases: [
        'nama services',
        'nama water',
        'nama electricity',
        'nama supply',
      ],
      category: TransactionCategory.bills,
    ),
  ];

  static const banks = <BankBrandProfile>[
    BankBrandProfile(
      id: 'bank_muscat',
      name: 'Bank Muscat',
      shortName: 'BM',
      color: Color(0xFF7A1238),
      assetPath: 'assets/brands/bank_muscat.jpg',
      aliases: ['bank muscat', 'bankmuscat', 'bmussms', 'bmussms'],
    ),
    BankBrandProfile(
      id: 'bank_dhofar',
      name: 'BankDhofar',
      shortName: 'BD',
      color: Color(0xFF1D4E89),
      assetPath: 'assets/brands/bank_dhofar.jpg',
      aliases: ['bank dhofar', 'bankdhofar', 'bdof'],
    ),
    BankBrandProfile(
      id: 'nbo',
      name: 'National Bank of Oman',
      shortName: 'NBO',
      color: Color(0xFF009A9A),
      assetPath: 'assets/brands/nbo.jpg',
      aliases: ['national bank of oman', 'nbo oman', 'nbo'],
    ),
    BankBrandProfile(
      id: 'oab',
      name: 'Oman Arab Bank',
      shortName: 'OAB',
      color: Color(0xFF124B8B),
      assetPath: 'assets/brands/oab.jpg',
      aliases: ['oman arab bank', 'omanarabbank', 'oab'],
    ),
    BankBrandProfile(
      id: 'sohar',
      name: 'Sohar International',
      shortName: 'SI',
      color: Color(0xFF7A1F67),
      assetPath: 'assets/brands/sohar.jpg',
      aliases: ['sohar international', 'sohar bank', 'sib oman'],
    ),
    BankBrandProfile(
      id: 'ahlibank',
      name: 'Ahlibank',
      shortName: 'AHLI',
      color: Color(0xFF683A82),
      assetPath: 'assets/brands/ahlibank.jpg',
      aliases: ['ahlibank', 'ahli bank oman', 'ahli bank'],
    ),
    BankBrandProfile(
      id: 'bank_nizwa',
      name: 'Bank Nizwa',
      shortName: 'BN',
      color: Color(0xFF7E6A3C),
      assetPath: 'assets/brands/bank_nizwa.jpg',
      aliases: ['bank nizwa', 'banknizwa'],
    ),
    BankBrandProfile(
      id: 'alizz',
      name: 'Alizz Islamic Bank',
      shortName: 'AIB',
      color: Color(0xFF5A3B82),
      assetPath: 'assets/brands/alizz.png',
      aliases: ['alizz islamic bank', 'alizz', 'al izz'],
    ),
    BankBrandProfile(
      id: 'meethaq',
      name: 'Meethaq Islamic Banking',
      shortName: 'M',
      color: Color(0xFF006B54),
      assetPath: 'assets/brands/meethaq.jpg',
      aliases: ['meethaq', 'ميثاق'],
    ),
    BankBrandProfile(
      id: 'muzn',
      name: 'Muzn Islamic Banking',
      shortName: 'MZ',
      color: Color(0xFF0A7080),
      assetPath: 'assets/brands/muzn.jpg',
      aliases: ['muzn', 'مزن'],
    ),
    BankBrandProfile(
      id: 'hsbc',
      name: 'HSBC Oman',
      shortName: 'HSBC',
      color: Color(0xFFDB0011),
      assetPath: 'assets/brands/hsbc.png',
      aliases: ['hsbc oman', 'hsbc'],
    ),
    BankBrandProfile(
      id: 'standard_chartered',
      name: 'Standard Chartered Oman',
      shortName: 'SC',
      color: Color(0xFF0072AA),
      assetPath: 'assets/brands/standard_chartered.png',
      aliases: ['standard chartered', 'scb oman'],
    ),
    BankBrandProfile(
      id: 'qnb',
      name: 'QNB Oman',
      shortName: 'QNB',
      color: Color(0xFF6A1B68),
      assetPath: 'assets/brands/qnb.png',
      aliases: ['qnb oman', 'qnb'],
    ),
    BankBrandProfile(
      id: 'fab',
      name: 'First Abu Dhabi Bank Oman',
      shortName: 'FAB',
      color: Color(0xFF003B5C),
      assetPath: 'assets/brands/fab.png',
      aliases: ['first abu dhabi bank', 'fab oman'],
    ),
    BankBrandProfile(
      id: 'sbi',
      name: 'State Bank of India Oman',
      shortName: 'SBI',
      color: Color(0xFF1D4F91),
      assetPath: 'assets/brands/sbi.png',
      aliases: ['state bank of india', 'sbi oman'],
    ),
    BankBrandProfile(
      id: 'oman_housing_bank',
      name: 'Oman Housing Bank',
      shortName: 'OHB',
      color: Color(0xFF8B6A35),
      assetPath: 'assets/brands/oman_housing_bank.png',
      aliases: ['oman housing bank', 'housing bank oman', 'ohb oman'],
    ),
    BankBrandProfile(
      id: 'development_bank',
      name: 'Development Bank Oman',
      shortName: 'DB',
      color: Color(0xFF0B6B60),
      assetPath: 'assets/brands/development_bank.png',
      aliases: ['development bank oman', 'oman development bank', 'db oman'],
    ),
    BankBrandProfile(
      id: 'bank_melli',
      name: 'Bank Melli Iran',
      shortName: 'BMI',
      color: Color(0xFF007A4D),
      aliases: ['bank melli iran', 'bank melli', 'bmi oman'],
    ),
    BankBrandProfile(
      id: 'bank_saderat',
      name: 'Bank Saderat Iran',
      shortName: 'BSI',
      color: Color(0xFF005A9C),
      aliases: ['bank saderat iran', 'bank saderat', 'bsi oman'],
    ),
    BankBrandProfile(
      id: 'bank_of_beirut',
      name: 'Bank of Beirut',
      shortName: 'BoB',
      color: Color(0xFFB51F2E),
      assetPath: 'assets/brands/bank_of_beirut.png',
      aliases: ['bank of beirut', 'beirut bank'],
    ),
    BankBrandProfile(
      id: 'mashreq',
      name: 'Mashreq Bank Oman',
      shortName: 'M',
      color: Color(0xFFFF6A00),
      assetPath: 'assets/brands/mashreq.png',
      aliases: ['mashreq bank', 'mashreq oman', 'mashreq'],
    ),
    BankBrandProfile(
      id: 'gib',
      name: 'Gulf International Bank',
      shortName: 'GIB',
      color: Color(0xFF004B87),
      assetPath: 'assets/brands/gib.png',
      aliases: ['gulf international bank', 'gib oman'],
    ),
    BankBrandProfile(
      id: 'oib',
      name: 'Oman Investment Bank',
      shortName: 'OIB',
      color: Color(0xFF213A63),
      assetPath: 'assets/brands/oib.png',
      aliases: ['oman investment bank', 'oib oman'],
    ),
  ];

  static MerchantBrandProfile? merchantFor(String value) {
    final normalized = _normalize(value);
    MerchantBrandProfile? best;
    var bestLength = 0;
    for (final profile in merchants) {
      for (final alias in profile.aliases) {
        final needle = _normalize(alias);
        if (_containsPhrase(normalized, needle) && needle.length > bestLength) {
          best = profile;
          bestLength = needle.length;
        }
      }
    }
    return best;
  }

  static BankBrandProfile? bankFor({required String message, String? sender}) {
    final senderValue = _normalize(sender ?? '');
    final messageValue = _normalize(message);
    BankBrandProfile? best;
    var bestScore = 0;
    for (final bank in banks) {
      for (final alias in bank.aliases) {
        final needle = _normalize(alias);
        final inSender = _containsPhrase(senderValue, needle);
        final inMessage = _containsPhrase(messageValue, needle);
        final score = inSender
            ? 1000 + needle.length
            : inMessage
            ? needle.length
            : 0;
        if (score > bestScore) {
          best = bank;
          bestScore = score;
        }
      }
    }
    return best;
  }

  static BankBrandProfile? bankById(String? id) {
    if (id == null) return null;
    for (final bank in banks) {
      if (bank.id == id) return bank;
    }
    return null;
  }

  static String _normalize(String value) => value
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06ff]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool _containsPhrase(String value, String phrase) =>
      value == phrase ||
      value.startsWith('$phrase ') ||
      value.endsWith(' $phrase') ||
      value.contains(' $phrase ');
}
