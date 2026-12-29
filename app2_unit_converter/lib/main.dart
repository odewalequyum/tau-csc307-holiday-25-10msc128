import 'package:flutter/material.dart';

void main() => runApp(const SmartCalculatorApp());

class SmartCalculatorApp extends StatelessWidget {
  const SmartCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Unit & CGPA Calculator',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Smart Utility Calculator'),
            bottom: const TabBar(
              tabs: [
                Tab(icon: Icon(Icons.swap_horiz), text: 'Unit Converter'),
                Tab(icon: Icon(Icons.school), text: 'CGPA'),
              ],
            ),
          ),
          body: const TabBarView(
            children: [UnitConverterTab(), CgpaCalculatorTab()],
          ),
        ),
      ),
    );
  }
}

enum ConversionCategory { temperature, length, weight }

class UnitConverterTab extends StatefulWidget {
  const UnitConverterTab({super.key});

  @override
  State<UnitConverterTab> createState() => _UnitConverterTabState();
}

class _UnitConverterTabState extends State<UnitConverterTab> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();
  ConversionCategory _category = ConversionCategory.temperature;
  String _direction = 'C -> F';
  String _result = 'Enter a value and tap Convert.';

  static const Map<ConversionCategory, List<String>> _directions = {
    ConversionCategory.temperature: ['C -> F', 'F -> C'],
    ConversionCategory.length: ['m -> ft', 'ft -> m', 'cm -> m'],
    ConversionCategory.weight: ['kg -> lb', 'lb -> kg'],
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _convert() {
    if (!_formKey.currentState!.validate()) return;
    final value = double.parse(_controller.text.trim());

    double out;
    String unit;
    switch (_direction) {
      case 'C -> F':
        out = (value * 9 / 5) + 32;
        unit = '°F';
        break;
      case 'F -> C':
        out = (value - 32) * 5 / 9;
        unit = '°C';
        break;
      case 'm -> ft':
        out = value * 3.28084;
        unit = 'ft';
        break;
      case 'ft -> m':
        out = value / 3.28084;
        unit = 'm';
        break;
      case 'cm -> m':
        out = value / 100;
        unit = 'm';
        break;
      case 'kg -> lb':
        out = value * 2.20462;
        unit = 'lb';
        break;
      default:
        out = value / 2.20462;
        unit = 'kg';
    }

    setState(() => _result = 'Result: ${out.toStringAsFixed(2)} $unit');
  }

  @override
  Widget build(BuildContext context) {
    final dirs = _directions[_category]!;
    if (!dirs.contains(_direction)) _direction = dirs.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<ConversionCategory>(
              segments: const [
                ButtonSegment(
                  value: ConversionCategory.temperature,
                  label: Text('Temp'),
                ),
                ButtonSegment(
                  value: ConversionCategory.length,
                  label: Text('Length'),
                ),
                ButtonSegment(
                  value: ConversionCategory.weight,
                  label: Text('Weight'),
                ),
              ],
              selected: {_category},
              onSelectionChanged: (s) => setState(() {
                _category = s.first;
                _direction = _directions[_category]!.first;
                _result = 'Enter a value and tap Convert.';
              }),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _direction,
              decoration: const InputDecoration(
                labelText: 'Conversion',
                border: OutlineInputBorder(),
              ),
              items: dirs
                  .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                  .toList(),
              onChanged: (v) => setState(() => _direction = v ?? dirs.first),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _controller,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Input value',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                final parsed = double.tryParse((v ?? '').trim());
                if (parsed == null || parsed.isNaN || parsed.isInfinite) {
                  return 'Enter a valid number';
                }
                if (_category != ConversionCategory.temperature && parsed < 0) {
                  return 'Negative values are not allowed for this unit';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _convert, child: const Text('Convert')),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  _result,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CourseEntry {
  CourseEntry({required this.title, required this.units, required this.grade});
  final String title;
  final int units;
  final String grade;

  double get points {
    switch (grade) {
      case 'A':
        return 5.0;
      case 'B':
        return 4.0;
      case 'C':
        return 3.0;
      case 'D':
        return 2.0;
      case 'E':
        return 1.0;
      default:
        return 0.0;
    }
  }
}

class CgpaCalculatorTab extends StatefulWidget {
  const CgpaCalculatorTab({super.key});

  @override
  State<CgpaCalculatorTab> createState() => _CgpaCalculatorTabState();
}

class _CgpaCalculatorTabState extends State<CgpaCalculatorTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _unitsController = TextEditingController();
  String _grade = 'A';
  final List<CourseEntry> _courses = [];

  @override
  void dispose() {
    _titleController.dispose();
    _unitsController.dispose();
    super.dispose();
  }

  void _addCourse() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _courses.add(
        CourseEntry(
          title: _titleController.text.trim(),
          units: int.parse(_unitsController.text.trim()),
          grade: _grade,
        ),
      );
      _titleController.clear();
      _unitsController.clear();
    });
  }

  int get _totalUnits => _courses.fold<int>(0, (sum, c) => sum + c.units);

  double get _gpa {
    if (_totalUnits == 0) return 0;
    final totalPoints = _courses.fold<double>(
      0,
      (sum, c) => sum + (c.units * c.points),
    );
    return totalPoints / _totalUnits;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Form(
            key: _formKey,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Course Code',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _unitsController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Units',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n <= 0) return '1+';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _grade,
                  items: ['A', 'B', 'C', 'D', 'E', 'F']
                      .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                      .toList(),
                  onChanged: (v) => setState(() => _grade = v ?? 'A'),
                ),
                IconButton.filled(
                  onPressed: _addCourse,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Units: $_totalUnits',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'GPA / CGPA: ${_gpa.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _courses.isEmpty
                ? const Center(child: Text('No courses added yet.'))
                : ListView.builder(
                    itemCount: _courses.length,
                    itemBuilder: (context, i) {
                      final c = _courses[i];
                      return Card(
                        child: ListTile(
                          title: Text(c.title),
                          subtitle: Text('${c.units} units • Grade ${c.grade}'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () =>
                                setState(() => _courses.removeAt(i)),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
