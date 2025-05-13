import 'package:flutter/material.dart';
import 'package:home_widget/home_widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'X Streaks Widget',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<int> activityLevels = List.filled(177, 0); // Max 70 boxes (e.g., 10x7)
  int columns = 7; // Default columns
  final int rows = 7; // Fixed rows

  @override
  void initState() {
    super.initState();
    _loadActivityLevels();
  }

  Future<void> _loadActivityLevels() async {
    for (int i = 0; i < activityLevels.length; i++) {
      final level = await HomeWidget.getWidgetData<int>('box_$i', defaultValue: 0);
      activityLevels[i] = level ?? 0;
    }
    setState(() {});
  }

  Future<void> _updateWidget() async {
    for (int i = 0; i < activityLevels.length; i++) {
      if(i == 0 || i == 1 || i==174 || i==173 ){
        await HomeWidget.saveWidgetData<int>('box_${i+1}', 3);
      }else{
        await HomeWidget.saveWidgetData<int>('box_${i+1}', 0);
      }
    }
    await HomeWidget.updateWidget(
      name: 'StreaksWidget',
      androidName: 'StreaksWidget',
      qualifiedAndroidName: 'com.emmyCodes775.x_streaks.StreaksWidget',
    );
    setState(() {});
  }

  void _toggleActivityLevel(int index) {
    setState(() {
      activityLevels[index] = (activityLevels[index] + 1) % 4; // Cycle 0-3
    });
  }

  void _updateColumns(int newColumns) {
    setState(() {
      columns = newColumns;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('X Streaks Widget')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Tap boxes to set activity level (0-3)',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Columns: '),
                DropdownButton<int>(
                  value: columns,
                  items: List.generate(10, (index) => index + 1)
                      .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      _updateColumns(value);
                    }
                  },
                ),
                const SizedBox(width: 16),
                const Text('Rows: 7 (fixed)'),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemCount: rows * columns,
              itemBuilder: (context, index) {
                return GestureDetector(
                  onTap: () => _toggleActivityLevel(index),
                  child: Container(
                    color: _getColor(activityLevels[index]),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _updateWidget,
              child: const Text('Update Widget'),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColor(int level) {
    switch (level) {
      case 1:
        return const Color(0xFF9BE9A8); // Light green
      case 2:
        return const Color(0xFF40C463); // Medium green
      case 3:
        return const Color(0xFF30A14E); // Dark green
      default:
        return const Color(0xFFEBEDF0); // Gray
    }
  }
}