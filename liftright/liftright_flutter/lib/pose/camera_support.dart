// Picks the real camera implementation where dart:io exists (Android/iOS);
// web and tests get a stub, so the ML Kit plugin is never compiled for web.
export 'camera_pose_stub.dart' if (dart.library.io) 'camera_pose_source.dart';
