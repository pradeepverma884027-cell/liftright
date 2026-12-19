import 'pose_source.dart';

/// No camera pose detection on this platform.
bool get cameraPoseSupported => false;
PoseSource? createCameraPoseSource({bool frontCamera = false}) => null;
