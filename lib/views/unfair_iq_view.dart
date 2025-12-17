import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class UnfairIQController extends GetxController {
  final questionIndex = 0.obs;
  final btnTop = 300.0.obs;
  final btnLeft = 100.0.obs;
  final attempts = 0.obs;

  void nextQuestion() {
    questionIndex.value++;
    attempts.value = 0;
  }

  void runaway() {
    // Move button to random position
    if (attempts.value < 5) {
      final random = Random();
      btnTop.value = 100 + random.nextDouble() * 400;
      btnLeft.value = 20 + random.nextDouble() * 300;
      attempts.value++;
    } else {
      Get.snackbar(
        "Pity...",
        "Fine, I'll let you click it. You looked desperate.",
        backgroundColor: Colors.orange,
        colorText: Colors.black,
      );
      nextQuestion();
    }
  }

  void finishGame() {
    Get.defaultDialog(
      title: "IQ TEST RESULT",
      titleStyle: const TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.bold,
        fontSize: 28,
      ),
      backgroundColor: Colors.black,
      barrierDismissible: false,
      content: const Column(
        children: [
          Icon(Icons.sentiment_very_dissatisfied, size: 80, color: Colors.red),
          SizedBox(height: 20),
          Text(
            "SCORE: -5 IQ",
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.redAccent,
            ),
          ),
          Text(
            "Rank: Professional Potato",
            style: TextStyle(fontSize: 18, color: Colors.white70),
          ),
        ],
      ),
      confirm: ElevatedButton(
        onPressed:
            () => Get.back(closeOverlays: true), // Close dialog and go back
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        child: const Text("I accept my fate"),
      ),
    ).then((_) => Get.back());
  }
}

class UnfairIQView extends StatelessWidget {
  const UnfairIQView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UnfairIQController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Official Reliable IQ Test'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.questionIndex.value == 0) {
          return _buildQ1(controller);
        } else if (controller.questionIndex.value == 1) {
          return _buildQ2(controller);
        } else if (controller.questionIndex.value == 2) {
          return _buildQ3(controller);
        } else {
          return const Center(child: CircularProgressIndicator());
        }
      }),
    );
  }

  Widget _buildQ1(UnfairIQController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Question 1:\nWhat is 2 + 2?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _iqButton("5", () => controller.finishGame()),
              _iqButton("4", () => controller.nextQuestion()), // Correct
              _iqButton("Fish", () => controller.finishGame()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQ2(UnfairIQController controller) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const Positioned(
          top: 100,
          left: 0,
          right: 0,
          child: Text(
            "Question 2:\nClick the Green Button",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
        Positioned(
          top: controller.btnTop.value,
          left: controller.btnLeft.value, // It moves!
          child: GestureDetector(
            onTapDown: (_) => controller.runaway(), // Moves on tap down!
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.5),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Text(
                "CLICK ME",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQ3(UnfairIQController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Question 3:\nAre you smart?",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 40),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _iqButton("YES", () {
                Get.snackbar(
                  "Liar!",
                  "Nobody is that smart.",
                  backgroundColor: Colors.red,
                  colorText: Colors.white,
                );
                Future.delayed(
                  const Duration(seconds: 1),
                  () => controller.finishGame(),
                );
              }),
              _iqButton("NO", () => controller.finishGame()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _iqButton(String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        backgroundColor: const Color(0xFF1A1D24),
        side: const BorderSide(color: Colors.white24),
      ),
      child: Text(text, style: const TextStyle(fontSize: 18)),
    );
  }
}
