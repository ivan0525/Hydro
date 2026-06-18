// MagnetBuilder 单元测试。
//
// 验证：infohash 校验、磁力链接拼装（含 dn 编码与 tracker）。

import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/utils/magnet_builder.dart';

void main() {
  const validHash = 'aabbccddeeff00112233445566778899aabbccdd';

  group('isValidInfoHash', () {
    test('40 位十六进制合法', () {
      expect(MagnetBuilder.isValidInfoHash(validHash), isTrue);
    });

    test('长度不足或含非十六进制字符非法', () {
      expect(MagnetBuilder.isValidInfoHash('abc'), isFalse);
      expect(MagnetBuilder.isValidInfoHash('z' * 40), isFalse);
    });
  });

  group('fromInfoHash', () {
    test('包含 xt、dn 与全部 tracker', () {
      final magnet = MagnetBuilder.fromInfoHash(validHash, name: 'MNIST data');
      expect(magnet, startsWith('magnet:?xt=urn:btih:$validHash'));
      // 空格被编码为 %20 或 +（encodeQueryComponent 用 +）。
      expect(magnet, contains('dn=MNIST+data'));
      expect(
        'tr='.allMatches(magnet).length,
        MagnetBuilder.defaultTrackers.length,
      );
    });

    test('infohash 自动转小写', () {
      final magnet = MagnetBuilder.fromInfoHash(validHash.toUpperCase());
      expect(magnet, contains('btih:$validHash'));
    });

    test('非法 infohash 抛 ArgumentError', () {
      expect(
        () => MagnetBuilder.fromInfoHash('not-a-hash'),
        throwsArgumentError,
      );
    });
  });
}
