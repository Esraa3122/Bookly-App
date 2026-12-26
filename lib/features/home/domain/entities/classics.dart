import 'book_entity.dart';

class Classic extends BookEntity {
  const Classic(
    this.number,
    String title,
    String author,
    this.genre,
    this.year,
    this.chapters,
    this.blurb,
    this.coverTitle,
  ) : super(
        bookid: 'classic-$number',
        image: 'assets/images/$number.webp',
        title: title,
        authorName: author,
        price: 0,
        rating: null,
      );
  final String number, genre, blurb, coverTitle;
  final int year, chapters;
}

// Keep each Gutenberg number stable across releases. Saved positions use it as an ID.
const classics = [
  Classic(
    '1342',
    'Pride and Prejudice',
    'Jane Austen',
    'Romance',
    1813,
    61,
    'Elizabeth Bennet trusts her first impressions. When the proud Mr Darcy unsettles her family’s world, she has to decide how much of what she believes is true.',
    'Pride and\nPrejudice',
  ),
  Classic(
    '35',
    'The Time Machine',
    'H. G. Wells',
    'Science fiction',
    1895,
    17,
    'A traveller returns to a London dinner party with a strange account of the year 802,701. A world that looks like paradise conceals a second society underground.',
    'The Time\nMachine',
  ),
  Classic(
    '113',
    'The Secret Garden',
    'Frances Hodgson Burnett',
    'Adventure',
    1911,
    27,
    'On the Yorkshire moors, Mary Lennox finds a key to a garden that has been locked for ten years. As the garden grows, so do the friendships she makes there.',
    'The Secret\nGarden',
  ),
  Classic(
    '1661',
    'The Adventures of Sherlock Holmes',
    'Arthur Conan Doyle',
    'Mystery',
    1892,
    12,
    'Follow Dr Watson through twelve cases in Victorian London, from an elusive photograph to a mysterious league of red-headed men.',
    'Sherlock\nHolmes',
  ),
  Classic(
    '84',
    'Frankenstein',
    'Mary Shelley',
    'Gothic fiction',
    1818,
    29,
    'A young scientist discovers how to create life. Abandoned by his maker, his creation searches for companionship and an answer to his isolation.',
    'Frankenstein',
  ),
  Classic(
    '11',
    'Alice’s Adventures in Wonderland',
    'Lewis Carroll',
    'Fantasy',
    1865,
    12,
    'One curious afternoon, Alice follows a white rabbit underground. There, conversations turn into riddles and the rules change at every turn.',
    'Alice in\nWonderland',
  ),
];

Classic? classicFor(String id) =>
    classics.where((b) => b.bookid == id).firstOrNull;
