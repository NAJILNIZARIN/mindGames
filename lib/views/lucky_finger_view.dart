import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vibration/vibration.dart';

class LuckyFingerController extends GetxController {
  final pointers = <int, Offset>{}.obs;
  final colors = <int, Color>{}.obs;
  Timer? _gameTimer;
  Timer? _countdownTimer;
  final countdown = 0.obs;
  final winnerId = RxnInt();
  final showDare = false.obs;
  final dareText = "".obs;

  final List<Color> neonColors = [
    Colors.redAccent, Colors.greenAccent, Colors.blueAccent, 
    Colors.purpleAccent, Colors.orangeAccent, Colors.tealAccent,
    Colors.pinkAccent, Colors.yellowAccent
  ];

  final List<String> dares = [
    "Buy everyone coffee ☕",
    "Do 10 Pushups Now 💪",
    "Text your ex 'I miss you' 📱",
    "Let the person to your right slap you 👋",
    "Sing a song loudly 🎤",
    "Show your last photo in gallery 📸",
    "Bark like a dog 🐶",
    "Post a weird selfie 🤳"
  ];

  void onPointerDown(PointerEvent event) {
    if (winnerId.value != null) return; // Game over
    pointers[event.pointer] = event.position;
    // Assign random color based on pointer ID or random
    if (!colors.containsKey(event.pointer)) {
      colors[event.pointer] = neonColors[event.pointer % neonColors.length];
    }
    _checkGameStart();
  }

  void onPointerMove(PointerEvent event) {
    if (winnerId.value != null) return;
    if (pointers.containsKey(event.pointer)) {
      pointers[event.pointer] = event.position;
    }
  }

  void onPointerUp(PointerEvent event) {
    if (winnerId.value != null) return;
    pointers.remove(event.pointer);
    colors.remove(event.pointer);
    _checkGameStart();
  }

  void _checkGameStart() {
    // Reset timers if fingers change
    _gameTimer?.cancel();
    _countdownTimer?.cancel();
    countdown.value = 0;

    if (pointers.length > 1) {
      // Start countdown
      countdown.value = 3;
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
        countdown.value--;
        if (await Vibration.hasVibrator() ?? false) {
           Vibration.vibrate(duration: 50);
        }
        
        if (countdown.value <= 0) {
          timer.cancel();
          _pickWinner();
        }
      });
    }
  }

  void _pickWinner() async {
    if (pointers.isEmpty) return;
    
    // Animation/Suspense could go here
    final ids = pointers.keys.toList();
    final winner = ids[Random().nextInt(ids.length)];
    winnerId.value = winner;

     if (await Vibration.hasVibrator() ?? false) {
       Vibration.vibrate(duration: 500);
     }

    // Show Dare
    dareText.value = dares[Random().nextInt(dares.length)];
    showDare.value = true;
  }

  void resetGame() {
    pointers.clear();
    colors.clear();
    winnerId.value = null;
    showDare.value = false;
    countdown.value = 0;
  }
}

class LuckyFingerView extends StatelessWidget {
  const LuckyFingerView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LuckyFingerController());

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Instructions / HUD
          Positioned(
            top: 50,
            left: 0, 
            right: 0,
            child: Obx(() => Column(
              children: [
                Text(
                  controller.winnerId.value != null 
                    ? "WE HAVE A LOSER!" 
                    : "Place 2+ fingers on screen",
                  style: const TextStyle(color: Colors.white54, fontSize: 20),
                ),
                if (controller.countdown.value > 0)
                  Text(
                    "${controller.countdown.value}",
                    style: const TextStyle(color: Colors.white, fontSize: 60, fontWeight: FontWeight.bold),
                  ),
              ],
            )),
          ),

          // Touch Area
          Listener(
            onPointerDown: controller.onPointerDown,
            onPointerMove: controller.onPointerMove,
            onPointerUp: controller.onPointerUp,
            onPointerCancel: controller.onPointerUp,
            child: Container(
              color: Colors.transparent,
              width: double.infinity,
              height: double.infinity,
              child: Obx(() {
                return CustomPaint(
                  painter: FingerPainter(
                    pointers: controller.pointers, 
                    colors: controller.colors,
                    winnerId: controller.winnerId.value
                  ),
                );
              }),
            ),
          ),

          // Result Dialog (Overlay)
          Obx(() {
            if (controller.showDare.value) {
              return Center(
                child: Container(
                  margin: const EdgeInsets.all(40),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(color: controller.colors[controller.winnerId.value] ?? Colors.white, blurRadius: 20, spreadRadius: 5)
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("THE CHOSEN ONE MUST:", style: TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      Text(
                        controller.dareText.value,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: controller.resetGame,
                        child: const Text("PLAY AGAIN"),
                      )
                    ],
                  ),
                ),
              );
            } else {
              return const SizedBox.shrink();
            }
          }),
          
          // Back Button
          Positioned(
            top: 40,
            left: 20,
            child: BackButton(color: Colors.white, onPressed: () => Get.back()),
          ),
        ],
      ),
    );
  }
}

class FingerPainter extends CustomPainter {
  final Map<int, Offset> pointers;
  final Map<int, Color> colors;
  final int? winnerId;

  FingerPainter({required this.pointers, required this.colors, this.winnerId});

  @override
  void paint(Canvas canvas, Size size) {
    pointers.forEach((id, offset) {
      if (winnerId != null && id != winnerId) return; // Hide others if winner selected

      final paint = Paint()
        ..color = colors[id] ?? Colors.white
        ..style = PaintingStyle.fill;
      
      final glowPaint = Paint()
        ..color = (colors[id] ?? Colors.white).withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20);

      // Draw Bloom/Glow
      canvas.drawCircle(offset, 60, glowPaint);
      
      // Draw Core
      canvas.drawCircle(offset, 40, paint);
      
      // Draw Ring
      final ringPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;
      canvas.drawCircle(offset, 45, ringPaint);
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
