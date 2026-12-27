import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/gemini/gemini_client.dart';
import 'package:hikaye_ingilizce/screens/home_screen.dart' show errorReason;

void main() {
  test('errorReason explains common failures in Turkish', () {
    expect(errorReason(GeminiErrorKind.server, '503 high demand'),
        contains('yoğun (503)'));
    expect(
        errorReason(GeminiErrorKind.invalidOutput,
            'Invalid story: too short: 80 words, need about 210'),
        contains('çok kısa'));
    expect(errorReason(GeminiErrorKind.network, 'timeout'),
        contains('zaman aşımı'));
    expect(errorReason(GeminiErrorKind.server, ''), isNull);
    expect(errorReason(GeminiErrorKind.noKey, 'x'), isNull);
  });
}
