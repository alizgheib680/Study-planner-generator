import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'subject.dart';
import 'subject_input_tile.dart';
import 'planner_calculator.dart';

class StudyPlannerScreen extends StatefulWidget {

  @override
  _StudyPlannerScreenState createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  final List<SubjectModel> _subjects = [];
  List<PlanEntry> _lastPlan = [];

  double _hoursPerDay = 3.0;
  int _daysAvailable = 7;
  int _idCounter=0;

  String _generateId() {
    _idCounter++;
    return _idCounter.toString();
  }

  @override
  void initState() {
    super.initState();
    _addSubjectWithDefaults(name: 'Math', difficulty: Difficulty.Hard, importance: 1.2);
    _addSubjectWithDefaults(name: 'English', difficulty: Difficulty.Medium, importance: 1.0);
  }

  void _addSubjectWithDefaults({String name = '', Difficulty difficulty = Difficulty.Medium, double importance = 1.0}) {
    setState(() {
      _subjects.add(SubjectModel(
        id: _generateId(),
        name: name,
        difficulty: difficulty,
        importance: importance,
      ));
    });
  }

  void _updateSubject(SubjectModel updated) {
    setState(() {
      final idx = _subjects.indexWhere((s) => s.id == updated.id);
      if (idx >= 0) _subjects[idx] = updated;
    });
  }

  void _deleteSubject(String id) {
    setState(() {
      _subjects.removeWhere((s) => s.id == id);
    });
  }

  void _generatePlan() {
    final plan = calculateDailyPlan(subjects: _subjects, hoursPerDay: _hoursPerDay) ;
    setState(() {
      _lastPlan = plan;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan generated — see table below.')));
  }

  double _sumAllocatedHoursPerDay() {
    return _lastPlan.fold(0.0, (sum, e) => sum + e.hoursPerDay);
  }

  String _formatHours(double hours) {
    if (hours <= 0) return '-';
    int h = hours.truncate();
    int minutes = ((hours - h) * 60).round();
    if (h == 0) return '${minutes}m';
    if (minutes == 0) return '${h}h';
    return '${h}h ${minutes}m';
  }

  Widget _buildInputArea() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Study availability', style: Theme.of(context).textTheme.titleMedium),
        SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      Text('Hours / day', style: TextStyle(fontWeight: FontWeight.w500)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Slider(
                          value: _hoursPerDay.clamp(0.5, 12.0),
                          min: 0.5,
                          max: 12.0,
                          divisions: 47,
                          label: _hoursPerDay.toStringAsFixed(1),
                          onChanged: (v) => setState(() => _hoursPerDay = double.parse(v.toStringAsFixed(2))),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text('${_hoursPerDay.toStringAsFixed(1)}h'),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 10),
            Container(
              width: 120,
              child: Card(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: Column(
                    children: [
                      Text('Days', style: TextStyle(fontSize: 12)),
                      SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          IconButton(
                            icon: Icon(Icons.remove_circle_outline),
                            onPressed: () => setState(() => _daysAvailable = (_daysAvailable - 1).clamp(1, 365)),
                          ),
                          Text('$_daysAvailable'),
                          IconButton(
                            icon: Icon(Icons.add_circle_outline),
                            onPressed: () => setState(() => _daysAvailable = (_daysAvailable + 1).clamp(1, 365)),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSubjectsList() {
    return Column(
      children: [
        Row(
          children: [
            Text('Subjects', style: Theme.of(context).textTheme.titleMedium),
            Spacer(),
            ElevatedButton.icon(
              icon: Icon(Icons.add),
              label: Text('Add subject'),
              onPressed: () => _addSubjectWithDefaults(name: '', difficulty: Difficulty.Medium, importance: 1.0),
            ),
          ],
        ),
        SizedBox(height: 8),
        if (_subjects.isEmpty)
          Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Text('No subjects yet. Click "Add subject" to start.'),
            ),
          ),
        Column(
          children: _subjects.map((s) {
            return SubjectInputTile(
              key: ValueKey(s.id),
              subject: s,
              onChanged: _updateSubject,
              onDelete: _deleteSubject,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildResultTable() {
    if (_lastPlan.isEmpty) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text('No plan generated yet. Press "Generate plan" below.'),
        ),
      );
    }

    return Card(
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          children: [
            Text('Recommended Plan (hours / day)', style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: [
                  DataColumn(label: Text('Subject')),
                  DataColumn(label: Text('Difficulty')),
                  DataColumn(label: Text('Importance')),
                  DataColumn(label: Text('Hours / day')),
                  DataColumn(label: Text('Total over $_daysAvailable days')),
                ],
                rows: _lastPlan.map((entry) {
                  double total = entry.hoursPerDay * _daysAvailable;
                  return DataRow(cells: [
                    DataCell(Text(entry.subject.name.isEmpty ? '(unnamed)' : entry.subject.name)),
                    DataCell(Text(entry.subject.difficulty.toString().split('.').last)),
                    DataCell(Text(entry.subject.importance.toStringAsFixed(1))),
                    DataCell(Text(_formatHours(entry.hoursPerDay))),
                    DataCell(Text(_formatHours(total))),
                  ]);
                }).toList(),
              ),
            ),
            SizedBox(height: 10),
            Row(
              children: [
                Text('Total allocated per day: ', style: TextStyle(fontWeight: FontWeight.w600)),
                SizedBox(width: 8),
                Text(_formatHours(_sumAllocatedHoursPerDay())),
                Spacer(),
                ElevatedButton.icon(
                  icon: Icon(Icons.edit),
                  label: Text('Regenerate'),
                  onPressed: _generatePlan,
                ),
              ],
            ),
            SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tip: Rounded to nearest 5 minutes. Adjust importance to prioritize subjects.',
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ),
          ],
        ),
      ),
    );
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Study Planner Generator'),


      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: ListView(
            children: [
              _buildInputArea(),
              SizedBox(height: 10),
              _buildSubjectsList(),
              SizedBox(height: 12),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _generatePlan,
                    icon: Icon(Icons.playlist_add_check),
                    label: Text('Generate plan'),
                  ),
                  SizedBox(width: 12),
                  
                  SizedBox(width: 12),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _subjects.clear();
                        _lastPlan = [];
                        _addSubjectWithDefaults(name: 'Math', difficulty: Difficulty.Hard, importance: 1.2);
                        _addSubjectWithDefaults(name: 'English', difficulty: Difficulty.Medium, importance: 1.0);
                      });
                    },
                    icon: Icon(Icons.restore),
                    label: Text('Reset'),
                  ),
                ],
              ),
              SizedBox(height: 16),
              _buildResultTable(),
              SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}