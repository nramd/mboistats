import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:mboistats/components/webview_content.dart';

void main() {
  test('Image URL remains data even with quotes and a closing script tag', () {
    const url =
        'https://example.org/image?q="</script><script>alert(1)</script>';
    final html = buildInfographicHtml(url);
    expect('</script>'.allMatches(html).length, 1);
    final encoded = RegExp(r'image.src = (.*);').firstMatch(html)!.group(1)!;
    expect(jsonDecode(encoded), url);
  });

  test('Rejects executable, file and relative image URLs', () {
    for (final url in [
      'javascript:alert(1)',
      'file:///tmp/image',
      '/image',
      ''
    ]) {
      expect(() => buildInfographicHtml(url), throwsArgumentError);
    }
  });
}
