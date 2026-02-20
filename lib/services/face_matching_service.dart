class FaceMatchingService {
  double calculateDifference(
    Map<String, double> stored,
    Map<String, double> current,
  ) {
    double eyeDiff = (stored["eyeRatio"]! - current["eyeRatio"]!).abs();

    double noseDiff = (stored["noseRatio"]! - current["noseRatio"]!).abs();

    // ✅ Weighted difference
    double score = (eyeDiff * 0.7) + (noseDiff * 0.3);

    return score;
  }
}
