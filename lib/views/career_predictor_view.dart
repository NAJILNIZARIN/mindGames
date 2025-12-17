import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CareerPredictorController extends GetxController {
  final inputController = TextEditingController();
  final displayCareer = "YOUR FUTURE AWAITS".obs;
  final isScanning = false.obs;

  final funnyCareers = [
    "Professional Couch Potato",
    "Human Wi-Fi Hotspot",
    "Bench Warning System",
    "Cat Walker (for Tigers)",
    "Professional Napper",
    "Keyboard Cleaner",
    "Mosquito Hunter",
    "Professional Meme Scrolller",
    "Water Taster",
    "Cloud Yeller",
  ];

  void predict() {
    if (inputController.text.isEmpty) {
      Get.snackbar(
        "Error",
        "Enter your ambition so we can crush it.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isScanning.value = true;
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (timer.tick > 30) {
        timer.cancel();
        isScanning.value = false;
        _showFinalResult();
      } else {
        displayCareer.value =
            funnyCareers[Random().nextInt(funnyCareers.length)];
      }
    });
  }

  void _showFinalResult() {
    final result = funnyCareers[Random().nextInt(funnyCareers.length)];
    displayCareer.value = result;

    Get.defaultDialog(
      title: "DESTINY UNLOCKED",
      titleStyle: const TextStyle(
        color: Color(0xFF00C8FF),
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: const Color(0xFF1A1D24),
      content: Column(
        children: [
          const Icon(Icons.work_history, size: 60, color: Color(0xFFFF4C00)),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              "Available Position:\n$result",
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "(Salary: 2 peanuts/year)",
            style: TextStyle(color: Colors.white54),
          ),
        ],
      ),
      confirm: ElevatedButton(
        onPressed: () => Get.back(),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00C8FF),
        ),
        child: const Text('I ACCEPT'),
      ),
    );
  }

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }
}

class CareerPredictorView extends StatelessWidget {
  const CareerPredictorView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CareerPredictorController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Future Career Predictor'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.work_outline,
                size: 80,
                color: Color(0xFF00C8FF),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: controller.inputController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: "Enter your ambition...",
                  labelStyle: const TextStyle(color: Colors.white70),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  filled: true,
                  fillColor: Colors.white12,
                ),
              ),
              const SizedBox(height: 30),
              Obx(
                () => Text(
                  controller.displayCareer.value,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color:
                        controller.isScanning.value
                            ? Colors.orangeAccent
                            : Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () => controller.predict(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C8FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "SCAN MY DESTINY",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
