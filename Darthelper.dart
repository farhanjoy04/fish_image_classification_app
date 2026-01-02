import 'dart:typed_data';
import 'package:flutter/services.dart';

class PyTorchBridge {
  static const MethodChannel _channel = MethodChannel('com.joy.my_fish/pytorch');

  static Future<Map<dynamic, dynamic>> initModel() async {
    final ByteData modelData =
    await rootBundle.load('assets/model/xception_pim_fish7_MOBILE_OPT.ptl');
    final ByteData labelsData =
    await rootBundle.load('assets/model/classes.json');

    final res = await _channel.invokeMethod('initModel', {
      'modelBytes': modelData.buffer.asUint8List(),
      'labelsBytes': labelsData.buffer.asUint8List(),
    });

    return res as Map<dynamic, dynamic>;
  }

  static Future<Map<dynamic, dynamic>> predict(String imagePath) async {
    final res = await _channel.invokeMethod('predict', {
      'imagePath': imagePath,
    });
    return res as Map<dynamic, dynamic>;
  }
}
