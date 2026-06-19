import 'game_types.dart';

const schoolSortGame = SortGameData(
  title: 'Sort school items',
  titleUz: 'Buyumlarni joylashtiring',
  categories: [
    SortCategory(
      id: 'classroom',
      label: 'Classroom',
      labelUz: 'Sinf xonasi',
      emoji: '🏫',
    ),
    SortCategory(
      id: 'backpack',
      label: 'Backpack',
      labelUz: 'Sumka',
      emoji: '🎒',
    ),
    SortCategory(
      id: 'outside',
      label: 'Outside',
      labelUz: 'Tashqarida',
      emoji: '🌳',
    ),
  ],
  items: [
    SortItem(english: 'Blackboard', emoji: '🧑‍🏫', correctCategory: 'classroom'),
    SortItem(english: 'Desk', emoji: '🪑', correctCategory: 'classroom'),
    SortItem(english: 'Book', emoji: '📕', correctCategory: 'backpack'),
    SortItem(english: 'Pencil', emoji: '✏️', correctCategory: 'backpack'),
    SortItem(english: 'Pen', emoji: '🖊️', correctCategory: 'backpack'),
    SortItem(english: 'Tree', emoji: '🌳', correctCategory: 'outside'),
    SortItem(english: 'Bicycle', emoji: '🚲', correctCategory: 'outside'),
    SortItem(english: 'Teacher', emoji: '👩‍🏫', correctCategory: 'classroom'),
  ],
);
