import 'dart:math';

class Puzzle {
  Puzzle() {
    noOfInstances++;
    id = noOfInstances;
  }

  static int noOfInstances = 0;
  int id = 0;
  String _letters = '';
  String _format = '';
  String _clue = '';
  String knowns = '';
  String key = '';
  String clueName = '';
  String clueText = '';
  String puzzleLink = '';
  String puzzleName = '';

  ArrangementType arrangement = ArrangementType.alignedWithSolution;

  List<Letter> anagramLetters = [];
  List<Letter> solutionLetters = [];

  List<int?> formatPositions = [];
  List<String?> formatLetters = [];

  Puzzle copy() {
    Puzzle destination = Puzzle();
    destination._letters = _letters;
    destination._format = _format;
    destination._clue = _clue;
    destination.knowns = knowns;
    destination.key = key;
    destination.clueName = clueName;
    destination.clueText = clueText;
    destination.puzzleLink = puzzleLink;
    destination.puzzleName = puzzleName;
    destination.arrangement = arrangement;
    for (int i = 0; i < anagramLetters.length; i++) {
      destination.anagramLetters.add(anagramLetters[i].copy());
    }
    for (int i = 0; i < solutionLetters.length; i++) {
      destination.solutionLetters.add(solutionLetters[i].copy());
    }
    destination.formatPositions = List.from(formatPositions);
    destination.formatLetters = List.from(formatLetters);
    return destination;
  }

  set letters(String letters) {
    String newKey = sortString(cleanString(letters));
    if (newKey == key) {
      setLocks();
      return;
    }
    _letters = letters.trim();
    key = newKey;
    initialise();
  }

  String get letters => _letters;

  set clue(String clue) {
    _clue = clue.trim();
    knowns = knownsFromClue(clue).toLowerCase();
    clueName = nameFromClue(clue);
    clueText = clueTextFromClue(clue);
    puzzleLink = puzzleLinkFromClue(clue);
    puzzleName = puzzleNameFromClue(clue);
  }

  String get clue => _clue;

  set format(String format) {
    _format = format.trim();
    Iterable<RegExpMatch> matches = formatStringMatcher(_format);
    int noOfLetters;
    int position = -1;
    formatPositions = [];
    formatLetters = [];
    for (RegExpMatch m in matches) {
      try {
        noOfLetters = int.parse(m.group(1) ?? '');
      } catch (ex) {
        continue;
      }
      position += noOfLetters;
      formatPositions.add(position);
      formatLetters.add(m.group(2) == ',' ? ' ' : m.group(2));
    }
  }

  String get format => _format;

  String get title {
    if (isEmpty) {
      return 'Empty Puzzle';
    }
    String title = letters.isNotEmpty ? '${letters.trim()} ' : 'No Letters ';
    if (format.isNotEmpty) {
      title += '(${format.trim()}) ';
    }
    if (clueName.isNotEmpty) {
      title += '(${clueName.trim()}) ';
    }
    return title.trim();
  }

  String get fullClueInfo => '$clueName: $clueText ($format)';

  String get clueTextWithFormat => '$clueText ($format)';

  bool get isGuardian => puzzleName.contains('Guardian');

  bool get isEmpty => _letters == '' && _format == '' && _clue == '';

  int get length => key.length;

  String solutionAsString({String emptyChar = ' '}) =>
      _lettersAsString(solutionLetters, emptyChar: emptyChar);

  void initialise() {
    int i;
    anagramLetters = [];
    solutionLetters = [];
    for (i = 0; i < length; i++) {
      anagramLetters.add(Letter(type: LetterType.anagram));
      anagramLetters[i].content = key[i];
    }
    for (i = 0; i < length; i++) {
      solutionLetters.add(Letter(type: LetterType.solution));
    }
    setLocks();
  }

  void setLocks() {
    String known, letter;
    for (int i = 0; i < knowns.length && i < length; i++) {
      letter = solutionLetters[i].content;
      known = knowns[i];
      // if it's not a character, skip...
      if (known.compareTo('a') < 0 || known.compareTo('z') > 0) {
        continue;
      }
      // if it's not one of our, letters, skip...
      if (!key.contains(known)) {
        continue;
      }
      // if it's a match, just lock...
      if (known == letter) {
        solutionLetters[i].isLocked = true;
        continue;
      }
      // if it's not empty, drop letter if we will need it and unlock...
      if (letter != Letter.emptyLetter) {
        if (findFirstLetter(anagramLetters, known) == null) {
          if (knowns.substring(i + 1).contains(letter)) {
            dropLetter(solutionLetters[i]);
          }
        }
        solutionLetters[i].isLocked = false;
        continue;
      }
      // swap in the letter and lock...
      swapLetters(solutionLetters[i], findFirstLetter(anagramLetters, known));
      solutionLetters[i].isLocked = true;
    }
    arrange();
  }

  void reset() {
    String lockedLetters = '';
    for (int i = 0; i < length; i++) {
      anagramLetters[i].content = key[i];
      if (solutionLetters[i].isLocked) {
        lockedLetters += solutionLetters[i].content;
      } else {
        solutionLetters[i].content = Letter.emptyLetter;
      }
    }
    for (int j = 0; j < lockedLetters.length; j++) {
      for (int i = 0; i < length; i++) {
        if (anagramLetters[i].content == lockedLetters[j]) {
          anagramLetters[i].content = Letter.emptyLetter;
          break;
        }
      }
    }
    arrange();
  }

  void shuffle() {
    int i, j;
    Random random = Random();
    for (i = length - 1; i > 0; i--) {
      j = random.nextInt(i);
      swapLetters(anagramLetters[i], anagramLetters[j]);
    }
    arrange();
  }

  void arrange() {
    switch (arrangement) {
      case ArrangementType.random:
        return;
      case ArrangementType.centred:
        for (int i = 0; i < length - 1; i++) {
          if (anagramLetters[i].isEmpty) {
            int? j = findIndexOfFirstNonEmptyLetter(
              anagramLetters,
              reverse: true,
            );
            if (j == null) return;
            if (j < i) return;
            swapLetters(anagramLetters[i], anagramLetters[j]);
          }
        }
      case ArrangementType.alignedWithSolution:
        for (int i = 0; i < length; i++) {
          if (solutionLetters[i].isEmpty) {
            if (anagramLetters[i].isEmpty) {
              Letter? l = findFirstNonEmptyLetter(
                anagramLetters,
                reverse: true,
              );
              swapLetters(anagramLetters[i], l);
            }
          } else {
            if (!anagramLetters[i].isEmpty) {
              Letter? l = findFirstEmptyLetter(anagramLetters, reverse: true);
              swapLetters(anagramLetters[i], l);
            }
          }
        }
    }
  }

  String _lettersAsString(List<Letter> letters, {String emptyChar = ' '}) {
    String str = '';
    for (int i = 0; i < letters.length; i++) {
      str += letters[i].content;
    }
    str = str.replaceAll(Letter.emptyLetter, emptyChar);
    return str;
  }

  int numberOfEmptyLetters() {
    int count = 0;
    for (int i = 0; i < length; i++) {
      if (solutionLetters[i].isEmpty) {
        count++;
      }
    }
    return count;
  }

  Letter? findFirstLetter(
    List<Letter> letters,
    String letter, {
    bool reverse = false,
  }) {
    for (int i = 0; i < length; i++) {
      int j = reverse ? length - 1 - i : i;
      if (letters[j].content == letter) return letters[j];
    }
    return null;
  }

  Letter? findFirstEmptyLetter(List<Letter> letters, {bool reverse = false}) =>
      findFirstLetter(letters, Letter.emptyLetter, reverse: reverse);

  int? findIndexOfFirstNonEmptyLetter(
    List<Letter> letters, {
    bool reverse = false,
  }) {
    for (int i = 0; i < length; i++) {
      int j = reverse ? length - 1 - i : i;
      if (letters[j].content != Letter.emptyLetter) return j;
    }
    return null;
  }

  Letter? findFirstNonEmptyLetter(
    List<Letter> letters, {
    bool reverse = false,
  }) {
    int? i = findIndexOfFirstNonEmptyLetter(letters, reverse: reverse);
    return i == null ? null : letters[i];
  }

  Letter? findLetterByID(int id) {
    for (int i = 0; i < length; i++) {
      if (solutionLetters[i].id == id) return solutionLetters[i];
      if (anagramLetters[i].id == id) return anagramLetters[i];
    }
    return null;
  }

  void swapLettersByID(int id1, int id2) {
    Letter? letter1 = findLetterByID(id1);
    Letter? letter2 = findLetterByID(id2);
    swapLetters(letter1, letter2);
  }

  void swapLetters(Letter? letter1, Letter? letter2) {
    if (letter1 == null || letter2 == null) return;
    if (letter1.isLocked || letter2.isLocked) return;
    int lettersToPlaceBefore = numberOfEmptyLetters();
    String s = letter1.content;
    letter1.content = letter2.content;
    letter2.content = s;
    // fill in last letter if there were 2 and there is now 1 letter to place
    if ((lettersToPlaceBefore == 2) & (numberOfEmptyLetters() == 1)) {
      swapLetters(
        findFirstNonEmptyLetter(anagramLetters),
        findFirstEmptyLetter(solutionLetters),
      );
    }
  }

  void dropLetter(Letter? letter) {
    if (letter == null) return;
    if (letter.isLocked) return;
    if (letter.type != LetterType.solution) return;
    swapLetters(letter, findFirstLetter(anagramLetters, Letter.emptyLetter));
  }

  String _lettersToString(List<Letter> letters, {bool omitID = false}) {
    String s = '';
    for (int i = 0; i < letters.length; i++) {
      s += letters[i].toString(omitID: omitID);
    }
    return s;
  }

  @override
  String toString({bool omitID = false}) =>
      'Puzzle[\n'
      'id=${omitID ? '-' : id},\n'
      'isEmpty=$isEmpty\n'
      'clue=$clue\n'
      'letters=$letters\n'
      'format=$format\n'
      'knowns=$knowns\n'
      'key=$key\n'
      'length=$length\n'
      'title=$title\n'
      'isGuardian=$isGuardian\n'
      'clueName=$clueName\n'
      'clueText=$clueText\n'
      'puzzleName=$puzzleName\n'
      'puzzleLink=$puzzleLink\n'
      'anagramLetters=\n${_lettersToString(anagramLetters, omitID: omitID)}\n'
      'solutionLetters=\n${_lettersToString(solutionLetters, omitID: omitID)}\n'
      ']';
}

class Letter {
  Letter({required this.type}) {
    id = noOfInstances;
    noOfInstances++;
  }

  static const String emptyLetter = ' ';
  static int noOfInstances = 0;
  late final LetterType type;

  String content = emptyLetter;
  bool _isLocked = false;
  late final int id;

  Letter copy() {
    Letter destination = Letter(type: type);
    destination.content = content;
    destination._isLocked = _isLocked;
    return destination;
  }

  bool get isLocked => _isLocked;

  set isLocked(bool lock) {
    _isLocked = false;
    if (!lock) return;
    if (type != LetterType.solution) return;
    if (isEmpty) return;
    _isLocked = true;
  }

  bool get isEmpty => content == emptyLetter;

  @override
  String toString({bool omitID = false}) =>
      'Letter['
      'type=$type, '
      'id=${omitID ? '-' : id}, '
      'content=$content, '
      'isLocked=$isLocked'
      ']\n';
}

enum LetterType { anagram, solution, seperator }

enum ArrangementType { random, centred, alignedWithSolution }

const arrangementTypeNames = ['Random', 'Centred', 'Align with Solution'];

String cleanString(String str) {
  // Strip out blanks and convert to LC
  String preprocessedMessage = str.replaceAll(RegExp('[^a-zA-Z]'), '');
  return preprocessedMessage.toLowerCase();
}

String sortString(String str) {
  List list = [];
  String char, sortedStr = '';

  for (var i = 0; i < str.length; i++) {
    list.add(str[i]);
  }
  list.sort();
  for (char in list) {
    sortedStr += char;
  }
  return sortedStr;
}

String extractMatch(String re, String str) {
  {
    RegExp pattern = RegExp(re, multiLine: true);
    String? result;
    if (pattern.hasMatch(str)) {
      result = pattern.firstMatch(str)!.group(1);
    }
    return result?.trim() ?? '';
  }
}

String formatFromClue(String clue) =>
    extractMatch(r'\(([0-9, \/\\-]+)\)', clue);

String knownsFromClue(String clue) =>
    extractMatch(r'^I currently have ([A-Za-z_]+)$', clue);

String nameFromClue(String clue) => extractMatch(r'^([0-9]+-[A-Za-z]+):', clue);

String clueTextFromClue(String clue) =>
    extractMatch(r'^[0-9]+-[A-Za-z]+:(.+)\(', clue);

String puzzleNameFromClue(String clue) =>
    extractMatch(r'^I need help with (.+)$', clue);

String puzzleLinkFromClue(String clue) =>
    extractMatch(r'^(https:\/\/.+)$', clue);

Iterable<RegExpMatch> formatStringMatcher(String format) {
  RegExp pattern = RegExp(r'([0-9]+)([ ,\/\\-])[ ,\/\\-]*');
  return pattern.allMatches(format);
}
