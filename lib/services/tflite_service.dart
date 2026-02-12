import 'dart:io';
import 'package:flutter_tflite/flutter_tflite.dart';

class TfliteService {
  bool _isModelLoaded = false;

  Future<void> loadModel() async {
    if (_isModelLoaded) return;

    try {
      String? res = await Tflite.loadModel(
        model: "assets/model_unquant.tflite",
        labels: "assets/labels.txt",
        numThreads: 1, // defaults to 1
        isAsset:
            true, // defaults to true, set to false to load resources from local file system
        useGpuDelegate:
            false, // defaults to false, set to true to use GPU delegate
      );
      print("Model Loaded: $res");
      _isModelLoaded = true;
    } catch (e) {
      print("Failed to load model: $e");
    }
  }

  Future<List<dynamic>?> classifyImage(File image) async {
    if (!_isModelLoaded) {
      await loadModel();
    }

    try {
      var recognitions = await Tflite.runModelOnImage(
        path: image.path,
        numResults: 4, // Get top 4 results
        threshold: 0.1, // Confidence threshold
        imageMean: 127.5,
        imageStd: 127.5,
      );
      return recognitions;
    } catch (e) {
      print("Failed to run model: $e");
      return null;
    }
  }

  void dispose() {
    Tflite.close();
    _isModelLoaded = false;
  }
}
