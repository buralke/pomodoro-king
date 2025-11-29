import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ringtone_player/flutter_ringtone_player.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  runApp(const PomodoroApp());
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});
  @override
  Widget build(BuildContext context) => const CupertinoApp(
        debugShowCheckedModeBanner: false,
        home: PomodoroScreen(),
      );
}

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});
  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int workDuration = 25 * 60;
  static const int shortBreak = 5 * 60;
  static const int longBreak = 20 * 60;

  int remainingSeconds = workDuration;
  bool isRunning = false;
  bool isWork = true;
  int pomodoroCount = 0;
  int sessionCount = 0;
  Timer? timer;

  void toggleTimer() {
    if (isRunning) {
      timer?.cancel();
    } else {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (remainingSeconds > 0) {
          setState(() => remainingSeconds--);
        } else {
          finishSession();
        }
      });
    }
    setState(() => isRunning = !isRunning);
  }

  Future<void> finishSession() async {
    timer?.cancel();

    await FlutterRingtonePlayer().playAlarm(
      looping: false,
      volume: 1.0,
      asAlarm: true,
    );

    await Future.delayed(const Duration(seconds: 5));
    await FlutterRingtonePlayer().stop();

    if (isWork) {
      pomodoroCount++;
      sessionCount++;
    }

    setState(() {
      isWork = !isWork;
      remainingSeconds = isWork
          ? workDuration
          : (sessionCount % 4 == 0 ? longBreak : shortBreak);
      isRunning = false;
    });
  }

  void reset() {
    timer?.cancel();
    setState(() {
      isRunning = false;
      isWork = true;
      remainingSeconds = workDuration;
    });
  }

  String get display {
    final m = remainingSeconds ~/ 60;
    final s = remainingSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get progress {
    final total = isWork
        ? workDuration
        : (sessionCount % 4 == 0 ? longBreak : shortBreak);
    return isWork
        ? (workDuration - remainingSeconds) / workDuration
        : 1 - (remainingSeconds / total);
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final h = MediaQuery.sizeOf(context).height;

    return CupertinoPageScaffold(
      backgroundColor:
          isWork ? const Color(0xFFBA4949) : const Color(0xFF38858A),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isWork ? 'Çalışma Zamanı' : 'Mola Zamanı',
                    style: TextStyle(
                        fontSize: w * .05,
                        fontWeight: FontWeight.bold,
                        color: CupertinoColors.white),
                  ),
                  const SizedBox(height: 60),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: progress),
                    duration: const Duration(milliseconds: 800),
                    builder: (_, value, __) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: w * .2,
                            height: w * .2,
                            child: CircularProgressIndicator(
                              value: value,
                              strokeWidth: 14,
                              backgroundColor:
                                  CupertinoColors.white.withOpacity(0.2),
                              color: CupertinoColors.white,
                            ),
                          ),
                          Text(
                            display,
                            style: TextStyle(
                                fontSize: w * .05,
                                fontWeight: FontWeight.w200,
                                color: CupertinoColors.white),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Bugün Tamamlanan\n$pomodoroCount Pomodoro',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: w * .03, color: CupertinoColors.white),
                  ),
                  SizedBox(height: h * .1),
                  CupertinoButton.filled(
                    padding:
                        EdgeInsets.symmetric(horizontal: w * .08, vertical: 20),
                    borderRadius: BorderRadius.circular(60),
                    onPressed: toggleTimer,
                    child: Text(isRunning ? 'DURDUR' : 'BAŞLAT',
                        style: const TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 20),
                  CupertinoButton(
                    onPressed: reset,
                    child: const Text('Sıfırla',
                        style: TextStyle(color: CupertinoColors.white)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
