// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import 'package:app0821/main.dart';

void main() {
  group('Pose description', () {
    test('describes raised arms as a clear action', () {
      final pose = Pose(
        landmarks: {
          PoseLandmarkType.leftShoulder: PoseLandmark(
            type: PoseLandmarkType.leftShoulder,
            x: 0.35,
            y: 0.25,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.rightShoulder: PoseLandmark(
            type: PoseLandmarkType.rightShoulder,
            x: 0.65,
            y: 0.25,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.leftElbow: PoseLandmark(
            type: PoseLandmarkType.leftElbow,
            x: 0.28,
            y: 0.15,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.rightElbow: PoseLandmark(
            type: PoseLandmarkType.rightElbow,
            x: 0.72,
            y: 0.15,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.leftWrist: PoseLandmark(
            type: PoseLandmarkType.leftWrist,
            x: 0.25,
            y: 0.08,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.rightWrist: PoseLandmark(
            type: PoseLandmarkType.rightWrist,
            x: 0.75,
            y: 0.08,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.leftHip: PoseLandmark(
            type: PoseLandmarkType.leftHip,
            x: 0.40,
            y: 0.55,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.rightHip: PoseLandmark(
            type: PoseLandmarkType.rightHip,
            x: 0.60,
            y: 0.55,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.leftKnee: PoseLandmark(
            type: PoseLandmarkType.leftKnee,
            x: 0.45,
            y: 0.75,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.rightKnee: PoseLandmark(
            type: PoseLandmarkType.rightKnee,
            x: 0.55,
            y: 0.75,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.leftAnkle: PoseLandmark(
            type: PoseLandmarkType.leftAnkle,
            x: 0.42,
            y: 0.90,
            z: 0.0,
            likelihood: 1.0,
          ),
          PoseLandmarkType.rightAnkle: PoseLandmark(
            type: PoseLandmarkType.rightAnkle,
            x: 0.58,
            y: 0.90,
            z: 0.0,
            likelihood: 1.0,
          ),
        },
      );

      expect(describePose(pose), contains('ยกมือ'));
    });
  });
}
