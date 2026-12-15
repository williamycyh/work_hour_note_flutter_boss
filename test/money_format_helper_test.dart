import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_note_app/utils/money_format_helper.dart';

void main() {
  const jpy = MoneyFormatPolicy(
    locale: 'ja_JP',
    currencyCode: 'JPY',
    currencySymbol: '¥',
    fractionDigits: 0,
  );

  const twd = MoneyFormatPolicy(
    locale: 'zh_TW',
    currencyCode: 'TWD',
    currencySymbol: 'NT\$',
    fractionDigits: 0,
  );

  /// 示例：未来接入欧洲国家时只需新增 policy + RegionModule
  const eur = MoneyFormatPolicy(
    locale: 'de_DE',
    currencyCode: 'EUR',
    currencySymbol: '€',
    fractionDigits: 2,
    stripTrailingZeros: true,
  );

  group('MoneyFormatHelper', () {
    test('JPY: integer, grouped, with symbol', () {
      expect(
        MoneyFormatHelper.format(18405.38, jpy),
        '¥18,405',
      );
      expect(MoneyFormatHelper.format(18405.38, jpy, includeSymbol: false),
          '18,405');
    });

    test('TWD: integer display, grouped, with symbol', () {
      expect(MoneyFormatHelper.format(18405.38, twd), 'NT\$18,405');
      expect(MoneyFormatHelper.format(100, twd), 'NT\$100');
      expect(MoneyFormatHelper.format(100.5, twd), 'NT\$101');
      expect(
        MoneyFormatHelper.format(100.5, twd, includeSymbol: false),
        '101',
      );
    });

    test('EUR de_DE: locale-aware separators', () {
      expect(
        MoneyFormatHelper.format(18405.38, eur),
        '€18.405,38',
      );
      expect(
        MoneyFormatHelper.format(18405.38, eur, includeSymbol: false),
        '18.405,38',
      );
    });

    test('parseInput: plain, grouped, symbols, spaces', () {
      expect(MoneyFormatHelper.parseInput('300000'), 300000.0);
      expect(MoneyFormatHelper.parseInput('300,000'), 300000.0);
      expect(MoneyFormatHelper.parseInput('¥18,405', policy: jpy), 18405.0);
      expect(
        MoneyFormatHelper.parseInput('NT\$18,405.38', policy: twd),
        18405.38,
      );
      expect(MoneyFormatHelper.parseInput('100.5'), 100.5);
      expect(MoneyFormatHelper.parseInput(' 1,000.50 ', policy: twd), 1000.5);
      expect(MoneyFormatHelper.parseInput(''), isNull);
      expect(MoneyFormatHelper.parseInput('abc'), isNull);

      const sgd = MoneyFormatPolicy(
        locale: 'en_SG',
        currencyCode: 'SGD',
        currencySymbol: 'S\$',
        fractionDigits: 2,
      );
      expect(
        MoneyFormatHelper.parseInput('S\$1,234.56', policy: sgd),
        1234.56,
      );
      expect(
        MoneyFormatHelper.parseInput('SGD 1,234.56', policy: sgd),
        1234.56,
      );
      expect(MoneyFormatHelper.format(1234.5, sgd), 'S\$1,234.50');
    });

    test('parseInput: European locale separators', () {
      expect(
        MoneyFormatHelper.parseInput('18.405,38', policy: eur),
        18405.38,
      );
      expect(
        MoneyFormatHelper.parseInput('€18.405,38', policy: eur),
        18405.38,
      );
    });

    test('parseInput: universal storage survives European locale policy', () {
      // 存值/输入永远是 18405.38，不能因为 de_DE 把点当千分位删掉
      expect(
        MoneyFormatHelper.parseInput('18405.38', policy: eur),
        18405.38,
      );
      expect(
        MoneyFormatHelper.parseInput('300000', policy: eur),
        300000.0,
      );
    });

    test('formatForInput: default preserves decimals; IDR strips them', () {
      expect(MoneyFormatHelper.formatForInput(300000), '300000');
      expect(MoneyFormatHelper.formatForInput(100.5), '100.5');
      expect(MoneyFormatHelper.formatForInput(18405.38), '18405.38');
      // 展示仍按 JPY/TWD 取整
      expect(MoneyFormatHelper.format(18405.38, jpy), '¥18,405');
      expect(MoneyFormatHelper.format(18405.38, twd), 'NT\$18,405');

      const idr = MoneyFormatPolicy(
        locale: 'id_ID',
        currencyCode: 'IDR',
        currencySymbol: 'Rp',
        fractionDigits: 0,
        valueFractionDigits: 0,
      );
      expect(MoneyFormatHelper.formatForInput(18405.38, policy: idr), '18405');
      expect(MoneyFormatHelper.roundAmount(28901.734, policy: idr), 28902.0);
      expect(MoneyFormatHelper.parseInput('100.9', policy: idr), 101.0);
    });

    test('IDR: dot is thousands separator, not decimal (focus round-trip)', () {
      const idr = MoneyFormatPolicy(
        locale: 'id_ID',
        currencyCode: 'IDR',
        currencySymbol: 'Rp',
        fractionDigits: 0,
        valueFractionDigits: 0,
      );
      expect(
        MoneyFormatHelper.format(29086, idr, includeSymbol: false),
        '29.086',
      );
      // 展示态点号是千分位：聚焦解析不能变成 29
      expect(MoneyFormatHelper.parseInput('29.086', policy: idr), 29086.0);
      expect(MoneyFormatHelper.parseInput('Rp29.086', policy: idr), 29086.0);
      expect(MoneyFormatHelper.parseInput('1.234.567', policy: idr), 1234567.0);
      expect(
        MoneyFormatHelper.formatForInput(29086, policy: idr),
        '29086',
      );
    });

    test('other countries unchanged: TW/JP/KO/TH focus round-trip + decimals', () {
      const thb = MoneyFormatPolicy(
        locale: 'th_TH',
        currencyCode: 'THB',
        currencySymbol: '฿',
        fractionDigits: 2,
      );
      const krw = MoneyFormatPolicy(
        locale: 'ko_KR',
        currencyCode: 'KRW',
        currencySymbol: '₩',
        fractionDigits: 0,
      );

      // 台湾：逗号千分位 + 点小数（存值/展示聚焦）
      expect(MoneyFormatHelper.parseInput('18,405', policy: twd), 18405.0);
      expect(MoneyFormatHelper.parseInput('1,000.50', policy: twd), 1000.5);
      expect(MoneyFormatHelper.parseInput('100.5', policy: twd), 100.5);
      // 通用存值带小数仍按小数（不能被当成千分位）
      expect(MoneyFormatHelper.parseInput('18405.38', policy: twd), 18405.38);

      // 日本：逗号千分位
      expect(MoneyFormatHelper.parseInput('18,405', policy: jpy), 18405.0);
      expect(MoneyFormatHelper.parseInput('¥18,405', policy: jpy), 18405.0);
      // 存值小数仍保留语义后再按展示规则外处理；解析本身不把 18405.38 当千分位
      expect(MoneyFormatHelper.parseInput('18405.38', policy: jpy), 18405.38);

      // 韩国
      expect(MoneyFormatHelper.parseInput('18,405', policy: krw), 18405.0);
      expect(MoneyFormatHelper.parseInput('18405.38', policy: krw), 18405.38);

      // 泰国：展示聚焦后应回到同一数值
      final thDisplay =
          MoneyFormatHelper.format(18405.38, thb, includeSymbol: false);
      expect(
        MoneyFormatHelper.parseInput(thDisplay, policy: thb),
        18405.38,
      );
      expect(MoneyFormatHelper.parseInput('100.5', policy: thb), 100.5);
      expect(MoneyFormatHelper.parseInput('18405.38', policy: thb), 18405.38);

      // 欧洲：点千分位+逗号小数；纯 18405.38 仍是通用小数存值
      expect(
        MoneyFormatHelper.parseInput('18.405,38', policy: eur),
        18405.38,
      );
      expect(
        MoneyFormatHelper.parseInput('18405.38', policy: eur),
        18405.38,
      );
    });
  });
}
