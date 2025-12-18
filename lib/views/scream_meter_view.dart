import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:record/record.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';

class ScreamMeterController extends GetxController {
  final AudioRecorder _audioRecorder = AudioRecorder();
  final amplitude = 0.0.obs;
  final isRecording = false.obs;
  final displayMessage = "SCREAM NOW!".obs;
  Timer? _timer;

  @override
  void onClose() {
    _audioRecorder.dispose();
    _timer?.cancel();
    super.onClose();
  }

  Future<void> startScreaming() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      Get.snackbar(
        "Error",
        "Give mic permission to scream!",
        backgroundColor: Colors.redAccent,
      );
      return;
    }

    if (await _audioRecorder.hasPermission()) {
      final directory = await getTemporaryDirectory();
      final path = '${directory.path}/temp_scream.m4a';
      
      await _audioRecorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
        ),
        path: path,
      );
      isRecording.value = true;
      displayMessage.value = "AAAAAAHHHH!!!";

      _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) async {
        final amp = await _audioRecorder.getAmplitude();
        // Convert dB to Linear approx (0 to 1)
        // dB usually -160 to 0.
        // Let's assume -40 is loud enough for max bar visual, -80 is silent.
        // Normalized = (current - min) / (max - min)
        final currentDb = amp.current;
        var normalized = (currentDb + 60) / 60; // Range -60 to 0
        normalized = normalized.clamp(0.0, 1.0);
        amplitude.value = normalized;

        if (timer.tick > 50) {
          // 5 seconds
          stopScreaming();
        }
      });
    }
  }

  Future<void> stopScreaming() async {
    _timer?.cancel();
    final path = await _audioRecorder.stop();
    isRecording.value = false;
    
    // Clean up the temporary file
    if (path != null) {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    }
    
    _judgeScream();
  }

  void _judgeScream() {
    String rank;
    double score = amplitude.value;
    // Just random logic mixed with actual peak would be better, but last value is okayish,
    // actually let's use the peak if we tracked it, but simple last value/random is funny.
    // Let's bias it to trigger funny fails.

    if (score < 0.3) {
      rank = "Mouse Squeak 🐭";
    } else if (score < 0.6) {
      rank = "Angry Librarian 📚";
    } else if (score < 0.9) {
      rank = "Karen Calling Manager 👱‍♀️";
    } else {
      rank = "SUPER SAIYAN 🔥";
    }

    Get.defaultDialog(
      title: "POWER LEVEL",
      titleStyle: const TextStyle(
        color: Colors.redAccent,
        fontSize: 24,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: Colors.black,
      content: Column(
        children: [
          const Icon(Icons.bolt, size: 80, color: Colors.yellowAccent),
          Text(
            rank,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      confirm: ElevatedButton(
        onPressed: () => Get.back(),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
        child: const Text('Try Harder'),
      ),
    );
    displayMessage.value = "Ready?";
    amplitude.value = 0.0;
  }
}

class ScreamMeterView extends StatelessWidget {
  const ScreamMeterView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ScreamMeterController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dragon Scream Meter'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(
              () => Text(
                controller.displayMessage.value,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
            ),
            const SizedBox(height: 50),
            // Gauge / Bar
            Container(
              height: 300,
              width: 100,
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(50),
                border: Border.all(color: Colors.white24, width: 2),
              ),
              alignment: Alignment.bottomCenter,
              child: Obx(
                () => AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  width: 100,
                  height: 300 * controller.amplitude.value,
                  decoration: BoxDecoration(
                    color: Color.lerp(
                      Colors.blue,
                      Colors.red,
                      controller.amplitude.value,
                    ),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(
                          controller.amplitude.value,
                        ),
                        blurRadius: 20 * controller.amplitude.value,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
            Obx(
              () =>
                  controller.isRecording.value
                      ? const CircularProgressIndicator(color: Colors.redAccent)
                      : ElevatedButton(
                        onPressed: controller.startScreaming,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        child: const Text(
                          "SCREAM!",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
