import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:share2_money/app/saved_text.dart';
import 'package:share2_money/app/strings.dart';
import 'package:share2_money/features/common/fields.dart';
import 'package:share2_money/money/categories.dart';
import 'package:share2_money/money/split_bill.dart';
import 'package:share2_money/money/stall.dart';

/// Name → everything in quotes, for each member of a words file.
Map<String, String> wordsIn(String file) {
  final src = File(
    'lib/app/$file',
  ).readAsStringSync().replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '');
  final member = RegExp(
    r'^  (?:String|List<String>) (?:get )?(\w+)',
    multiLine: true,
  );
  final starts = member.allMatches(src).toList();
  final quoted = RegExp(r"'((?:[^'\\]|\\.)*)'");
  return {
    for (final (i, m) in starts.indexed)
      m[1]!: quoted
          .allMatches(
            src.substring(
              m.end,
              i + 1 < starts.length ? starts[i + 1].start : src.length,
            ),
          )
          .map((q) => q[1]!)
          .join(' '),
  };
}

/// Only what is really shown: no $variables, no names every language keeps.
String wordsOnly(String s) => s
    .replaceAll(RegExp(r'\$\{[^}]*\}|\$\w+'), ' ')
    .replaceAll(RegExp(r"\\'"), "'")
    .replaceAll(
      RegExp(
        "Share2 Money|Touch 'n Go|TNG eWallet|eWallet|TNG|DuitNow|WhatsApp|"
        'Cloudflare|Google Drive|Google Firebase|Excel|Maybank|Shopee|GrabFood|Grab|Restoran Ali|'
        r'Matcha Mood|\bQR\b|\bPIN\b|\bPDF\b|\bCSV\b|\bSST\b|\bID\b|\bRM(?![a-z])|'
        r'\d+(kg|L)\b',
      ),
      ' ',
    );

/// Date patterns and one-letter weekdays are not words.
bool isPattern(String name) =>
    name.endsWith('Pattern') || name == 'weekdayHeads';

void main() {
  tearDown(() => language = Language.english);

  final en = wordsIn('strings_en.dart');
  final ms = wordsIn('strings_ms.dart');
  final zh = wordsIn('strings_zh.dart');

  test('every language has every word', () {
    expect(en.length, greaterThan(400));
    expect(ms.keys.toSet(), en.keys.toSet());
    expect(zh.keys.toSet(), en.keys.toSet());
  });

  test('Chinese has no English or BM left in it', () {
    final mixed = {
      for (final e in zh.entries)
        if (!isPattern(e.key) &&
            RegExp('[A-Za-z]{2,}').hasMatch(wordsOnly(e.value)))
          e.key: e.value,
    };
    expect(mixed, isEmpty);
  });

  test('BM has no English left in it', () {
    final english = RegExp(
      r'\b(the|a|an|your|you|and|or|is|are|of|for|to|from|with|this|that|'
      r'it|not|no|at|on|in|night|nights|cost|costs|sales|profit|loss|cash|'
      r'stock|sold|bill|bills|money|save|add|delete|phone|app|payment|'
      r'statement|backup|screenshot|receipt|total|share|paid|pays)\b',
      caseSensitive: false,
    );
    final mixed = {
      for (final e in ms.entries)
        if (!isPattern(e.key) && english.hasMatch(wordsOnly(e.value)))
          e.key: e.value,
    };
    expect(mixed, isEmpty);
    final same = {
      for (final e in ms.entries)
        if (!isPattern(e.key) &&
            e.value == en[e.key] &&
            RegExp('[A-Za-z]{2,}').hasMatch(wordsOnly(e.value)))
          e.key: e.value,
    };
    // Words that are the same in both languages, or a list of examples.
    expect(same.keys.toSet(), {'itemName', 'whatForHint', 'ok'});
  });

  test('English has no BM left in it', () {
    final bm = RegExp(
      r'\b(untung|rugi|malam|pasar|belum|siap|selamat|berniaga|gerai|duit|'
      r'jualan|kuih|saya|anda|bayar)\b',
      caseSensitive: false,
    );
    expect({
      for (final e in en.entries)
        if (bm.hasMatch(e.value)) e.key: e.value,
    }, isEmpty);
  });

  test('no words are written straight into a screen', () {
    final straight = RegExp(
      r'''(?:Text|Working|LabelValue)\(\s*'[^'$]*[A-Za-z]{2,}'''
      r'''|(?:label|tooltip|labelText|hintText|helperText|title): '[^'$]*[A-Za-z]{2,}''',
    );
    final found = [
      for (final f in Directory('lib/features').listSync(recursive: true))
        if (f is File && f.path.endsWith('.dart'))
          for (final m in straight.allMatches(f.readAsStringSync()))
            if (!m[0]!.contains("'SST")) '${f.path}: ${m[0]}',
    ];
    expect(found, isEmpty);
  });

  test('an unknown saved language falls back to English', () {
    expect(Language.of('zh'), Language.chinese);
    expect(Language.of('ms'), Language.malay);
    expect(Language.of('xx'), Language.english);
    expect(Language.of(null), Language.english);
  });

  group('money working in each language', () {
    const stall = StallEntry(
      floatStart: 10000,
      floatEnd: 37050,
      fee: 1500,
      sold: 30,
    );
    NightResult night() =>
        calcNight(date: DateTime.utc(2026, 12, 16), stalls: const [stall]);

    test('the night: same numbers, own words', () {
      expect(
        night().working,
        'Profit RM255.50 = cash RM270.50 + QR RM0.00 − costs RM15.00',
      );
      language = Language.malay;
      expect(
        night().working,
        'Untung RM255.50 = tunai RM270.50 + QR RM0.00 − kos RM15.00',
      );
      expect(profitText(-1200), 'Rugi RM12.00');
      language = Language.chinese;
      expect(
        night().working,
        '赚 RM255.50 = 现金 RM270.50 + QR RM0.00 − 成本 RM15.00',
      );
      expect(profitText(-1200), '亏 RM12.00');
    });

    test('a saved bill follows the language, whatever it was saved in', () {
      BillSplit split({int price = 1000}) => splitBill(
        people: const ['me', 'ali', 'siti'],
        payerId: 'me',
        items: [
          BillItem(
            name: 'Satay (10)',
            priceSen: price,
            qty: 2,
            shared: true,
            taps: const ['me', 'ali', 'siti'],
          ),
          BillItem(name: 'Teh', priceSen: price ~/ 4, taps: const ['ali']),
        ],
        charges: const BillCharges.amounts(service: 225, sst: 135),
      );
      List<String> labels(BillSplit s, int i) => [
        for (final l in s.shares[i].lines) workingLabel(l.label),
      ];

      final english = split();
      final raw = [for (final l in english.shares[1].lines) l.label];
      expect(labels(english, 1), raw);
      expect(raw, contains('Satay (10) (2 × RM10.00 = RM20.00 shared ÷ 3)'));

      language = Language.malay;
      expect(labels(english, 1).take(3), [
        'Satay (10) (2 × RM10.00 = RM20.00 kongsi ÷ 3)',
        'Teh: 1 × RM2.50',
        'Caj perkhidmatan + SST: RM9.17 ÷ makanan RM22.50 × RM3.60',
      ]);
      // Saved while the app is in BM: the saved words are the same.
      expect([for (final l in split().shares[1].lines) l.label], raw);

      language = Language.chinese;
      expect(labels(english, 1).take(3), [
        'Satay (10)（2 × RM10.00 = RM20.00 平分 ÷ 3）',
        'Teh: 1 × RM2.50',
        '服务费 + SST：RM9.17 ÷ 食物 RM22.50 × RM3.60',
      ]);
      expect(workingLabel('Rounding (payer never loses)'), '进位（付账的人不吃亏）');
      expect(workingLabel('Rounding'), '进位');

      final free = split(price: 0);
      expect(labels(free, 1), contains('服务费 + SST：RM3.60 ÷ 3 人'));
    });

    test('guess reasons and "Me" change, typed words do not', () {
      final g = guessBusiness('DuitNow QR', Direction.moneyIn, 800);
      language = Language.malay;
      expect(savedText(g.reason), 'Bayaran QR kecil, nampak seperti pelanggan');
      for (final (d, dir, sen) in [
        ('Ali', Direction.moneyIn, 50000),
        ('Reload', Direction.moneyIn, 1000),
        ('Ali', Direction.moneyIn, 1000),
        ('Ais batu', Direction.moneyOut, 1000),
        ('Netflix', Direction.moneyOut, 1000),
        ('Ali', Direction.moneyOut, 1000),
      ]) {
        final r = guessBusiness(d, dir, sen).reason;
        expect(savedText(r), isNot(r), reason: r);
      }
      expect(savedText('Kopi for Ali'), 'Kopi for Ali');
      expect(bankName('Other'), 'Lain-lain');
      expect(bankName('Maybank'), 'Maybank');
      expect(personName('Me', isMe: true), 'Saya');
      expect(personName('Aina', isMe: true), 'Aina');
      expect(personName('Me', isMe: false), 'Me');
    });

    test('dates', () {
      final d = DateTime.utc(2026, 12, 16);
      expect(dayLabel(d, year: true), 'Wed 16 Dec 2026');
      language = Language.malay;
      expect(dayLabel(d, year: true), 'Rab 16 Dis 2026');
      expect(monthLabel(2026, 12), 'Disember 2026');
      language = Language.chinese;
      expect(dayLabel(d, year: true), '2026年12月16日 周三');
      expect(monthLabel(2026, 12), '2026年12月');
      expect(timeLabel(DateTime(2026, 12, 16, 19, 5)), '下午7:05');
      expect(shortDay(d), '12月16日');
    });
  });
}
