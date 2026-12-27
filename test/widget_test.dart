import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/theme/app_colors.dart';
import 'package:hikaye_ingilizce/words/word_state.dart';

void main() {
  test('word state colors match PRD §11', () {
    expect(WordState.learning.color, AppColors.amber);
    expect(WordState.review.color, AppColors.purple);
    expect(WordState.values.length, 4);
    expect(WordState.fromName('review'), WordState.review);
  });
}
