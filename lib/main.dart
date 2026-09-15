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
  late void Function(String) _setFormat;

  void parseClue(String clue) {
    puzzle.clue = clue;
    puzzle.format = formatFromClue(clue);
    puzzle.knowns = knownsFromClue(clue);
    puzzle.clueName = nameFromClue(clue);  
    _setFormat(puzzle.format);
  }

  void go() { 
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (context) => const PuzzleSolverRoute()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anagram Setup')),
      body: Column(
        children: <Widget>[
          InputSection(
            builder: (BuildContext context, void Function(String) setText) {},
            title: 'Clue',
            prompt: 'Paste clue here (optional)...',
            onSubmit: parseClue,
            allowMultiline: true,
          ),
          InputSection(
            builder: (BuildContext context, void Function(String) setText) {
              _setFormat = setText;
            },
            title: 'Format',
            prompt: 'Clue format (optional), e.g. 6,3',
          ),
          InputSection(
            builder: (BuildContext context, void Function(String) setText) {},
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

typedef InputSectionBuilder = void Function(
  BuildContext context,
  void Function(String) setText,
);

class InputSection extends StatefulWidget {
  const InputSection({
    super.key,
    required this.title,
    this.prompt,
    this.text = '',
    this.onChange,
    this.onSubmit,
    this.allowMultiline = false,
    required this.builder,
  });

  final InputSectionBuilder builder;
  final String title;
  final String? prompt;
  final String text;
  final bool allowMultiline;
  final void Function(String)? onSubmit;
  final String Function(String)? onChange;

  @override
  State<InputSection> createState() => _InputSectionState();
}

class _InputSectionState extends State<InputSection> {
  late final TextEditingController _textEditingController =
      TextEditingController(text: widget.text);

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

  void setText(String s) {
    _textEditingController.text = s;
  }

  @override
  Widget build(BuildContext context) {
    widget.builder.call(context, setText);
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

class PuzzleSolverRoute extends StatelessWidget {
  const PuzzleSolverRoute({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anagram Solver')),
      body: Column(
        children: <Widget>[
          Row(children: <Widget>[Text('Solution will go here')]),
          Row(children: <Widget>[Text('Anagram will go here')]),
          Center(
            child: Row(
              children: <Widget>[
                ElevatedButton(onPressed: () {}, child: Text('Shuffle')),
                SizedBox(width: 10),
                ElevatedButton(onPressed: () {}, child: Text('Reset')),
              ],
            ),
          ),
          Row(children: <Widget>[Text('Clue will go here')]),
        ],
      ),
    );
  }
}
