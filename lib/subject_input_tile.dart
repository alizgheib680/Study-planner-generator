import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'subject.dart';

typedef OnSubjectChanged = void Function(SubjectModel updated);
typedef OnDelete = void Function(String id);

class SubjectInputTile extends StatefulWidget {
  final SubjectModel subject;
  final OnSubjectChanged onChanged;
  final OnDelete onDelete;

  const SubjectInputTile({
    Key? key,
    required this.subject,
    required this.onChanged,
    required this.onDelete,
  }) : super(key: key);

  @override
  _SubjectInputTileState createState() => _SubjectInputTileState();
}

class _SubjectInputTileState extends State<SubjectInputTile> {
  late TextEditingController _nameController;
  late SubjectModel _local;

  @override
  void initState() {
    super.initState();
    _local = SubjectModel(
      id: widget.subject.id,
      name: widget.subject.name,
      difficulty: widget.subject.difficulty,
      importance: widget.subject.importance,
    );
    _nameController = TextEditingController(text: _local.name);
  }

  void _notify() {
    widget.onChanged(_local);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Widget _difficultyDropdown() {
    return DropdownButton<Difficulty>(
      value: _local.difficulty,
      onChanged: (v) {
        if (v == null) return;
        setState(() {
          _local.difficulty = v;
          _notify();
        });
      },
      items: Difficulty.values.map((d) {
        return DropdownMenuItem(
          value: d,
          child: Text(describeDifficulty(d)),
        );
      }).toList(),
    );
  }

  String describeDifficulty(Difficulty d) {
    switch (d) {
      case Difficulty.Easy:
        return 'Easy';
      case Difficulty.Medium:
        return 'Medium';
      case Difficulty.Hard:
        return 'Hard';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Subject name',
                      hintText: 'e.g. Mathematics',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (v) {
                      _local.name = v;
                      _notify();
                    },
                    inputFormatters: [LengthLimitingTextInputFormatter(50)],
                  ),
                ),
                SizedBox(width: 8),
                IconButton(
                  onPressed: () => widget.onDelete(widget.subject.id),
                  icon: Icon(Icons.delete_forever, color: Colors.redAccent),
                  tooltip: 'Remove subject',
                ),
              ],
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Text('Difficulty:'),
                SizedBox(width: 8),
                _difficultyDropdown(),
                SizedBox(width: 16),
                Text('Importance:'),
                Expanded(
                  child: Slider(
                    value: _local.importance,
                    min: 0.5,
                    max: 2.0,
                    divisions: 15,
                    label: _local.importance.toStringAsFixed(1),
                    onChanged: (v) {
                      setState(() {
                        _local.importance = v;
                        _notify();
                      });
                    },
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}