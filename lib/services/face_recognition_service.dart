import 'dart:math';
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceRecognitionService {
  late Interpreter _interpreter;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/models/mobilefacenet.tflite',
    );
  }

  List<double> generateEmbedding(List input) {
    var output = List.filled(192, 0).reshape([1, 192]);
    _interpreter.run(input, output);
    return List<double>.from(output[0]);
  }

  double cosineSimilarity(List<double> e1, List<double> e2) {
    double dot = 0;
    double norm1 = 0;
    double norm2 = 0;

    for (int i = 0; i < e1.length; i++) {
      dot += e1[i] * e2[i];
      norm1 += e1[i] * e1[i];
      norm2 += e2[i] * e2[i];
    }

    return dot / (sqrt(norm1) * sqrt(norm2));
  }
}
