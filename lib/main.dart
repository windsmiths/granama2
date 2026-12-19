import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:granama2/puzzle.dart';
import 'package:granama2/settings.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'package:settings_tiles/settings_tiles.dart';

// TODO
// centre puzzle
// Settings sections
// on loss of focus update for clue
// drag letters
// background tile colour
// theme selection

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await settings.load();
  runApp(MaterialApp(title: 'Granama', home: HomePage()));
}

Settings settings = Settings();

class HomePage extends StatefulWidget {
  final List<Puzzle> puzzles = [Puzzle()];

  HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late StreamSubscription _intentSub;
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
              sendShare(value.path);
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
    ReceiveSharingIntent.instance.getInitialMedia().then(
      (values) {
        setState(() {
          if (values.isNotEmpty) {
            SharedMediaFile value = values[0];
            if (value.type == SharedMediaType.text) {
              sendShare(value.path);
            }
          }
          // Tell the library that we are done processing the intent.
          ReceiveSharingIntent.instance.reset();
        });
      },
      onError: (err) {
        print("getInitialMedia error: $err");
      },
    );
  }

  @override
  void dispose() {
    _intentSub.cancel();
    super.dispose();
  }

  void sendShare(String clue) {
    int index = -1;
    for (int i = 0; i < widget.puzzles.length; i++) {
      if (widget.puzzles[i].isEmpty) {
        index = i;
      }
    }
    if (index < 0) {
      index = widget.puzzles.length;
      widget.puzzles.add(Puzzle());
    }
    widget.puzzles[index].clue = clue;
    widget.puzzles[index].format = formatFromClue(clue);
    onTap(index);
  }

  void onTap(int index) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PuzzleSetupPage(puzzle: widget.puzzles[index]),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    const title = 'Anagrams';
    return Scaffold(
      appBar: AppBar(title: const Text(title)),
      body: ListView.builder(
        itemCount: widget.puzzles.length,
        itemBuilder: (context, index) {
          return Dismissible(
            // Each Dismissible must contain a Key. Keys allow Flutter to
            // uniquely identify widgets.
            key: Key('${widget.puzzles[index].id}'),
            // Provide a function that tells the app
            // what to do after an item has been swiped away.
            onDismissed: (direction) {
              // Remove the item from the data source.
              String message = '${widget.puzzles[index].title} dismissed';
              setState(() {
                widget.puzzles.removeAt(index);
              });
              // Then show a snack bar.
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(message)));
            },
            background: Container(
              color: Colors.red,
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.white),
                trailing: Icon(Icons.delete, color: Colors.white),
              ),
            ),
            child: ListTile(
              title: Text('${index + 1}. ${widget.puzzles[index].title}'),
              subtitle: Text(widget.puzzles[index].solutionAsString(emptyChar: '_')),
              onTap: () {
                onTap(index);
              },
              trailing: IconButton(
                icon: Icon(Icons.copy),
                onPressed: () {
                  setState(() {
                    widget.puzzles.add(widget.puzzles[index].copy());
                  });
                },
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            widget.puzzles.add(Puzzle());
          });
        },
        child: Icon(Icons.add),
      ),
    );
  }
}

class TileSettingsSection extends StatefulWidget {
  const TileSettingsSection({
    super.key,
    required this.prefix,
    required this.letter,
    required this.initialUC,
    required this.initialRadiusPC,
    required this.onUC_Change,
    required this.onRadiusPC_Change,
  });

  final String prefix;
  final Letter letter;
  final bool initialUC;
  final double initialRadiusPC;
  final void Function(bool) onUC_Change;
  final void Function(double) onRadiusPC_Change;

  @override
  State<TileSettingsSection> createState() => _TileSettingsSectionState();
}

class _TileSettingsSectionState extends State<TileSettingsSection> {
  void changeUC(bool uc) {
    widget.onUC_Change(uc);
  }

  @override
  Widget build(BuildContext context) {
    return (SettingSection(
      title: Text('${widget.prefix} Letters'),
      tiles: [
        SettingSwitchTile(
          title: const Text('Show as Upper Case'),
          toggled: widget.initialUC,
          icon: Tile(
            letter: widget.letter,
            onTap: (p0) {},
            isSelected: (p0) => false,
          ),
          onChanged: changeUC,
        ),
        SettingSliderTile(
          icon: Tile(
            letter: widget.letter,
            onTap: (p0) {},
            isSelected: (p0) => false,
          ),
          title: Text('Radius'),
          dialogTitle: '${widget.prefix} Tile Radius',
          min: 0,
          max: 100.0,
          initialValue: widget.initialRadiusPC,
          onSubmitted: (value) {
            setState(() {
              widget.onRadiusPC_Change(value);
            });
          },
        ),
      ],
    ));
  }
}

class PuzzleSettingsPage extends StatefulWidget {
  PuzzleSettingsPage({super.key});

  final Letter lockedLetter = Letter(type: LetterType.solution);
  final Letter selectedLetter = Letter(type: LetterType.anagram);
  final Letter solutionLetter = Letter(type: LetterType.solution);
  final Letter anagramLetter = Letter(type: LetterType.anagram);

  @override
  State<PuzzleSettingsPage> createState() => _PuzzleSettingsPageState();
}

class _PuzzleSettingsPageState extends State<PuzzleSettingsPage> {
  @override
  Widget build(BuildContext context) {
    widget.lockedLetter.content = 'a';
    widget.lockedLetter.isLocked = true;
    widget.selectedLetter.content = 'b';
    widget.solutionLetter.content = 'c';
    widget.anagramLetter.content = 'd';
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(settings.inputEdgeInset),
        child: Center(
          child: Column(
            children: [
              SettingSection(
                title: const Text('Options'),
                tiles: [
                  SettingSingleOptionTile(
                    title: Text(
                      'Arrangement - ${arrangementTypeNames[settings.arrangement.index]}',
                    ),
                    initialOption:
                        arrangementTypeNames[settings.arrangement.index],
                    dialogTitle: 'Arrangement',
                    options: arrangementTypeNames,
                    onSubmitted: (value) {
                      setState(() {
                        settings.setArrangement(
                          ArrangementType.values[arrangementTypeNames.indexOf(
                            value,
                          )],
                        );
                      });
                    },
                  ),
                ],
              ),
              SettingSection(
                title: const Text('Colours'),
                tiles: [
                  SettingColorTile(
                    icon: Tile(
                      letter: widget.lockedLetter,
                      onTap: (p0) {},
                      isSelected: (p0) => false,
                    ),
                    title: const Text('Locked colour'),
                    dialogTitle: 'Pick Locked colour',
                    colorPickers: [ColorPickerType.primary],
                    enableOpacity: false,
                    initialColor: settings.lockedColor,
                    onSubmitted: (value) {
                      setState(() {
                        settings.setLockedColor(value);
                      });
                    },
                  ),
                  SettingColorTile(
                    icon: Tile(
                      letter: widget.selectedLetter,
                      onTap: (p0) {},
                      isSelected: (p0) => true,
                    ),
                    title: const Text('Selected colour'),
                    dialogTitle: 'Pick Selected colour',
                    colorPickers: [ColorPickerType.primary],
                    enableOpacity: false,
                    initialColor: settings.selectedColor,
                    onSubmitted: (value) {
                      setState(() {
                        settings.setSelectedColor(value);
                      });
                    },
                  ),
                ],
              ),
              TileSettingsSection(
                prefix: 'Solution',
                letter: widget.solutionLetter,
                initialUC: settings.solutionLettersUC,
                initialRadiusPC: settings.solutionTileRadiusPC,
                onUC_Change: (uc) {
                  setState(() {
                    settings.setSolutionLettersUC(uc);
                  });
                },
                onRadiusPC_Change: (pc) {
                  setState(() {
                    settings.setSolutionTileRadiusPC(pc);
                  });
                },
              ),
              TileSettingsSection(
                prefix: 'Anagram',
                letter: widget.anagramLetter,
                initialUC: settings.anagramLettersUC,
                initialRadiusPC: settings.anagramTileRadiusPC,
                onUC_Change: (uc) {
                  setState(() {
                    settings.setAnagramLettersUC(uc);
                  });
                },
                onRadiusPC_Change: (pc) {
                  setState(() {
                    settings.setAnagramTileRadiusPC(pc);
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PuzzleSetupPage extends StatefulWidget {
  const PuzzleSetupPage({super.key, required this.puzzle});

  final Puzzle puzzle;

  @override
  State<PuzzleSetupPage> createState() => _PuzzleSetupPageState();
}

class _PuzzleSetupPageState extends State<PuzzleSetupPage> {
  final _formatKey = GlobalKey<_InputSectionState>();
  final _clueKey = GlobalKey<_InputSectionState>();
  final _lettersKey = GlobalKey<_InputSectionState>();
  bool initialised = false;
  bool enableGoButton = false;

  void parseClue(String clue) {
    _formatKey.currentState?.text = formatFromClue(clue);
  }

  String getHelperText(String s) {
    int letters = cleanString(s).length;

    if (letters == 0) {
      return '${settings.minNumberOfLetters} or more letters required...';
    }
    if (letters == 1) {
      return '$letters letter, ${settings.minNumberOfLetters} or more required...';
    }
    if (letters < settings.minNumberOfLetters) {
      return '$letters letters, ${settings.minNumberOfLetters} or more required...';
    }
    return '$letters letters';
  }

  bool getEnableGo(String s) {
    int letters = cleanString(s).length;
    return letters >= settings.minNumberOfLetters;
  }

  void save() {
    String clue = _clueKey.currentState!.text;
    String format = _formatKey.currentState!.text;
    String letters = _lettersKey.currentState!.text;
    widget.puzzle.clue = clue;
    widget.puzzle.format = format;
    widget.puzzle.letters = letters;
  }

  void go() {
    String letters = _lettersKey.currentState!.text;
    if (cleanString(letters).isEmpty) return;
    save();
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PuzzleSolverPage(puzzle: widget.puzzle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!initialised) {
      enableGoButton = getEnableGo(widget.puzzle.letters);
      initialised = true;
    }
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (bool didPop, result) async {
        save();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text('Anagram Setup'),
          actions: <Widget>[
            IconButton(
              icon: Icon(Icons.settings),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (context) => PuzzleSettingsPage(),
                  ),
                );
                widget.puzzle.arrangement = settings.arrangement;
                setState(() {});
              },
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward),
              onPressed: enableGoButton ? go : null,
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
                  initialValue: widget.puzzle.clue,
                ),
                InputSection(
                  key: _formatKey,
                  title: 'Format',
                  prompt: 'Clue format (optional), e.g. 6,3',
                  initialValue: widget.puzzle.format,
                ),
                InputSection(
                  key: _lettersKey,
                  title: 'Solution Letters',
                  prompt: 'Solution Letters...',
                  initialValue: widget.puzzle.letters,
                  getHelperText: getHelperText,
                  onChange: (String s) {
                    enableGoButton = getEnableGo(s);
                    setState(() {});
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
      ),
    );
  }
}

class InputSection extends StatefulWidget {
  const InputSection({
    super.key,
    required this.title,
    this.prompt,
    this.initialValue,
    this.getHelperText,
    this.onChange,
    this.onSubmit,
    this.allowMultiline = false,
  });

  final String title;
  final String? prompt;
  final String? initialValue;

  final bool allowMultiline;
  final String Function(String)? getHelperText;
  final void Function(String)? onSubmit;
  final void Function(String)? onChange;

  @override
  State<InputSection> createState() => _InputSectionState();
}

class _InputSectionState extends State<InputSection> {
  // todo mark solution letters as required

  final TextEditingController _textEditingController = TextEditingController();

  String? _helperText;
  bool initialised = false;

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
      _helperText = widget.getHelperText?.call(text);
    });
    widget.onChange?.call(text);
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
    if (!initialised) {
      text = widget.initialValue;
      _helperText = widget.getHelperText?.call(text);
      initialised = true;
    }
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
  State<PuzzleSolverPage> createState() => _PuzzleSolverPageState();
}

class _PuzzleSolverPageState extends State<PuzzleSolverPage> {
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
      widget.puzzle.arrange();
      _selectionID = PuzzleSolverPage.noSelection;
    });
  }

  void copy() async {
    Clipboard.setData(
      ClipboardData(
        text: widget.puzzle.solutionAsString(),
      ),
    );
  }

  bool isSelected(int id) => (id == _selectionID);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Anagram Solver'),
        actions: <Widget>[
          IconButton(
            icon: Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (context) => PuzzleSettingsPage(),
                ),
              );
              widget.puzzle.arrangement = settings.arrangement;
              setState(() {});
            },
          ),
        ],
      ),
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
                      if (!l.isEmpty |
                          (settings.arrangement != ArrangementType.centred))
                        Visibility(
                          visible:
                              !l.isEmpty |
                              (settings.arrangement == ArrangementType.random),
                          maintainSize: true,
                          maintainAnimation: true,
                          maintainState: true,
                          child: Padding(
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
  State<Tile> createState() => _TileState();
}

class _TileState extends State<Tile> {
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
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.all(
            Radius.circular(
              widget.letter.type == LetterType.solution
                  ? settings.solutionTileRadius
                  : settings.anagramTileRadius,
            ),
          ),
          color: widget.letter.isLocked
              ? settings.lockedColor
              : (widget.isSelected(widget.letter.id)
                    ? settings.selectedColor
                    : Colors.white),
        ),
        child: Center(
          child: Text(
            widget.letter.type == LetterType.solution
                ? settings.solutionLettersUC
                      ? widget.letter.content.toUpperCase()
                      : widget.letter.content.toLowerCase()
                : settings.anagramLettersUC
                ? widget.letter.content.toUpperCase()
                : widget.letter.content.toLowerCase(),
          ),
        ),
      ),
    );
  }
}
