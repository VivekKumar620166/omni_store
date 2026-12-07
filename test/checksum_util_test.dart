import 'package:flutter_test/flutter_test.dart';
import 'package:omni_store/src/security/checksum_util.dart';

void main() {
  group('ChecksumUtil.canonicalJson', () {
    test('sorts map keys deterministically regardless of insertion order', () {
      expect(
        ChecksumUtil.canonicalJson({'b': 2, 'a': 1}),
        ChecksumUtil.canonicalJson({'a': 1, 'b': 2}),
      );
      expect(ChecksumUtil.canonicalJson({'b': 2, 'a': 1}), '{"a":1,"b":2}');
    });

    test('normalizes nested lists and maps recursively', () {
      expect(
        ChecksumUtil.canonicalJson({
          'items': [
            {'id': 2, 'name': 'b'},
            {'id': 1, 'name': 'a'},
          ],
        }),
        '{"items":[{"id":2,"name":"b"},{"id":1,"name":"a"}]}',
      );
    });

    test('handles non-string keys without throwing', () {
      expect(
        () => ChecksumUtil.canonicalJson({1: 'a', 2: 'b'}),
        returnsNormally,
      );
      expect(
        ChecksumUtil.canonicalJson({2: 'b', 1: 'a'}),
        ChecksumUtil.canonicalJson({1: 'a', 2: 'b'}),
      );
    });
  });

  group('ChecksumUtil.digestJson', () {
    test('produces a stable 64-char digest independent of key order', () {
      final digestA = ChecksumUtil.digestJson({
        'x': 1,
        'y': [1, 2, 3],
        'z': {'n': true},
      });
      final digestB = ChecksumUtil.digestJson({
        'z': {'n': true},
        'y': [1, 2, 3],
        'x': 1,
      });
      expect(digestA, digestB);
      expect(digestA, hasLength(64));
    });

    test('differs for semantically different payloads', () {
      expect(
        ChecksumUtil.digestJson({'a': 1}),
        isNot(ChecksumUtil.digestJson({'a': 2})),
      );
    });
  });
}
