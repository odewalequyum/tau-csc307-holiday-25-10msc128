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
            children: [
              UnitConverterTab(),
              Center(child: Text('CGPA Calculator coming next...')),
            ],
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
