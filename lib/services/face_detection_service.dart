import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class FaceDetectionService {
  final FaceDetector _faceDetector = FaceDetector(
    options: FaceDetectorOptions(
      enableLandmarks: true,
      performanceMode: FaceDetectorMode.accurate,
    ),
  );

  // Future<Map<String, double>?> extractFaceData(File image) async {
  //   final inputImage = InputImage.fromFile(image);
  //   final faces = await _faceDetector.processImage(inputImage);
  //   if (faces.isEmpty) return null;
  //   final face = faces.first;
  //   final leftEye = face.landmarks[FaceLandmarkType.leftEye];
  //   final rightEye = face.landmarks[FaceLandmarkType.rightEye];
  //   final nose = face.landmarks[FaceLandmarkType.noseBase];
  //   if (leftEye == null || rightEye == null || nose == null) {
  //     return null;
  //   }
  //   double eyeDistance = _distance(leftEye.position, rightEye.position);

  //   double noseLeft = _distance(nose.position, leftEye.position);

  //   double noseRight = _distance(nose.position, rightEye.position);

  //   return {
  //     "eyeRatio": noseLeft / eyeDistance,
  //     "noseRatio": noseRight / eyeDistance,
  //   };
  // }

  Future<Map<String, double>?> extractFaceData(File image) async {
    final inputImage = InputImage.fromFilePath(image.path);
    final faces = await _faceDetector.processImage(inputImage);

    if (faces.isEmpty) return null;

    final face = faces.first;

    // ✅ Reject small faces (improves accuracy)
    if (face.boundingBox.width < 200) {
      return null;
    }

    // ✅ Reject rotated faces
    if ((face.headEulerAngleY ?? 0).abs() > 15) {
      return null;
    }

    final leftEye = face.landmarks[FaceLandmarkType.leftEye];
    final rightEye = face.landmarks[FaceLandmarkType.rightEye];
    final nose = face.landmarks[FaceLandmarkType.noseBase];

    if (leftEye == null || rightEye == null || nose == null) {
      return null;
    }

    double eyeDistance = _distance(leftEye.position, rightEye.position);
    if (eyeDistance == 0) return null;

    double noseLeft = _distance(nose.position, leftEye.position);
    double noseRight = _distance(nose.position, rightEye.position);

    double eyeRatio = noseLeft / eyeDistance;
    double noseRatio = noseRight / eyeDistance;

    // 🔥 Normalize using face width (important)
    double faceWidth = face.boundingBox.width;

    eyeRatio = (eyeRatio / faceWidth).abs();
    noseRatio = (noseRatio / faceWidth).abs();

    eyeRatio = double.parse(eyeRatio.toStringAsFixed(5));
    noseRatio = double.parse(noseRatio.toStringAsFixed(5));

    return {"eyeRatio": eyeRatio, "noseRatio": noseRatio};
  }

  double _distance(Point a, Point b) {
    return sqrt(pow(a.x - b.x, 2) + pow(a.y - b.y, 2));
  }
}
