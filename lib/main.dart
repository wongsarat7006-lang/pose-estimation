import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:permission_handler/permission_handler.dart';

late List<CameraDescription> cameras;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  cameras = await availableCameras();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF14B8A6),
          brightness: Brightness.dark,
        ),
      ),
      home: const PoseDetectionScreen(),
    );
  }
}

class PoseDetectionScreen extends StatefulWidget {
  const PoseDetectionScreen({super.key});

  @override
  State<PoseDetectionScreen> createState() => _PoseDetectionScreenState();
}

class _PoseDetectionScreenState extends State<PoseDetectionScreen> {
  CameraController? _cameraController;
  bool _isProcessing = false;
  PoseDetector? _poseDetector;
  List<Pose> _poses = [];
  String _poseDescription = 'กำลังรอการตรวจจับท่าทาง...';
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    await Permission.camera.request();
    if (await Permission.camera.isGranted) {
      _poseDetector = PoseDetector(
        options: PoseDetectorOptions(
          mode: PoseDetectionMode.stream,
        ),
      );
      _startCamera();
    } else {
      if (!mounted) return;
      setState(() {
        _permissionDenied = true;
      });
    }
  }

  void _startCamera() {
    final controller = CameraController(
      cameras.first,
      ResolutionPreset.medium,
      enableAudio: false,
    );
    _cameraController = controller;

    controller.initialize().then((_) {
      if (!mounted) return;

      controller.startImageStream((CameraImage image) {
        if (_isProcessing) return;

        _isProcessing = true;
        _processCameraImage(image);
      });

      setState(() {});
    });
  }

  Future<void> _processCameraImage(CameraImage image) async {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();

      final Size imageSize =
          Size(image.width.toDouble(), image.height.toDouble());

      final camera = cameras.first;
      final imageRotation =
          InputImageRotationValue.fromRawValue(camera.sensorOrientation) ??
              InputImageRotation.rotation0deg;

      final inputImageFormat =
          InputImageFormatValue.fromRawValue(image.format.raw) ??
              InputImageFormat.nv21;

      final planeData = image.planes.map(
        (Plane plane) {
          return InputImagePlaneMetadata(
            bytesPerRow: plane.bytesPerRow,
            height: plane.height,
            width: plane.width,
          );
        },
      ).toList();

      final inputImageData = InputImageData(
        size: imageSize,
        imageRotation: imageRotation,
        inputImageFormat: inputImageFormat,
        planeData: planeData,
      );

      final inputImage = InputImage.fromBytes(
        bytes: bytes,
        inputImageData: inputImageData,
      );

      final poses = await _poseDetector!.processImage(inputImage);

      setState(() {
        _poses = poses;
        if (poses.isNotEmpty) {
          _poseDescription = describePose(poses.first);
        } else {
          _poseDescription = 'ไม่พบคนในภาพ';
        }
      });
    } catch (e) {
      print('Error detecting pose: $e');
    } finally {
      _isProcessing = false;
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _poseDetector?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_permissionDenied) {
      return const Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'ไม่ได้รับอนุญาตให้ใช้กล้อง กรุณาอนุญาตการใช้งานกล้องเพื่อตรวจจับท่าทาง',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final controller = _cameraController;
    if (controller == null || !controller.value.isInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          CameraPreview(controller),
          CustomPaint(
            painter: PosePainter(_poses, controller.value.previewSize!),
            child: Container(),
          ),
          Positioned(
            top: 36,
            left: 16,
            right: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _poseDescription,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String describePose(Pose pose) {
  final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rightShoulder = pose.landmarks[PoseLandmarkType.rightShoulder];
  final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
  final rightElbow = pose.landmarks[PoseLandmarkType.rightElbow];
  final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];
  final rightWrist = pose.landmarks[PoseLandmarkType.rightWrist];
  final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
  final rightHip = pose.landmarks[PoseLandmarkType.rightHip];
  final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee];
  final rightKnee = pose.landmarks[PoseLandmarkType.rightKnee];

  if (leftShoulder == null || rightShoulder == null) {
    return 'ไม่พบข้อมูลลำตัว';
  }

  final bool leftArmRaised = leftElbow != null &&
      leftWrist != null &&
      leftElbow.y < leftShoulder.y &&
      leftWrist.y < leftShoulder.y;

  final bool rightArmRaised = rightElbow != null &&
      rightWrist != null &&
      rightElbow.y < rightShoulder.y &&
      rightWrist.y < rightShoulder.y;

  final bool kneeling = (leftKnee != null && rightKnee != null) &&
      (leftKnee.y > leftShoulder.y * 1.1 ||
          rightKnee.y > rightShoulder.y * 1.1);

  final bool bodyLeaningForward = leftHip != null &&
      rightHip != null &&
      leftShoulder != null &&
      rightShoulder != null &&
      (leftHip.y > leftShoulder.y || rightHip.y > rightShoulder.y);

  if (leftArmRaised && rightArmRaised) {
    return 'กำลังยกมือทั้งสองข้าง';
  }
  if (leftArmRaised) {
    return 'กำลังยกมือซ้าย';
  }
  if (rightArmRaised) {
    return 'กำลังยกมือขวา';
  }
  if (kneeling) {
    return 'กำลังคุกเข่า';
  }
  if (bodyLeaningForward) {
    return 'กำลังก้มตัว';
  }

  return 'กำลังยืนตรง';
}

class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size imageSize;

  PosePainter(this.poses, this.imageSize);

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / imageSize.height;
    final double scaleY = size.height / imageSize.width;

    final Paint paint = Paint()
      ..color = Colors.green
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    for (final pose in poses) {
      for (final landmark in PoseLandmarkType.values) {
        final PoseLandmark? point = pose.landmarks[landmark];
        if (point != null) {
          final x = size.width - (point.x * scaleX);
          final y = point.y * scaleY;
          canvas.drawCircle(Offset(x, y), 4, paint);
        }
      }

      // Optional: draw lines between common joint pairs
      void drawLine(PoseLandmarkType type1, PoseLandmarkType type2) {
        final p1 = pose.landmarks[type1];
        final p2 = pose.landmarks[type2];
        if (p1 != null && p2 != null) {
          final x1 = size.width - (p1.x * scaleX);
          final y1 = p1.y * scaleY;
          final x2 = size.width - (p2.x * scaleX);
          final y2 = p2.y * scaleY;
          canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
        }
      }

      // Connect some key joints
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder);
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow);
      drawLine(PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);
      drawLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow);
      drawLine(PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist);
      drawLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip);
      drawLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip);
      drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip);
      drawLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee);
      drawLine(PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle);
      drawLine(PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee);
      drawLine(PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle);
    }
  }

  @override
  bool shouldRepaint(PosePainter oldDelegate) => true;
}
