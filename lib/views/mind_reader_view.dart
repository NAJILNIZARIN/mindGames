import 'dart:ui';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class MindReaderController extends GetxController {
  final inputController = TextEditingController();
  
  // Video Controller
  late VideoPlayerController videoController;
  final isVideoInitialized = false.obs;

  @override
  void onInit() {
    super.onInit();
    videoController = VideoPlayerController.asset('assets/videos/brain.mp4')
      ..initialize().then((_) {
        videoController.setLooping(true);
        videoController.play();
        isVideoInitialized.value = true;
      });
  }

  @override
  void onClose() {
    videoController.dispose();
    inputController.dispose();
    super.onClose();
  }

  void startMagic() {
    if (inputController.text.isEmpty) {
      Get.snackbar('Enter a number', 'The spirits need a number to focus on!', 
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    // Show Dialog
    Get.dialog(
      const MagicProcessDialog(),
      barrierDismissible: false,
    );

    // After 3 seconds, show result (Dialog handles the timing logic visually, but we need to inject the result)
    Future.delayed(const Duration(seconds: 3), () {
      Get.back(); // Close process dialog
      _showResultDialog(inputController.text);
    });
  }

  void _showResultDialog(String number) {
    Get.defaultDialog(
      title: 'The Mind Says...',
      titleStyle: const TextStyle(color: Color(0xFF00C8FF), fontSize: 24),
      backgroundColor: const Color(0xFF1A1D24),
      content: Column(
        children: [
          const Icon(Icons.star, size: 60, color: Color(0xFFFF4C00)),
          const SizedBox(height: 20),
          Text(
            'You are thinking of:\n$number',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
      confirm: ElevatedButton(
        onPressed: () => Get.back(),
        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00C8FF)),
        child: const Text('AMAZING!'),
      ),
    );
  }
}

class MagicProcessDialog extends StatefulWidget {
  const MagicProcessDialog({super.key});

  @override
  State<MagicProcessDialog> createState() => _MagicProcessDialogState();
}

class _MagicProcessDialogState extends State<MagicProcessDialog> {
  final List<String> messages = [
    'Calculating probabilities...',
    'Decoding thoughts...',
    'Scanning memories...',
  ];
  int currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (currentIndex < messages.length - 1) {
        setState(() {
          currentIndex++;
        });
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF1A1D24),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: Color(0xFF00C8FF)),
          const SizedBox(height: 20),
          Text(
            messages[currentIndex],
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class MindReaderView extends StatelessWidget {
  const MindReaderView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MindReaderController());

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text('Mind Reader'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(onPressed: () => Get.back()),
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Video
          Obx(() {
            if (controller.isVideoInitialized.value) {
              return FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller.videoController.value.size.width,
                  height: controller.videoController.value.size.height,
                  child: VideoPlayer(controller.videoController),
                ),
              );
            } else {
              return Container(color: Colors.black);
            }
          }),
          
          // Blur Filter
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 200, sigmaY: 200),
            child: Container(color: Colors.black.withOpacity(0.9)),
          ),

          // Content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Input Field
                  TextField(
                    controller: controller.inputController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 32, color: Colors.white, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: '#',
                      hintStyle: const TextStyle(color: Colors.white24),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 20),
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Button
                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: controller.startMagic,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C8FF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 10,
                        shadowColor: const Color(0xFF00C8FF).withOpacity(0.5),
                      ),
                      child: const Text(
                        'READ MY MIND',
                        style: TextStyle(
                          fontSize: 20, 
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
