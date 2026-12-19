import 'dart:async';
import 'dart:io' show Platform;

import 'package:camera/camera.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:liftright_core/liftright_core.dart';

import 'pose_source.dart';

bool get cameraPoseSupported => Platform.isAndroid || Platform.isIOS;

PoseSource? createCameraPoseSource({bool frontCamera = false}) =>
    cameraPoseSupported ? CameraPoseSource(frontCamera: frontCamera) : null;

const _lmMap = {
  PoseLandmarkType.nose: Lm.nose,
  PoseLandmarkType.leftShoulder: Lm.leftShoulder,
  PoseLandmarkType.rightShoulder: Lm.rightShoulder,
  PoseLandmarkType.leftHip: Lm.leftHip,
  PoseLandmarkType.rightHip: Lm.rightHip,
  PoseLandmarkType.leftKnee: Lm.leftKnee,
  PoseLandmarkType.rightKnee: Lm.rightKnee,
  PoseLandmarkType.leftAnkle: Lm.leftAnkle,
  PoseLandmarkType.rightAnkle: Lm.rightAnkle,
};

/// Phone camera + ML Kit pose detection, fully on-device.
///
/// Privacy: camera frames live only in memory long enough to run the pose
/// model. They are never written to storage or sent anywhere; only the nine
/// keypoints below leave this class.
class CameraPoseSource implements PoseSource {
  final bool frontCamera;
  final _frames = StreamController<PoseFrame>.broadcast();
  @override
  final ValueNotifier<SourceState> state = ValueNotifier(SourceState.idle);
  @override
  String? error;
  @override
  Size? imageSize;
  CameraController? _ctl;
  CameraDescription? _desc;
  PoseDetector? _detector;
  final _clock = Stopwatch();
  bool _busy = false;

  CameraPoseSource({this.frontCamera = false});

  @override
  String get label => frontCamera ? 'Front camera' : 'Back camera';
  @override
  bool get isSimulated => false;
  @override
  Stream<PoseFrame> get frames => _frames.stream;
  @override
  bool get mirrored => frontCamera;

  @override
  Future<void> start() async {
    if (state.value == SourceState.running ||
        state.value == SourceState.starting) {
      return;
    }
    state.value = SourceState.starting;
    error = null;
    try {
      final cams = await availableCameras();
      final want = frontCamera
          ? CameraLensDirection.front
          : CameraLensDirection.back;
      _desc = cams.firstWhere(
        (c) => c.lensDirection == want,
        orElse: () => cams.first,
      );
      _ctl = CameraController(
        _desc!,
        ResolutionPreset.medium, // pose models need ~256 px; more costs battery
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );
      await _ctl!.initialize();
      _detector = PoseDetector(
        options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
      );
      _clock
        ..reset()
        ..start();
      await _ctl!.startImageStream(_onImage);
      state.value = SourceState.running;
    } on CameraException catch (e) {
      error = e.code.contains('Access')
          ? 'Camera permission is off. Allow it in system settings to use LiftRight.'
          : 'Camera error: ${e.description ?? e.code}';
      state.value = SourceState.error;
    } catch (e) {
      error = 'Camera error: $e';
      state.value = SourceState.error;
    }
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy) return; // drop frames while the model is busy
    _busy = true;
    try {
      final input = _toInputImage(image);
      if (input == null) return;
      final t = _clock.elapsedMicroseconds / 1000;
      final poses = await _detector!.processImage(input);
      final lm = <Lm, Landmark>{};
      if (poses.isNotEmpty) {
        for (final e in poses.first.landmarks.entries) {
          final k = _lmMap[e.key];
          if (k != null) {
            lm[k] = Landmark(
              e.value.x,
              e.value.y,
              e.value.z,
              e.value.likelihood,
            );
          }
        }
      }
      if (!_frames.isClosed) _frames.add(PoseFrame(t, lm));
    } catch (_) {
      // A failed frame is simply a lost frame; the pipeline handles gaps.
    } finally {
      _busy = false;
    }
  }

  static const _deviceRotation = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  InputImage? _toInputImage(CameraImage image) {
    final sensor = _desc!.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensor);
    } else {
      var comp = _deviceRotation[_ctl!.value.deviceOrientation];
      if (comp == null) return null;
      comp = _desc!.lensDirection == CameraLensDirection.front
          ? (sensor + comp) % 360
          : (sensor - comp + 360) % 360;
      rotation = InputImageRotationValue.fromRawValue(comp);
    }
    if (rotation == null) return null;
    final format = InputImageFormatValue.fromRawValue(image.format.raw as int);
    if (format == null ||
        (Platform.isAndroid && format != InputImageFormat.nv21) ||
        (Platform.isIOS && format != InputImageFormat.bgra8888) ||
        image.planes.length != 1) {
      return null;
    }
    final w = image.width.toDouble(), h = image.height.toDouble();
    final quarter =
        rotation == InputImageRotation.rotation90deg ||
        rotation == InputImageRotation.rotation270deg;
    imageSize = quarter
        ? Size(h, w)
        : Size(w, h); // keypoints are in the upright image
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(w, h),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  @override
  Future<void> stop() async {
    final c = _ctl;
    _ctl = null;
    if (c != null) {
      try {
        if (c.value.isStreamingImages) await c.stopImageStream();
      } catch (_) {}
      await c.dispose();
    }
    await _detector?.close();
    _detector = null;
    _clock.stop();
    if (state.value != SourceState.error) state.value = SourceState.idle;
  }

  @override
  Widget buildPreview(BuildContext context) {
    final c = _ctl;
    if (c == null || !c.value.isInitialized) {
      return const ColoredBox(color: Colors.black);
    }
    return CameraPreview(c);
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _frames.close();
  }
}
