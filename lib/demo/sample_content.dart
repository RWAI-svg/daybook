/// Invented content for the browser demo, written into a new, empty database.
///
/// Every date is relative to `now`, so the calendar, "on this day" and the
/// to-do list have something to show whenever the page is opened.
library;

import 'dart:convert';

import '../core/database/app_database.dart';
import '../core/database/content_codec.dart';
import '../utils/text_stats.dart';

typedef _Entry = ({
  int daysAgo,
  int hour,
  String title,
  String text,
  String mood,
  int energy,
  String? weather,
  String? place,
  List<String> tags,
  String? notebook,
});

const _tagColors = <String, int>{
  'Everyday': 0xFF8E4585,
  'Travel': 0xFF2E7D8C,
  'Food': 0xFFC8662B,
  'Work': 0xFF4A6FA5,
  'Outdoors': 0xFF4C8C4A,
};

const List<_Entry> _entries = [
  (
    daysAgo: 0,
    hour: 8,
    title: 'A slow start',
    text:
        'Made coffee before looking at my phone, which felt like a small win.\n'
        'The plan for today: finish the sketches, call Sam, and walk before it gets dark.',
    mood: '😊',
    energy: 4,
    weather: 'Cloudy 8°C',
    place: 'Amsterdam',
    tags: ['Everyday'],
    notebook: 'Daily notes',
  ),
  (
    daysAgo: 1,
    hour: 19,
    title: 'Soup weather',
    text:
        'Roasted pumpkin, ginger and far too much garlic.\n'
        'It turned out better than the recipe. Writing it down so I can repeat it.',
    mood: '😄',
    energy: 3,
    weather: 'Rain 6°C',
    place: 'Amsterdam',
    tags: ['Food'],
    notebook: 'Recipes',
  ),
  (
    daysAgo: 2,
    hour: 17,
    title: 'The review went well',
    text:
        'Presented the new onboarding flow. Two changes requested, both fair.\n'
        'I was more nervous than the meeting deserved.',
    mood: '🙂',
    energy: 3,
    weather: 'Overcast 7°C',
    place: null,
    tags: ['Work'],
    notebook: 'Daily notes',
  ),
  (
    daysAgo: 4,
    hour: 15,
    title: 'Dunes in the wind',
    text:
        'Took the early train to the coast and walked until my ears hurt from the cold.\n'
        'Saw a kestrel hanging completely still above the path.',
    mood: '🤩',
    energy: 5,
    weather: 'Windy 9°C',
    place: 'Zandvoort',
    tags: ['Outdoors', 'Travel'],
    notebook: 'Trips',
  ),
  (
    daysAgo: 6,
    hour: 22,
    title: 'Could not sleep',
    text:
        'Too many tabs open in my head. Listed them all, which helped.\n'
        'Most of them can wait until next week.',
    mood: '😕',
    energy: 2,
    weather: null,
    place: null,
    tags: ['Everyday'],
    notebook: null,
  ),
  (
    daysAgo: 9,
    hour: 13,
    title: 'Market finds',
    text:
        'Figs, a good piece of cheese and a secondhand cookbook with notes in the margins.\n'
        'Someone really loved the apple cake on page 40.',
    mood: '😊',
    energy: 4,
    weather: 'Sunny 11°C',
    place: 'Noordermarkt',
    tags: ['Food'],
    notebook: 'Recipes',
  ),
  (
    daysAgo: 13,
    hour: 18,
    title: 'Finished the book',
    text:
        'The last chapter landed. I want to read the opening again now that I know where it goes.',
    mood: '😄',
    energy: 3,
    weather: 'Cloudy 10°C',
    place: null,
    tags: ['Everyday'],
    notebook: 'Daily notes',
  ),
  (
    daysAgo: 18,
    hour: 20,
    title: 'Long day',
    text:
        'Three meetings that could have been one note. Went for a run afterwards and felt human again.',
    mood: '😐',
    energy: 2,
    weather: 'Drizzle 9°C',
    place: null,
    tags: ['Work', 'Outdoors'],
    notebook: null,
  ),
  (
    daysAgo: 24,
    hour: 16,
    title: 'Weekend in Utrecht',
    text:
        'Canal-side lunch, a tiny museum about music boxes and a bookshop in an old church tower.\n'
        'Go back in spring.',
    mood: '🤩',
    energy: 4,
    weather: 'Sunny 13°C',
    place: 'Utrecht',
    tags: ['Travel'],
    notebook: 'Trips',
  ),
  (
    daysAgo: 31,
    hour: 9,
    title: 'New routine',
    text:
        'Trying ten minutes of writing before work. Day one is easy. Ask me on day twenty.',
    mood: '🙂',
    energy: 4,
    weather: 'Fog 7°C',
    place: null,
    tags: ['Everyday'],
    notebook: 'Daily notes',
  ),
  (
    daysAgo: 40,
    hour: 21,
    title: 'Dinner for six',
    text:
        'The risotto held, the table was too small and nobody left before midnight.',
    mood: '😀',
    energy: 4,
    weather: null,
    place: 'Home',
    tags: ['Food'],
    notebook: 'Recipes',
  ),
  (
    daysAgo: 52,
    hour: 14,
    title: 'First cold swim',
    text: 'Ninety seconds. Shouted the whole way in. Would do it again.',
    mood: '🤩',
    energy: 5,
    weather: 'Clear 12°C',
    place: 'Sloterplas',
    tags: ['Outdoors'],
    notebook: null,
  ),
];

const _lastYear = (
  title: 'One year from here',
  text:
      'Note to my future self: did you ever learn to make fresh pasta?\n'
      'Also, be kinder about the unfinished things.',
);

Future<void> seedSampleContent(AppDatabase db, {required DateTime now}) async {
  final today = DateTime(now.year, now.month, now.day);
  DateTime daysFromToday(int days) =>
      DateTime(today.year, today.month, today.day + days);

  final tagIds = <String, int>{
    for (final tag in _tagColors.entries)
      tag.key: await db.createTag(name: tag.key, color: tag.value),
  };
  final notebookIds = <String, String>{
    for (final name in ['Daily notes', 'Trips', 'Recipes'])
      name: await db.createNotebook(name: name),
  };

  Future<String> write(
    DateTime at,
    String title,
    String text, {
    String mood = '🙂',
    int energy = 3,
    String? weather,
    String? place,
    List<String> tags = const [],
    String? notebook,
  }) {
    final stats = TextStats.of(text);
    final ids = [for (final tag in tags) tagIds[tag]!];
    return db.createDiary(
      title: title,
      contentDocJson: plainTextToContentJson(text),
      contentText: text,
      metadataJson: jsonEncode({
        'schemaVersion': 1,
        'generatedAt': at.toIso8601String(),
        'stats': {'wordCount': stats.words, 'charCount': stats.characters},
        'tagIds': ids,
        'hasCover': false,
        'context': {
          'moodEmoji': mood,
          'energyLevel': energy,
          'weather': ?weather,
          'location': ?place,
        },
      }),
      tagIds: ids,
      createdAtOverride: at,
      notebookIds: [if (notebook != null) notebookIds[notebook]!],
    );
  }

  String? firstDiary;
  for (final entry in _entries) {
    final day = daysFromToday(-entry.daysAgo);
    final id = await write(
      // Today's entry is stamped `now`, so it is never in the future.
      entry.daysAgo == 0
          ? now
          : DateTime(day.year, day.month, day.day, entry.hour),
      entry.title,
      entry.text,
      mood: entry.mood,
      energy: entry.energy,
      weather: entry.weather,
      place: entry.place,
      tags: entry.tags,
      notebook: entry.notebook,
    );
    firstDiary ??= id;
  }
  final leapDay = now.month == 2 && now.day == 29;
  await write(
    DateTime(now.year - 1, now.month, leapDay ? 28 : now.day, 12),
    _lastYear.title,
    _lastYear.text,
    tags: ['Everyday'],
  );

  if (leapDay) {
    // "On this day" matches the exact date, so it also needs a 29 February.
    await write(
      DateTime(now.year - 4, 2, 29, 12),
      'An extra day',
      'A day that only turns up every four years. Used it for a long walk.',
      tags: ['Everyday'],
    );
  }

  await db.createAnniversary(
    title: 'Moved to Amsterdam',
    baseDate: DateTime(today.year - 3, today.month, today.day + 12),
    recurrence: AnniversaryRecurrence.solarYearly,
    isPinned: true,
  );
  await db.createAnniversary(
    title: 'Sam\'s birthday',
    baseDate: DateTime(1994, today.month, today.day + 26),
    recurrence: AnniversaryRecurrence.solarYearly,
  );
  await db.createAnniversary(
    title: 'Trip to Lisbon',
    baseDate: daysFromToday(45),
    recurrence: AnniversaryRecurrence.once,
  );

  final home = await db.createTodoList(name: 'Home');
  final work = await db.createTodoList(name: 'Work');
  for (final todo in [
    TodoInput(
      title: 'Finish the sketches',
      listId: work,
      dueDate: today,
      priority: TodoPriority.high,
    ),
    TodoInput(title: 'Call Sam', listId: home, dueDate: today),
    TodoInput(
      title: 'Buy flour and eggs',
      listId: home,
      dueDate: daysFromToday(1),
    ),
    TodoInput(
      title: 'Send the review notes',
      listId: work,
      dueDate: daysFromToday(2),
      priority: TodoPriority.medium,
    ),
    TodoInput(title: 'Book train tickets', dueDate: daysFromToday(6)),
    const TodoInput(title: 'Try the apple cake from page 40'),
    const TodoInput(title: 'Frame the photo from the dunes'),
  ]) {
    await db.createTodo(todo);
  }
}
