// Import the test package and Counter class
import 'package:granama2/puzzle.dart';
import 'package:test/test.dart';

void main() {
  test('Basic Puzzle test', () {
    final puzzle = Puzzle();
    final String clue =
        "I need help with Guardian Cryptic crossword No 30,103\n\n"
        "19-across: Going west, has set out – a different way? (5-4)\n\n"
        "I currently have __U__E_S_\n\n"
        "https://www.theguardian.com/crosswords/cryptic/30103";
    final String letters = 'has set out';
    puzzle.setClue(clue);
    puzzle.setLetters(letters);
    expect(puzzle.letters, letters);
    expect(puzzle.format, '5-4');
    expect(puzzle.clue, clue);
    expect(puzzle.knowns, '__u__e_s_');
    expect(puzzle.key, 'aehossttu');
    expect(puzzle.clueName, '19-across');
    expect(puzzle.title, '19-across: has set out');

    print(puzzle);
  });
}
