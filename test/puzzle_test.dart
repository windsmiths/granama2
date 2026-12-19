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
    puzzle.clue = clue;
    puzzle.format = formatFromClue(clue);
    puzzle.letters = letters;
    Puzzle puzzleCopy = puzzle.copy();
    expect(puzzle.clue, clue);
    expect(puzzle.letters, letters);
    expect(puzzle.format, '5-4');
    expect(puzzle.knowns, '__u__e_s_');
    expect(puzzle.key, 'aehossttu');
    expect(puzzle.length, 9);
    expect(puzzle.title, 'has set out (5-4) (19-across)');
    expect(puzzle.isGuardian, true);
    expect(puzzle.clueName, '19-across');
    expect(puzzle.clueText, 'Going west, has set out – a different way?');
    expect(puzzle.puzzleName, 'Guardian Cryptic crossword No 30,103');
    expect(puzzle.puzzleLink, 'https://www.theguardian.com/crosswords/cryptic/30103');
    expect(puzzle.isEmpty, false);
    expect(puzzle.solutionAsString(), '  u  e s ');
    expect(puzzle.solutionAsString(emptyChar: '_'), '__u__e_s_');
    expect(puzzle.toString(omitID: true), puzzleCopy.toString(omitID: true));
    expect(puzzle.toString(), isNot(puzzleCopy.toString()));
    print(puzzle);
  });
}
