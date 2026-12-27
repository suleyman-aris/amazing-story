import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hikaye_ingilizce/story/story.dart';

void main() {
  late Story story;

  setUpAll(() {
    story = Story.fromJsonString(
      File('assets/stories/sample_story.json').readAsStringSync(),
    );
  });

  test('sample story parses with metadata', () {
    expect(story.title, 'The Missing Key');
    expect(story.level, 'A2+');
    expect(story.genreLabel, 'Gizem');
    expect(story.paragraphs.length, 4);
    expect(story.wordCount, inInclusiveRange(120, 350));
  });

  test('every tappable word has meanings for the offline popup', () {
    for (final t in story.allTokens.where((t) => t.isTappable)) {
      expect(t.trInContext, isNotNull, reason: t.surface);
      expect(t.trLemma, isNotNull, reason: t.surface);
    }
  });

  test('counts distinct new words', () {
    // searched, noticed, worried, shiny
    expect(story.newWordCount, 4);
  });

  test('root row only for inflected words', () {
    StoryToken find(String s) =>
        story.allTokens.firstWhere((t) => t.surface == s);
    expect(find('searched').isInflected, isTrue);
    expect(find('searched').lemma, 'search');
    expect(find('worried').isInflected, isFalse);
    expect(find('put').isInflected, isFalse);
  });

  test('joins tokens with natural spacing and curly quotes', () {
    final p2 = Story.joinTokens(story.paragraphs[1]);
    expect(p2, startsWith('“This is strange,” she thought. “I always put'));
    expect(Story.joinTokens(story.paragraphs[0]),
        contains("at eight o'clock. But on Monday"));
  });

  test('example sentence is the sentence around the tapped word', () {
    final p = story.paragraphs[0];
    final t = p.indexWhere((x) => x.surface == 'searched');
    final (sentence, i) = story.sentenceAt(0, t);
    expect(Story.joinTokens(sentence),
        'She searched the kitchen, the bedroom and even the garden.');
    expect(sentence[i].surface, 'searched');
  });

  test('sentence keeps its closing quote', () {
    final p = story.paragraphs[1];
    final t = p.indexWhere((x) => x.surface == 'strange');
    final (sentence, _) = story.sentenceAt(1, t);
    expect(Story.joinTokens(sentence), '“This is strange,” she thought.');
  });

  test('json round trip keeps the story', () {
    final again = Story.fromJson(story.toJson());
    expect(again.plainText, story.plainText);
    expect(again.newWordCount, story.newWordCount);
  });
}
