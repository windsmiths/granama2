import 'dart:async';

import 'package:flutter_color_picker_plus/flutter_color_picker_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:granama2/puzzle.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:settings_ui/settings_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await settings.load();
  runApp(const MaterialApp(title: 'Granama', home: PuzzleSetupPage()));
}

class Settings {
  Future<void> load() async {
    int color;
    int uc;
    color = await _loadInt('selectionColor', _selectionColor.toARGB32());
    _selectionColor = Color(color);
    color = await _loadInt('lockedColor', _lockedColor.toARGB32());
    _lockedColor = Color(color);
    uc = await _loadInt('solutionLettersUC', _solutionLettersUC?1:0);
    _solutionLettersUC = uc !=0;
    uc = await _loadInt('puzzleLettersUC', _puzzleLettersUC?1:0);
    _puzzleLettersUC = uc !=0;
  }

  Future<int> _loadInt(String key, int defaultValue) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(key) ?? defaultValue;
  }

  Future<void> _saveInt(String key, int value) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setInt(key, value);
  }

  final double inputEdgeInset = 8;
  final double setupRowSpacing = 5;
  final double solverColumnSpacing = 10;
  final double solverRowSpacing = 10;
  final double tileSize = 40;
  final double tilePadding = 2.5;
  Color _selectionColor = Colors.yellow;
  Color _lockedColor = Colors.green;
  bool _solutionLettersUC = true;
  bool _puzzleLettersUC = true;

  Color get selectionColor => _selectionColor;
  void setSelectionColor(Color color) async {
    _selectionColor = color;
    await _saveInt('selectionColor', color.toARGB32());
  }

  Color get lockedColor => _lockedColor;
  void setLockedColor(Color color) async {
    _lockedColor = color;
    await _saveInt('lockedColor', color.toARGB32());
  }

  bool get puzzleLettersUC => _puzzleLettersUC;
  void setPuzzleLettersUC(bool uc) async {
    _puzzleLettersUC = uc;
    await _saveInt('puzzleLettersUC', uc?1:0);
  }

  bool get solutionLettersUC => _solutionLettersUC;
  void setSolutionLettersUC(bool uc) async {
    _solutionLettersUC = uc;
    await _saveInt('setSolutionLettersUC', uc?1:0);
  }
}

Settings settings = Settings();

class ColorPickerScreen extends StatefulWidget {
  const ColorPickerScreen({
    super.key,
    this.title = 'Pick Colour...',
    required this.initialColor,
    required this.onChange,
  });
  final String title;
  final Color initialColor;
  final void Function(Color) onChange;

  @override
  State<ColorPickerScreen> createState() => _ColorPickerScreenState();
}

class _ColorPickerScreenState extends State<ColorPickerScreen> {
  void changeColor(Color color) {
    if (color != widget.initialColor) {
      widget.onChange(color);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Center(
        child: MaterialPicker(
          pickerColor: widget.initialColor,
          onColorChanged: changeColor,
        ),
      ),
    );
  }
}

class PuzzleSettingsScreen extends StatefulWidget {
  PuzzleSettingsScreen({super.key, required Settings settings});

  late final Settings settings;
  final Letter lockedLetter = Letter(type: LetterType.solution);
  final Letter selectedLetter = Letter(type: LetterType.anagram);
  final Letter solutionLetter = Letter(type: LetterType.solution);
  final Letter anagramLetter = Letter(type: LetterType.anagram);

  @override
  State<PuzzleSettingsScreen> createState() => _PuzzleSettingsScreenState();
}

class _PuzzleSettingsScreenState extends State<PuzzleSettingsScreen> {
  @override
  Widget build(BuildContext context) {
    widget.lockedLetter.content = 'a';
    widget.lockedLetter.isLocked = true;
    widget.selectedLetter.content = 'b';
    widget.solutionLetter.content = 'c';
    widget.anagramLetter.content = 'd';
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SettingsList(
        sections: [
          SettingsSection(
            title: const Text('Appearance'),
            tiles: [
              SettingsTile(
                leading: Tile(
                  letter: widget.lockedLetter,
                  onTap: (p0) {},
                  isSelected: (p0) => false,
                ),
                title: const Text('Locked colour'),
                onPressed: (context) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => ColorPickerScreen(
                        title: 'Pick colour for locked letters...',
                        initialColor: settings.lockedColor,
                        onChange: (p0) {
                          setState(() {
                            settings.setLockedColor(p0);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
              SettingsTile(
                leading: Tile(
                  letter: widget.selectedLetter,
                  onTap: (p0) {},
                  isSelected: (p0) => true,
                ),
                title: const Text('Selection colour'),
                onPressed: (context) {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => ColorPickerScreen(
                        title: 'Pick colour for selected letters...',
                        initialColor: settings.selectionColor,
                        onChange: (p0) {
                          setState(() {
                            settings.setSelectionColor(p0);
                          });
                        },
                      ),
                    ),
                  );
                },
              ),

              SettingsTile.switchTile(
                title: const Text('Show solution letters as UC'),
                initialValue: settings.solutionLettersUC,
                leading: Tile(
                  letter: widget.solutionLetter,
                  onTap: (p0) {},
                  isSelected: (p0) => false,
                ),
                onToggle: (value){
                    setState(() {settings.setSolutionLettersUC(value);});},
              ),
              SettingsTile.switchTile(
                title: const Text('Show puzzle letters as UC'),
                initialValue: settings.puzzleLettersUC,
                leading: Tile(
                  letter: widget.anagramLetter,
                  onTap: (p0) {},
                  isSelected: (p0) => false,
                ),
                onToggle: (value){
                  setState(() {settings.setPuzzleLettersUC(value);});},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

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
    _intentSub = ReceiveSharingIntent.instance.getMediaStream().listen(
      (values) {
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
      },
      onError: (err) {
        print("getIntentDataStream error: $err");
      },
    );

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
      appBar: AppBar(
        title: const Text('Anagram Setup'),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) =>
                      PuzzleSettingsScreen(settings: settings),
                ),
              );
            },
          ),
        ],
      ),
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
                  onPressed: enableGoButton ? go : null,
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
  // todo mark solution letters as required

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
        child: Center(
          child: Text(
            widget.letter.type == LetterType.solution
                ? settings.solutionLettersUC
                      ? widget.letter.content.toUpperCase()
                      : widget.letter.content.toLowerCase()
                : settings.puzzleLettersUC
                ? widget.letter.content.toUpperCase()
                : widget.letter.content.toLowerCase(),
          ),
        ),
      ),
    );
  }
}
