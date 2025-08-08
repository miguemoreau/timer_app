import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'timer_widget.dart';

void main() {
  runApp(const MultiTimerApp());
}

class MultiTimerApp extends StatelessWidget {
  const MultiTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multi Temporizadores',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: const TimerHomePage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class TimerHomePage extends StatefulWidget {
  const TimerHomePage({super.key});

  @override
  State<TimerHomePage> createState() => _TimerHomePageState();
}

class _TimerHomePageState extends State<TimerHomePage> {
  List<GlobalKey<TimerWidgetState>> timerKeys =
      List.generate(6, (_) => GlobalKey<TimerWidgetState>());
  int completedTimers = 0;
  bool dayStarted = false;

  @override
  void initState() {
    super.initState();
    _loadCompletedTimers();
  }

  Future<void> _loadCompletedTimers() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      completedTimers = prefs.getInt('completedTimers') ?? 0;
    });
  }

  Future<void> _saveCompletedTimers() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('completedTimers', completedTimers);
  }

  void _startAllTimers() {
    for (var key in timerKeys) {
      key.currentState?.startTimer();
    }
  }

  void _resetAllTimers() {
    for (var key in timerKeys) {
      key.currentState?.resetTimer();
    }
  }

  void _startDay() {
    setState(() {
      dayStarted = true;
      completedTimers = 0;
    });
    _saveCompletedTimers();
  }

  void _endDay() {
    setState(() {
      dayStarted = false;
    });
  }

  void _incrementCompleted() {
    setState(() {
      completedTimers++;
    });
    _saveCompletedTimers();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      appBar: AppBar(
        title: const Text('TRAMPOLINES'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(12),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: List.generate(6, (index) {
                return GestureDetector(
                  onTap: () => timerKeys[index].currentState?.toggleTimer(),
                  onDoubleTap: () => timerKeys[index].currentState?.resetTimer(),
                  child: TimerWidget(
                    key: timerKeys[index],
                    index: index,
                    onCompleted: _incrementCompleted,
                    tappable: false,
                    showEditIcons: true, // <-- NUEVA LÍNEA para habilitar edición
                  ),
                );
              }),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Text(
                  'Timers completados hoy: $completedTimers',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  children: [
                    ElevatedButton(
                        onPressed: _startAllTimers, child: const Text('Iniciar todos')),
                    ElevatedButton(
                        onPressed: _resetAllTimers, child: const Text('Reiniciar todos')),
                    ElevatedButton(
                        onPressed: _startDay, child: const Text('Iniciar día')),
                    ElevatedButton(
                        onPressed: _endDay, child: const Text('Terminar día')),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
