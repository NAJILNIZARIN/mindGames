import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class GhostRadarController extends GetxController
    with GetSingleTickerProviderStateMixin {
  CameraController? cameraController;
  final isCameraInitialized = false.obs;
  final ghosts = <Ghost>[].obs;

  // Animation for Radar
  late AnimationController radarController;

  @override
  void onInit() {
    super.onInit();
    _initCamera();
    _startRadar();
    radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  Future<void> _initCamera() async {
    var status = await Permission.camera.request();
    if (status.isGranted) {
      try {
        final cameras = await availableCameras();
        if (cameras.isNotEmpty) {
          cameraController = CameraController(
            cameras.first,
            ResolutionPreset.medium,
            enableAudio: false,
          );
          await cameraController!.initialize();
          isCameraInitialized.value = true;
        } else {
          _showError("No cameras found! The ghosts are hiding.");
        }
      } catch (e) {
        _showError("Camera error: $e");
      }
    } else {
      _showError("Permission denied! Ghosts are shy.");
    }
  }

  void _startRadar() {
    // Add a random ghost every few seconds
    addGhost();
    Future.delayed(const Duration(seconds: 5), () => addGhost());
    Future.delayed(const Duration(seconds: 10), () => addGhost());
  }

  void addGhost() {
    final random = Random();
    final names = [
      "Gym Bro Spirit",
      "The Pizza Lover",
      "Leg Day Skipper",
      "Lost Sock",
      "WiFi Stealer",
      "Fridge Haunter",
    ];
    ghosts.add(
      Ghost(
        top: 100 + random.nextDouble() * 400,
        left: 20 + random.nextDouble() * 300,
        name: names[random.nextInt(names.length)],
      ),
    );
  }

  void _showError(String msg) {
    Get.snackbar(
      "Radar Error",
      msg,
      backgroundColor: Colors.redAccent,
      colorText: Colors.white,
    );
  }

  @override
  void onClose() {
    cameraController?.dispose();
    radarController.dispose();
    super.onClose();
  }
}

class Ghost {
  final double top;
  final double left;
  final String name;
  Ghost({required this.top, required this.left, required this.name});
}

class GhostRadarView extends StatelessWidget {
  const GhostRadarView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GhostRadarController());

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('EMF Ghost Radar'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Camera Layer
          Obx(() {
            if (controller.isCameraInitialized.value) {
              return CameraPreview(controller.cameraController!);
            } else {
              return const Center(
                child: Text(
                  "Initializing Sensors...",
                  style: TextStyle(color: Colors.green),
                ),
              );
            }
          }),

          // Radar Overlay (Green Tint & Grid)
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [Colors.transparent, Colors.green.withOpacity(0.2)],
                radius: 1.5,
              ),
            ),
          ),

          // Rotating Radar Line
          AnimatedBuilder(
            animation: controller.radarController,
            builder: (context, child) {
              return CustomPaint(
                painter: RadarPainter(controller.radarController.value),
                child: Container(),
              );
            },
          ),

          // Ghosts
          Obx(
            () => Stack(
              children:
                  controller.ghosts.map((ghost) {
                    return Positioned(
                      top: ghost.top,
                      left: ghost.left,
                      child: Column(
                        children: [
                          const Icon(
                            Icons.bug_report,
                            color: Colors.red,
                            size: 40,
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            color: Colors.black54,
                            child: Text(
                              ghost.name,
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
            ),
          ),

          // HUD
          const Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Text(
              "SCANNING FREQUENCIES...",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.greenAccent,
                fontSize: 20,
                fontFamily: 'Courier',
                letterSpacing: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RadarPainter extends CustomPainter {
  final double rotationValue;
  RadarPainter(this.rotationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.green
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 * 0.8;

    // Draw Circles
    canvas.drawCircle(center, radius, paint);
    canvas.drawCircle(center, radius * 0.66, paint);
    canvas.drawCircle(center, radius * 0.33, paint);

    // Draw Sweep Line
    final linePaint =
        Paint()
          ..shader = SweepGradient(
            colors: [Colors.green.withOpacity(0), Colors.green],
            stops: const [0.7, 1.0],
            transform: GradientRotation(
              rotationValue * 2 * pi - pi / 2,
            ), // Adjust start
          ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, linePaint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
