import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:granama2/puzzle.dart';

void main() {
  runApp(const MaterialApp(title: 'Granama', home: PuzzleSetupRoute()));
}

class PuzzleSetupRoute extends StatefulWidget {
  const PuzzleSetupRoute({super.key});
  @override
  State<PuzzleSetupRoute> createState() => PuzzleSetupRouteState();
}

class PuzzleSetupRouteState extends State<PuzzleSetupRoute> {
  final Puzzle puzzle = Puzzle();

  final _formatKey = GlobalKey<_InputSectionState>();
  final _clueKey = GlobalKey<_InputSectionState>();
  final _lettersKey = GlobalKey<_InputSectionState>();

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
        builder: (context) => PuzzleSolverRoute(puzzle: puzzle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anagram Setup')),
      body: Column(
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
              if (letters == 0) return '';
              if (letters == 1) return '1 letter';
              return '$letters letters';
            },
          ),
          IconButton(icon: const Icon(Icons.next_plan), onPressed: go),
        ],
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
        Text(widget.title),
        Row(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  maxLines: widget.allowMultiline ? null : 1,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: widget.prompt,
                    helperText: _helperText,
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
            widget.allowMultiline
                ? IconButton(
                    icon: const Icon(Icons.keyboard_return),
                    onPressed: _onSubmit,
                  )
                : Container(),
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
      ],
    );
  }
}

class PuzzleSolverRoute extends StatefulWidget {
  const PuzzleSolverRoute({super.key, required this.puzzle});

  final Puzzle puzzle;
  @override
  State<PuzzleSolverRoute> createState() => PuzzleSolverRouteState();
}

class PuzzleSolverRouteState extends State<PuzzleSolverRoute> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anagram Solver')),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                for (var l in widget.puzzle.solutionLetters)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2.5,
                      vertical: 2.5,
                    ),
                    child: Text(l.content),
                  ),
              ],
            ),
            Row(
              children: <Widget>[
                for (var l in widget.puzzle.anagramLetters)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2.5,
                      vertical: 2.5,
                    ),
                    child: Text(l.content),
                  ),
              ],
            ),
            Center(
              child: Row(
                children: <Widget>[
                  ElevatedButton(onPressed: () {}, child: Text('Shuffle')),
                  SizedBox(width: 10),
                  ElevatedButton(onPressed: () {}, child: Text('Reset')),
                ],
              ),
            ),
            Text('Clue'),
            Text(widget.puzzle.clue),
          ],
        ),
      ),
    );
  }
}
