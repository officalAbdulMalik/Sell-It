import 'package:cell_it/core/utils/image_cache_key.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const path = 'https://s3.example.com/bucket/ads/a1/a1-thumbnail.webp';

  test('re-signed URLs of the same file share one cache key', () {
    const first = '$path?X-Amz-Date=20261023T100000Z&X-Amz-Signature=aaa';
    const second = '$path?X-Amz-Date=20261023T110000Z&X-Amz-Signature=bbb';
    expect(imageCacheKey(first), path);
    expect(imageCacheKey(second), imageCacheKey(first));
  });

  test('unsigned URLs are unchanged, including non-signature queries', () {
    expect(imageCacheKey(path), path);
    expect(imageCacheKey('$path?w=200'), '$path?w=200');
  });

  test('different files keep different keys', () {
    expect(
      imageCacheKey('$path?X-Amz-Signature=a'),
      isNot(imageCacheKey(
        'https://s3.example.com/bucket/ads/a2/a2.webp?X-Amz-Signature=a',
      )),
    );
  });
}
