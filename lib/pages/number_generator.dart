import 'dart:async'; // gives us Timer
import 'dart:math';
import 'package:flutter/material.dart';

class NumberGenerator extends StatefulWidget {
  const NumberGenerator({super.key});

  @override
  State<NumberGenerator> createState() => _NumberGeneratorState();
}

class _NumberGeneratorState extends State<NumberGenerator> {
  final Random random = Random();
  final int totalRounds = 10;

  int leftNumber = 0;
  int rightNumber = 0;
  int round = 0;
  int correct = 0;
  int incorrect = 0;

  bool isSpinning = false; // true while the numbers are spinning
  Timer? timer; // the spin timer

  // Runs once when the screen opens: start the first spin
  @override
  void initState() {
    super.initState();
    startSpin();
  }

  // Stop the timer when the screen closes
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // Spin the numbers for 2 seconds, then show the final pair
  void startSpin() {
    isSpinning = true;
    int ticks = 0;

    timer?.cancel();
    // Every 80 ms show new random numbers (this is the spinning effect)
    timer = Timer.periodic(const Duration(milliseconds: 80), (t) {
      ticks++;

      setState(() {
        if (ticks >= 25) {
          // 25 ticks x 80 ms = 2 seconds: stop and set the final pair
          t.cancel();
          generateNumbers();
          isSpinning = false;
        } else {
          // Still spinning: show any random numbers
          leftNumber = random.nextInt(100) + 1;
          rightNumber = random.nextInt(100) + 1;
        }
      });
    });
  }

  // Final pair: two random numbers 1-100, generate again if equal
  void generateNumbers() {
    do {
      leftNumber = random.nextInt(100) + 1;
      rightNumber = random.nextInt(100) + 1;
    } while (leftNumber == rightNumber);
  }

  // User taps a number
  void pick(bool pickedLeft) {
    if (isSpinning) return; // ignore taps while spinning
    if (round >= totalRounds) return; // game over

    bool isCorrect =
        pickedLeft ? leftNumber > rightNumber : rightNumber > leftNumber;

    setState(() {
      if (isCorrect) {
        correct++;
      } else {
        incorrect++;
      }
      round++;
      if (round < totalRounds) {
        startSpin(); // spin for the next pair
      }
    });
  }

  // Start over
  void reset() {
    setState(() {
      round = 0;
      correct = 0;
      incorrect = 0;
      startSpin();
    });
  }

  // One tappable number box
  Widget numberCard(int number, bool isLeft) {
    return GestureDetector(
      onTap: () => pick(isLeft),
      child: Container(
        width: 120,
        height: 120,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          // lighter blue while spinning
          color: isSpinning ? Colors.blue.shade200 : Colors.blue,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '$number',
          style: const TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool gameOver = round >= totalRounds;

    return Scaffold(
      appBar: AppBar(title: const Text('Number Generator')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Round ${gameOver ? totalRounds : round + 1} / $totalRounds',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 8),
            Text(isSpinning ? 'Generating...' : 'Tap the greater number'),
            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                numberCard(leftNumber, true),
                numberCard(rightNumber, false),
              ],
            ),
            const SizedBox(height: 40),

            const Text(
              'Result',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Correct : $correct', style: const TextStyle(fontSize: 18)),
            Text('Incorrect : $incorrect', style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 24),

            if (gameOver) ...[
              Text(
                correct > 5 ? 'You Won' : 'You Lose',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: correct > 5 ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: reset,
                child: const Text('Reset'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}