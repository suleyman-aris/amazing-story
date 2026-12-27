import 'cefr_level.dart';

enum QuestionType {
  grammar('Boşluk doldurma'),
  vocabulary('Kelime anlamı'),
  comprehension('Cümle anlama');

  const QuestionType(this.label);
  final String label;
}

/// One multiple-choice question.
///
/// IMPORTANT: [options] always lists the CORRECT answer first. The test
/// engine shuffles the options before showing them, so this keeps the
/// bank easy to write and review.
class TestQuestion {
  const TestQuestion({
    required this.id,
    required this.level,
    required this.type,
    required this.prompt,
    required this.options,
    this.passage,
  });

  final String id;
  final CefrLevel level;
  final QuestionType type;

  /// Short text shown above [prompt] (comprehension questions only).
  final String? passage;
  final String prompt;
  final List<String> options;

  String get correctAnswer => options.first;
}

TestQuestion _g(String id, CefrLevel l, String sentence, List<String> o) =>
    TestQuestion(
        id: id, level: l, type: QuestionType.grammar, prompt: sentence, options: o);

TestQuestion _v(String id, CefrLevel l, String word, List<String> o) =>
    TestQuestion(
        id: id,
        level: l,
        type: QuestionType.vocabulary,
        prompt: '"$word" ne demek?',
        options: o);

TestQuestion _c(String id, CefrLevel l, String passage, String question,
        List<String> o) =>
    TestQuestion(
        id: id,
        level: l,
        type: QuestionType.comprehension,
        passage: passage,
        prompt: question,
        options: o);

const _a1 = CefrLevel.a1;
const _a2 = CefrLevel.a2;
const _a2p = CefrLevel.a2plus;
const _b1 = CefrLevel.b1;
const _b2 = CefrLevel.b2;
const _c1 = CefrLevel.c1;

/// Fixed, offline question bank (PRD §4). Level labels are a first draft
/// and should be reviewed by the user.
final List<TestQuestion> questionBank = [
  // ---------------- A1 ----------------
  _g('a1-g1', _a1, 'She ___ a teacher.', ['is', 'are', 'am', 'be']),
  _g('a1-g2', _a1, 'I ___ two brothers.', ['have', 'has', 'having', 'am']),
  _g('a1-g3', _a1, 'There ___ a cat under the table.', ['is', 'are', 'be', 'am']),
  _g('a1-g4', _a1, '___ you like coffee?', ['Do', 'Does', 'Are', 'Is']),
  _g('a1-g5', _a1, 'We go to school ___ Monday.', ['on', 'in', 'at', 'to']),
  _v('a1-v1', _a1, 'kitchen', ['mutfak', 'yatak odası', 'bahçe', 'banyo']),
  _v('a1-v2', _a1, 'hungry', ['aç', 'yorgun', 'mutlu', 'hasta']),
  _v('a1-v3', _a1, 'buy', ['satın almak', 'satmak', 'getirmek', 'bulmak']),
  _v('a1-v4', _a1, 'often', ['sık sık', 'asla', 'bazen', 'şimdi']),
  _c('a1-c1', _a1, 'Tom gets up at 7 and has breakfast at 7:30.',
      'What does Tom do at 7:30?',
      ['He eats breakfast.', 'He gets up.', 'He goes to work.', 'He sleeps.']),
  _c('a1-c2', _a1, "Anna is Mark's sister.", 'Who is Mark?',
      ["Anna's brother", "Anna's father", "Anna's friend", "Anna's teacher"]),
  _c('a1-c3', _a1, 'The shop opens at 9 a.m. and closes at 6 p.m.',
      'When can you go to the shop?',
      ['At 10 a.m.', 'At 8 a.m.', 'At 7 p.m.', 'At midnight']),

  // ---------------- A2 ----------------
  _g('a2-g1', _a2, 'Yesterday I ___ to the cinema.',
      ['went', 'go', 'goes', 'going']),
  _g('a2-g2', _a2, 'This box is ___ than that one.',
      ['heavier', 'heavy', 'heaviest', 'more heavy']),
  _g('a2-g3', _a2, 'I ___ TV when you called me.',
      ['was watching', 'watch', 'am watching', 'watches']),
  _g('a2-g4', _a2, 'We ___ visit our grandparents next weekend.',
      ['are going to', 'going to', 'go to', 'will to']),
  _g('a2-g5', _a2, 'You ___ wear a seatbelt in the car.',
      ['must', 'must to', 'musts', 'are must']),
  _v('a2-v1', _a2, 'borrow',
      ['ödünç almak', 'ödünç vermek', 'geri vermek', 'kaybetmek']),
  _v('a2-v2', _a2, 'cheap', ['ucuz', 'pahalı', 'yeni', 'eski']),
  _v('a2-v3', _a2, 'arrive', ['varmak', 'ayrılmak', 'beklemek', 'kaçırmak']),
  _v('a2-v4', _a2, 'neighbour', ['komşu', 'akraba', 'misafir', 'meslektaş']),
  _c('a2-c1', _a2,
      'Lisa missed the bus, so she walked to work and arrived late.',
      'Why was Lisa late?', [
    "She didn't catch the bus.",
    'She was ill.',
    'She had a meeting.',
    'Her car broke down.',
  ]),
  _c('a2-c2', _a2,
      'The museum is free on Sundays. On other days a ticket costs £5.',
      "When don't you pay?", ['On Sunday', 'On Monday', 'Every day', 'Never']),
  _c('a2-c3', _a2,
      "I'd love to come to your party, but I have to work on Saturday.",
      'Will the speaker go to the party?',
      ['No', 'Yes', 'Yes, but late', 'Only on Sunday']),

  // ---------------- A2+ ----------------
  _g('a2p-g1', _a2p, 'I have lived here ___ 2019.',
      ['since', 'for', 'from', 'during']),
  _g('a2p-g2', _a2p, 'Have you ever ___ sushi?',
      ['eaten', 'ate', 'eat', 'eating']),
  _g('a2p-g3', _a2p, 'If it rains tomorrow, we ___ at home.',
      ['will stay', 'stayed', 'would stay', 'stay will']),
  _g('a2p-g4', _a2p, "She's the woman ___ lives next door.",
      ['who', 'which', 'whose', 'what']),
  _g('a2p-g5', _a2p, "He didn't come to work ___ he was ill.",
      ['because', 'so', 'although', 'but']),
  _v('a2p-v1', _a2p, 'improve',
      ['geliştirmek', 'azaltmak', 'kaybetmek', 'kaçınmak']),
  _v('a2p-v2', _a2p, 'decide',
      ['karar vermek', 'tartışmak', 'ertelemek', 'şikayet etmek']),
  _v('a2p-v3', _a2p, 'enough', ['yeterli', 'çok fazla', 'neredeyse', 'eksik']),
  _v('a2p-v4', _a2p, 'nervous', ['gergin', 'sakin', 'kızgın', 'sıkılmış']),
  _c('a2p-c1', _a2p,
      'Although the hotel was expensive, the rooms were small and dirty.',
      'What did the writer think of the hotel?', [
    "It wasn't worth the money.",
    'It was cheap and nice.',
    'It was big and clean.',
    'It was perfect.',
  ]),
  _c('a2p-c2', _a2p,
      'Ben has been learning Spanish for three years, and he still finds the grammar difficult.',
      'What is true about Ben?', [
    'He is still learning Spanish.',
    'He stopped learning Spanish.',
    'He finds Spanish grammar easy.',
    'He started Spanish last year.',
  ]),
  _c('a2p-c3', _a2p, 'Please switch off your phones before the film starts.',
      'Where would you probably see this?',
      ['In a cinema', 'In a supermarket', 'On a bus ticket', 'In a kitchen']),

  // ---------------- B1 ----------------
  _g('b1-g1', _b1, 'If I ___ more time, I would learn to play the guitar.',
      ['had', 'have', 'will have', 'would have']),
  _g('b1-g2', _b1, 'The bridge ___ in 1890.',
      ['was built', 'built', 'has built', 'is building']),
  _g('b1-g3', _b1, 'She asked me where I ___.',
      ['lived', 'did I live', 'do I live', 'have I lived']),
  _g('b1-g4', _b1, "I'm looking forward to ___ you.",
      ['seeing', 'see', 'saw', 'be seen']),
  _g('b1-g5', _b1, 'By the time we got to the station, the train ___.',
      ['had left', 'has left', 'leaves', 'was leave']),
  _v('b1-v1', _b1, 'achieve',
      ['başarmak', 'vazgeçmek', 'beklemek', 'ödünç almak']),
  _v('b1-v2', _b1, 'reliable', ['güvenilir', 'kibirli', 'tembel', 'cömert']),
  _v('b1-v3', _b1, 'get rid of',
      ['kurtulmak', 'edinmek', 'alışmak', 'ertelemek']),
  _v('b1-v4', _b1, 'consider',
      ['göz önünde bulundurmak', 'reddetmek', 'kanıtlamak', 'unutmak']),
  _c('b1-c1', _b1,
      'Despite the heavy rain, thousands of fans waited outside the stadium for hours.',
      'What does this sentence tell us?', [
    "The rain didn't stop the fans.",
    'The match was cancelled.',
    'The fans went home because of the rain.',
    'Only a few fans came.',
  ]),
  _c('b1-c2', _b1, "I wish I hadn't told her the truth.",
      'How does the speaker feel?', [
    'The speaker regrets telling her.',
    'The speaker is glad about it.',
    'The speaker plans to tell her.',
    'The speaker never told her.',
  ]),
  _c('b1-c3', _b1,
      'The manager suggested postponing the meeting until next week.',
      'What did the manager want?', [
    'To have the meeting later',
    'To cancel the meeting completely',
    'To have the meeting today',
    'To leave the company',
  ]),

  // ---------------- B2 ----------------
  _g('b2-g1', _b2, 'If she had left earlier, she ___ the flight.',
      ["wouldn't have missed", "didn't miss", "won't miss", "hadn't missed"]),
  _g('b2-g2', _b2, 'Hardly ___ the room when the phone rang.',
      ['had I entered', 'I had entered', 'did I entered', 'I entered']),
  _g('b2-g3', _b2, 'He denied ___ the money.',
      ['taking', 'to take', 'take', 'to taking']),
  _g('b2-g4', _b2, 'The report ___ by the time the boss arrives.',
      ['will have been finished', 'will finish', 'has finished', 'is finishing']),
  _g('b2-g5', _b2, "It's high time we ___ home.",
      ['went', 'go', 'will go', 'going']),
  _v('b2-v1', _b2, 'reluctant', ['isteksiz', 'hevesli', 'kararlı', 'şaşkın']),
  _v('b2-v2', _b2, 'thorough', ['titiz', 'yüzeysel', 'aceleci', 'belirsiz']),
  _v('b2-v3', _b2, 'come up with',
      ['(fikir, çözüm) bulmak', 'kabul etmek', 'karşılaşmak', 'ertelemek']),
  _v('b2-v4', _b2, 'drawback',
      ['dezavantaj', 'avantaj', 'geri dönüş', 'ilerleme']),
  _c('b2-c1', _b2,
      'Had the government acted sooner, the crisis might have been avoided.',
      'What does the sentence imply?', [
    'The government acted too late.',
    'The crisis was avoided.',
    'The government acted early.',
    'There was no crisis.',
  ]),
  _c('b2-c2', _b2,
      'The new policy, while popular with younger staff, has been met with scepticism by senior managers.',
      'How do senior managers feel about the policy?', [
    'They doubt it.',
    'They love it.',
    'They created it.',
    "They don't know about it.",
  ]),
  _c('b2-c3', _b2,
      'Not only did the company cut prices, but it also extended its opening hours.',
      'What did the company do?', [
    'It lowered prices and stayed open longer.',
    'It only lowered prices.',
    'It only stayed open longer.',
    'It raised prices.',
  ]),

  // ---------------- C1 ----------------
  _g('c1-g1', _c1, 'Under no circumstances ___ to leave the building.', [
    'are visitors allowed',
    'visitors are allowed',
    'visitors allowed',
    'allowed visitors are',
  ]),
  _g('c1-g2', _c1, 'Little ___ that his life was about to change.',
      ['did he know', 'he knew', 'he did know', 'knew he']),
  _g('c1-g3', _c1, "She'd rather you ___ anything about it to anyone.",
      ["didn't say", "don't say", 'not say', "won't say"]),
  _g('c1-g4', _c1, 'Had it not been for your help, I ___ the exam.',
      ['would have failed', 'had failed', 'will have failed', 'have failed']),
  _g('c1-g5', _c1,
      'The proposal, ___ merits were obvious, was nevertheless rejected.',
      ['whose', 'which', "who's", 'that']),
  _v('c1-v1', _c1, 'meticulous',
      ['son derece titiz', 'dikkatsiz', 'cesur', 'kaba']),
  _v('c1-v2', _c1, 'undermine',
      ['zayıflatmak', 'desteklemek', 'abartmak', 'ortaya çıkarmak']),
  _v('c1-v3', _c1, 'ubiquitous',
      ['her yerde bulunan', 'nadir', 'eski moda', 'gizli']),
  _v('c1-v4', _c1, 'scrutinise',
      ['dikkatle incelemek', 'görmezden gelmek', 'övmek', 'onaylamak']),
  _c('c1-c1', _c1,
      'His apology, delivered with a barely concealed smirk, did little to placate his critics.',
      'What was the effect of the apology?', [
    "It didn't calm his critics.",
    'It satisfied everyone.',
    'It was sincere and accepted.',
    'It made the critics laugh.',
  ]),
  _c('c1-c2', _c1,
      'The findings, though tentative, lend weight to the hypothesis that sleep affects memory.',
      'How strong is the evidence?', [
    'Supportive, but not final',
    'Conclusive proof',
    'Completely against the hypothesis',
    'Not related to the hypothesis',
  ]),
  _c('c1-c3', _c1,
      'Far from being a setback, the delay gave the team time to refine the design.',
      'How did the delay affect the team?', [
    'It turned out to be useful.',
    'It ruined the project.',
    'It had no effect.',
    'It made the team give up.',
  ]),
];
