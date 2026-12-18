import 'dart:async';

import 'package:liftright_core/liftright_core.dart';

enum SensorRole { thorax, pelvis }

enum SourceState { idle, scanning, connecting, connected, streaming, error }

class SensorInfo {
  final String id;
  final String name;
  final int? rssi;
  const SensorInfo(this.id, this.name, [this.rssi]);
}

/// A paired thorax + pelvis sample at 100 Hz.
typedef SamplePair = (ImuSample thorax, ImuSample pelvis);

/// Abstraction over real BLE sensors and the built-in simulator.
abstract class SensorSource {
  String get label;
  Stream<SourceState> get state;
  SourceState get currentState;

  /// Sensors found while scanning (BLE) or the two virtual ones (simulator).
  Stream<List<SensorInfo>> get discovered;
  Future<void> startScan();
  Future<void> stopScan();

  /// Connect two sensors and assign roles (F-01).
  Future<void> connect({required SensorInfo thorax, required SensorInfo pelvis});
  Future<void> disconnect();

  /// Make one sensor blink/buzz so the user can confirm which is which.
  Future<void> identify(SensorRole role);

  /// Paired 100 Hz samples while streaming.
  Stream<SamplePair> get samples;
  Future<void> startStreaming();
  Future<void> stopStreaming();

  /// Link quality counters (dropped packets, resyncs).
  int get droppedPackets;
  String? get thoraxId;
  String? get pelvisId;
}
