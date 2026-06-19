import 'game_types.dart';

const houseSortGame = SortGameData(
  title: 'Put items in correct rooms',
  titleUz: 'Buyumlarni to\'g\'ri xonalarga qo\'ying',
  categories: [
    SortCategory(
      id: 'bedroom',
      label: 'Bedroom',
      labelUz: 'Yotoqxona',
      emoji: '🛏️',
    ),
    SortCategory(
      id: 'kitchen',
      label: 'Kitchen',
      labelUz: 'Oshxona',
      emoji: '🍳',
    ),
    SortCategory(
      id: 'bathroom',
      label: 'Bathroom',
      labelUz: 'Hammom',
      emoji: '🛁',
    ),
  ],
  items: [
    SortItem(english: 'Bed', emoji: '🛏️', correctCategory: 'bedroom'),
    SortItem(english: 'Pillow', emoji: '🛌', correctCategory: 'bedroom'),
    SortItem(english: 'Stove', emoji: '🍳', correctCategory: 'kitchen'),
    SortItem(english: 'Fridge', emoji: '🧊', correctCategory: 'kitchen'),
    SortItem(english: 'Plate', emoji: '🍽️', correctCategory: 'kitchen'),
    SortItem(english: 'Shower', emoji: '🚿', correctCategory: 'bathroom'),
    SortItem(english: 'Toilet', emoji: '🚽', correctCategory: 'bathroom'),
    SortItem(english: 'Soap', emoji: '🧼', correctCategory: 'bathroom'),
  ],
);
