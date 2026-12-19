import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liftright_core/liftright_core.dart';

enum SourceState { idle, starting, running, error }

/// Where body keypoints come from: the phone camera with an on-device pose
/// model, or the built-in simulator (demos, web, tests).
abstract class PoseSource {
  String get label;
  bool get isSimulated;

  /// Keypoints per processed frame. A frame with no person has an empty map.
  Stream<PoseFrame> get frames;
  ValueNotifier<SourceState> get state;
  String? get error;

  /// Size of the (upright) image the keypoints refer to, once known.
  Size? get imageSize;

  /// Front camera previews are mirrored; overlays must mirror too.
  bool get mirrored;

  /// Idempotent: calling start while running does nothing.
  Future<void> start();
  Future<void> stop();

  /// Live picture behind the skeleton overlay.
  Widget buildPreview(BuildContext context);
  Future<void> dispose();
}
