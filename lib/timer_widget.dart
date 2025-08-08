import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';

class TimerWidget extends StatefulWidget {
  final int index;
  final VoidCallback onCompleted;
  final bool tappable;
  final bool showEditIcons;

  const TimerWidget({
    super.key,
    required this.index,
    required this.onCompleted,
    this.tappable = true,
    this.showEditIcons = false,
  });

  @override
  State<TimerWidget> createState() => TimerWidgetState();
}

class TimerWidgetState extends State<TimerWidget> {
  static const int initialSeconds = 480;
  int remainingSeconds = initialSeconds;
  Timer? _timer;
  bool isRunning = false;

  String title = "Temporizador";
  bool isBoy = true;
  Color shirtColor = Colors.blue;

  void toggleTimer() {
    if (isRunning) return;
    startTimer();
  }

  void startTimer() {
    if (isRunning) return;
    setState(() {
      isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (remainingSeconds == 30 || remainingSeconds == 0) {
        HapticFeedback.mediumImpact();
      }

      if (remainingSeconds == 0) {
        stopTimer();
        widget.onCompleted();
      } else {
        setState(() {
          remainingSeconds--;
        });
      }
    });
  }

  void stopTimer() {
    _timer?.cancel();
    setState(() {
      isRunning = false;
    });
  }

  void resetTimer() {
    _timer?.cancel();
    setState(() {
      remainingSeconds = initialSeconds;
      isRunning = false;
    });
  }

  String formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return "$minutes:$secs";
  }

  Color getTimerColor() {
    if (remainingSeconds <= 30) {
      return Colors.red;
    } else if (remainingSeconds <= 60) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  void _editTitle() async {
    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        final controller = TextEditingController(text: title);
        return AlertDialog(
          title: const Text("Editar nombre"),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, controller.text),
              child: const Text("Guardar"),
            )
          ],
        );
      },
    );
    if (newName != null) {
      setState(() {
        title = newName;
      });
    }
  }

  void _toggleGender() {
    setState(() {
      isBoy = !isBoy;
    });
  }

  void _pickShirtColor() async {
    final color = await showDialog<Color>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Color de camiseta"),
          content: Wrap(
            spacing: 10,
            children: [
              Colors.red,
              Colors.green,
              Colors.blue,
              Colors.yellow,
              Colors.orange,
              Colors.purple,
              Colors.brown,
              Colors.pink,
              Colors.black,
              Colors.white,
              Colors.grey,
              Colors.cyan,
              Colors.teal,
              Color.fromARGB(255, 250, 161, 191),
              Color.fromARGB(43, 34, 34, 34)
            ].map((c) {
              return GestureDetector(
                onTap: () => Navigator.pop(context, c),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c,
                    border: Border.all(color: Colors.black26),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );

    if (color != null) {
      setState(() {
        shirtColor = color;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.tappable ? toggleTimer : null,
      onDoubleTap: widget.tappable ? resetTimer : null,
      child: Card(
        elevation: 6,
        color: getTimerColor().withOpacity(0.15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                flex: 2,
                child: Center(
                  child: Text(
                    title,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold, fontSize: 24),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Center(
                  child: Text(
                    formatTime(remainingSeconds),
                    style: Theme.of(context)
                        .textTheme
                        .displayMedium
                        ?.copyWith(fontWeight: FontWeight.bold, fontSize: 48),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                flex: 3,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton(
                      onPressed: _editTitle,
                      icon: const Icon(Icons.edit),
                      iconSize: 36,
                    ),
                    IconButton(
                      onPressed: _toggleGender,
                      icon: Icon(isBoy ? Icons.boy : Icons.girl),
                      iconSize: 36,
                    ),
                    IconButton(
                      onPressed: _pickShirtColor,
                      icon: Icon(Icons.checkroom, color: shirtColor),
                      iconSize: 36,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
