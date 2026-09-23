import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:granama2/puzzle.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

void main() {
  runApp(const MaterialApp(title: 'Granama', home: PuzzleSetupPage()));
}

class Settings {
  double inputEdgeInset = 8;
  double setupRowSpacing = 5;
  double solverColumnSpacing = 10;
  double solverRowSpacing = 10;
  double tileSize = 40;
  double tilePadding = 2.5;
  Color selectionColor = Colors.yellow;
  Color lockedColor = Colors.green;
}

Settings settings = Settings();

class PuzzleSetupPage extends StatefulWidget {
  const PuzzleSetupPage({super.key});
  @override
  State<PuzzleSetupPage> createState() => PuzzleSetupPageState();
}

class PuzzleSetupPageState extends State<PuzzleSetupPage> {

  late StreamSubscription _intentSub;
  final Puzzle puzzle = Puzzle();

  final _formatKey = GlobalKey<_InputSectionState>();
  final _clueKey = GlobalKey<_InputSectionState>();
  final _lettersKey = GlobalKey<_InputSectionState>();
  bool enableGoButton = false;

    @override
  void initState() {
    super.initState();

    // Listen to media sharing coming from outside the app while the app is in  memory.
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen((values) {
      setState(() {
        if (values.isNotEmpty) {
          SharedMediaFile value = values[0];
          if (value.type == SharedMediaType.text) {
            _clueKey.currentState!.text = value.path;
            _clueKey.currentState!._onSubmit();
          }
        }
        // Tell the library that we are done processing the intent.
        ReceiveSharingIntent.instance.reset();
      });
    }, onError: (err) {
      print("getIntentDataStream error: $err");
    });

    // Get the media sharing coming from outside the app while the app is closed.
    ReceiveSharingIntent.instance.getInitialMedia().then((values) {
      setState(() {
        if (values.isNotEmpty) {
          SharedMediaFile value = values[0];
          if (value.type == SharedMediaType.text) {
            _clueKey.currentState!.text = value.path;
            _clueKey.currentState!._onSubmit();
          }
        }
        // Tell the library that we are done processing the intent.
        ReceiveSharingIntent.instance.reset();
      });
    });
  }

  @override
  void dispose() {
    _intentSub.cancel();
    super.dispose();
  }

  void parseClue(String clue) {
    _formatKey.currentState?.text = formatFromClue(clue);
  }

  void go() {
    String clue = _clueKey.currentState!.text;
    String format = _formatKey.currentState!.text;
    String letters = _lettersKey.currentState!.text;

    if (cleanString(letters).isEmpty) return;
    puzzle.clue = clue;
    puzzle.format = format;
    puzzle.letters = letters;
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PuzzleSolverPage(puzzle: puzzle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text('Anagram Setup')),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(right: settings.inputEdgeInset),
          child: Column(
            spacing: settings.setupRowSpacing,
            children: <Widget>[
              InputSection(
                key: _clueKey,
                title: 'Clue',
                prompt: 'Paste clue here (optional)...',
                onSubmit: parseClue,
                allowMultiline: true,
              ),
              InputSection(
                key: _formatKey,
                title: 'Format',
                prompt: 'Clue format (optional), e.g. 6,3',
              ),
              InputSection(
                key: _lettersKey,
                title: 'Solution Letters',
                prompt: 'Solution Letters...',
                onChange: (String s) {
                  int letters = cleanString(s).length;
                  setState(() {
                    enableGoButton = letters > 2;
                  });
                  if (letters == 0) return '';
                  if (letters == 1) return '1 letter';
                  return '$letters letters';
                },
              ),
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: enableGoButton? go: null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InputSection extends StatefulWidget {
  const InputSection({
    super.key,
    required this.title,
    this.prompt,
    this.onChange,
    this.onSubmit,
    this.allowMultiline = false,
  });

  final String title;
  final String? prompt;

  final bool allowMultiline;
  final void Function(String)? onSubmit;
  final String Function(String)? onChange;

  @override
  State<InputSection> createState() => _InputSectionState();
}

class _InputSectionState extends State<InputSection> {
  // todo improve layout
  // disable go button
  // mark solution letters as required

  final TextEditingController _textEditingController = TextEditingController();

  String? _helperText;

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  void _onSubmit() {
    widget.onSubmit?.call(_textEditingController.text.trim());
  }

  void _onChanged() {
    setState(() {
      _helperText = widget.onChange?.call(_textEditingController.text);
    });
  }

  void _clear() {
    _textEditingController.clear();
    _onChanged();
  }

  void _paste() async {
    ClipboardData? cdata = await Clipboard.getData(Clipboard.kTextPlain);
    if (cdata != null) _textEditingController.text = cdata.text!;
    _onChanged();
    _onSubmit();
  }

  set text(String? s) {
    _textEditingController.text = s!;
  }

  String get text {
    return _textEditingController.text;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(settings.inputEdgeInset),
                child: TextField(
                  maxLines: widget.allowMultiline ? null : 1,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: widget.prompt,
                    helperText: _helperText,
                    labelText: widget.title,
                    border: OutlineInputBorder(),
                  ),
                  controller: _textEditingController,
                  onSubmitted: (input) {
                    _onSubmit();
                  },
                  onChanged: (input) {
                    _onChanged();
                  },
                ),
              ),
            ),
            Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.content_paste_go),
                      onPressed: _paste,
                    ),
                    IconButton(
                      icon: const Icon(Icons.cancel_rounded),
                      onPressed: _clear,
                    ),
                  ],
                ),
                widget.allowMultiline
                    ? Align(
                        alignment: Alignment.centerRight,
                        widthFactor: 2,
                        child: IconButton(
                          icon: const Icon(Icons.keyboard_return),
                          onPressed: _onSubmit,
                        ),
                      )
                    : Container(),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class PuzzleSolverPage extends StatefulWidget {
  const PuzzleSolverPage({super.key, required this.puzzle});

  final Puzzle puzzle;
  static const int noSelection = -1;

  @override
  State<PuzzleSolverPage> createState() => PuzzleSolverPageState();
}

class PuzzleSolverPageState extends State<PuzzleSolverPage> {
  int _selectionID = PuzzleSolverPage.noSelection;

  void onLetterTap(Letter letter) {
    setState(() {
      if (letter.isLocked) return;
      int id = letter.id;
      if (_selectionID == PuzzleSolverPage.noSelection) {
        _selectionID = id;
        return;
      }
      if (_selectionID != id) {
        widget.puzzle.swapLettersByID(id, _selectionID);
      } else {
        if (letter.type == LetterType.solution) {
          widget.puzzle.dropLetter(letter);
        }
      }
      _selectionID = PuzzleSolverPage.noSelection;
    });
  }

  void copy() async {
    Clipboard.setData(
      ClipboardData(
        text: widget.puzzle.lettersAsString(widget.puzzle.solutionLetters),
      ),
    );
  }

  bool isSelected(int id) => (id == _selectionID);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(title: const Text('Anagram Solver')),
      body: SingleChildScrollView(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Padding(
            padding: EdgeInsets.all(settings.inputEdgeInset),
            child: Column(
              spacing: settings.solverRowSpacing,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 0; i < widget.puzzle.length; i++)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: settings.tilePadding,
                          vertical: settings.tilePadding,
                        ),
                        child: Row(
                          children: <Widget>[
                            Tile(
                              letter: widget.puzzle.solutionLetters[i],
                              onTap: onLetterTap,
                              isSelected: isSelected,
                            ),
                            () {
                              int f = widget.puzzle.formatPositions.indexOf(i);
                              if (f < 0) return Container();
                              return Padding(
                                padding: EdgeInsets.only(
                                  left: settings.tilePadding * 2,
                                ),
                                child: Text(
                                  widget.puzzle.formatLetters[f] ?? '',
                                ),
                              );
                            }(),
                          ],
                        ),
                      ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (var l in widget.puzzle.anagramLetters)
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: settings.tilePadding,
                          vertical: settings.tilePadding,
                        ),
                        child: Tile(
                          letter: l,
                          onTap: onLetterTap,
                          isSelected: isSelected,
                        ),
                      ),
                  ],
                ),
                Center(
                  child: Row(
                    spacing: settings.solverColumnSpacing,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            widget.puzzle.shuffle();
                          });
                        },
                        child: Text('Shuffle'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            widget.puzzle.reset();
                          });
                        },
                        child: Text('Reset'),
                      ),
                      ElevatedButton(onPressed: copy, child: Text('Copy')),
                    ],
                  ),
                ),
                widget.puzzle.isGuardian
                    ? Text(
                        '${widget.puzzle.clueName}:\n${widget.puzzle.clueTextWithFormat}\n${widget.puzzle.puzzleName}',
                      )
                    : Text(widget.puzzle.clue, maxLines: null),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Tile extends StatefulWidget {
  const Tile({
    super.key,
    required this.letter,
    required this.onTap,
    required this.isSelected,
  });

  final Letter letter;
  final void Function(Letter) onTap;
  final bool Function(int) isSelected;

  @override
  State<Tile> createState() => TileState();
}

class TileState extends State<Tile> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onTap(widget.letter);
      },
      onLongPress: () {
        setState(() {
          widget.letter.isLocked = !widget.letter.isLocked;
        });
      },
      child: Container(
        height: settings.tileSize,
        width: settings.tileSize,
        decoration: BoxDecoration(
          border: Border.all(
            color: (widget.letter.type == LetterType.solution)
                ? Colors.grey.shade300
                : Colors.white,
          ),
          color: widget.letter.isLocked
              ? settings.lockedColor
              : (widget.isSelected(widget.letter.id)
                    ? settings.selectionColor
                    : Colors.white),
        ),
        child: Center(child: Text(widget.letter.content.toUpperCase())),
      ),
    );
  }
}
