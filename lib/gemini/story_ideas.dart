import 'dart:math';

/// Random starting points for a story, so the model does not write the
/// same plot every time (it kept returning "The Missing Key" when the
/// words to repeat were "key" and "search"). Picked per genre.
class StoryIdea {
  const StoryIdea({
    required this.setting,
    required this.character,
    required this.situation,
  });

  final String setting;
  final String character;
  final String situation;

  @override
  String toString() =>
      'Setting: $setting. Main character: $character. Starting situation: '
      '$situation.';
}

const _settings = [
  'a small fishing town in winter',
  'a busy train station',
  'a mountain village',
  'a night market in a big city',
  'a hospital at night',
  'a school trip to a museum',
  'an old bookshop',
  'a camping site by a lake',
  'a football stadium',
  'a farm during harvest',
  'a ferry crossing the sea',
  'a new apartment building',
  'a small island with one shop',
  'a cooking class',
  'a music festival',
  'a family wedding',
  'an airport during a storm',
  'a desert road trip',
  'a science fair',
  'a quiet library',
  'a ski resort',
  'a bakery early in the morning',
  'a zoo',
  'a radio station',
  'a forest after heavy rain',
  'a hotel by the sea',
  'a theatre before the first show',
  'a bicycle race',
  'a moving day',
  'a garden in spring',
];

const _characters = [
  'a nervous new teacher',
  'a retired sailor',
  'a curious ten-year-old girl',
  'a taxi driver who loves jazz',
  'a young nurse',
  'a street musician',
  'a shy university student',
  'a grandmother who runs a café',
  'a delivery driver',
  'a photographer',
  'a lazy but clever cat',
  'twin brothers',
  'a park ranger',
  'a famous chef who lost his confidence',
  'a girl who just moved from another country',
  'an old clockmaker',
  'a bus driver on her last day of work',
  'a teenage programmer',
  'a farmer and his dog',
  'a journalist',
];

const _situations = {
  'daily': [
    'plans go wrong but end well',
    'a small misunderstanding between friends',
    'trying something new for the first time',
    'helping a stranger',
    'an unexpected visitor',
    'a difficult choice about money',
    'a day without a phone',
    'learning a surprising skill',
  ],
  'adventure': [
    'getting lost and finding the way back',
    'a race against time',
    'a storm changes everything',
    'a journey to deliver something important',
    'a rescue',
    'an old map leads somewhere surprising',
    'a broken vehicle far from home',
    'climbing somewhere dangerous',
  ],
  'mystery': [
    'strange sounds at night',
    'a message from an unknown person',
    'someone is not who they say they are',
    'an object appears that should not be there',
    'a neighbour behaves strangely',
    'a photo shows something odd',
    'a secret room',
    'a prize disappears before a competition',
  ],
};

StoryIdea randomStoryIdea(String genre, Random random) {
  final situations = _situations[genre] ?? _situations['daily']!;
  return StoryIdea(
    setting: _settings[random.nextInt(_settings.length)],
    character: _characters[random.nextInt(_characters.length)],
    situation: situations[random.nextInt(situations.length)],
  );
}
