import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:liftright_core/liftright_core.dart';
import 'package:permission_handler/permission_handler.dart';

import 'sensor_source.dart';

/// Real LiftRight sensors over BLE (protocol in liftright_core SensorProtocol,
/// firmware in /firmware). Pairing security: the firmware requires LE Secure
/// Connections bonding before it exposes the data characteristic (T3), so the
/// OS pairing dialog appears on first connect.
class BleSource implements SensorSource {
  final _state = StreamController<SourceState>.broadcast();
  final _disc = StreamController<List<SensorInfo>>.broadcast();
  final _samples = StreamController<SamplePair>.broadcast();
  final _found = <String, ScanResult>{};
  final _pairer = SamplePairer(maxLag: 20);
  SourceState _cur = SourceState.idle;
  StreamSubscription<List<ScanResult>>? _scanSub;
  final _subs = <StreamSubscription<dynamic>>[];
  BluetoothDevice? _tDev, _pDev;
  BluetoothCharacteristic? _tData, _pData, _tCtl, _pCtl;

  static final _service = Guid(SensorProtocol.serviceUuid);
  static final _dataChar = Guid(SensorProtocol.dataCharUuid);
  static final _ctlChar = Guid(SensorProtocol.controlCharUuid);

  @override
  String get label => 'Bluetooth sensors';
  @override
  Stream<SourceState> get state => _state.stream;
  @override
  SourceState get currentState => _cur;
  @override
  Stream<List<SensorInfo>> get discovered => _disc.stream;
  @override
  Stream<SamplePair> get samples => _samples.stream;
  @override
  int get droppedPackets => _pairer.droppedPackets;
  @override
  String? get thoraxId => _tDev?.remoteId.str;
  @override
  String? get pelvisId => _pDev?.remoteId.str;

  void _set(SourceState s) {
    _cur = s;
    _state.add(s);
  }

  static Future<bool> get supported async => FlutterBluePlus.isSupported;

  @override
  Future<void> startScan() async {
    if (!await FlutterBluePlus.isSupported) {
      _set(SourceState.error);
      throw StateError('Bluetooth LE is not supported on this device');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final r = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.notification, // foreground-service notification (F-07)
      ].request();
      if (r[Permission.bluetoothScan]!.isDenied || r[Permission.bluetoothConnect]!.isDenied) {
        _set(SourceState.error);
        throw StateError('Bluetooth permission is needed to find the sensors');
      }
    }
    if (FlutterBluePlus.adapterStateNow != BluetoothAdapterState.on) {
      await FlutterBluePlus.adapterState
          .where((s) => s == BluetoothAdapterState.on)
          .first
          .timeout(const Duration(seconds: 5), onTimeout: () => throw StateError('Turn Bluetooth on'));
    }
    _found.clear();
    _set(SourceState.scanning);
    await _scanSub?.cancel();
    _scanSub = FlutterBluePlus.onScanResults.listen((results) {
      for (final r in results) {
        _found[r.device.remoteId.str] = r;
      }
      _disc.add([
        for (final r in _found.values)
          SensorInfo(r.device.remoteId.str,
              r.advertisementData.advName.isEmpty ? r.device.remoteId.str : r.advertisementData.advName, r.rssi)
      ]);
    });
    await FlutterBluePlus.startScan(withServices: [_service], timeout: const Duration(seconds: 15));
  }

  @override
  Future<void> stopScan() async {
    await FlutterBluePlus.stopScan();
    await _scanSub?.cancel();
    if (_cur == SourceState.scanning) _set(SourceState.idle);
  }

  @override
  Future<void> connect({required SensorInfo thorax, required SensorInfo pelvis}) async {
    if (thorax.id == pelvis.id) throw ArgumentError('Pick two different sensors');
    await stopScan();
    _set(SourceState.connecting);
    try {
      _tDev = BluetoothDevice.fromId(thorax.id);
      _pDev = BluetoothDevice.fromId(pelvis.id);
      // MTU >= 66 needed for 5-sample packets (63 bytes + 3 ATT header).
      await _tDev!.connect(mtu: 128, timeout: const Duration(seconds: 15));
      await _pDev!.connect(mtu: 128, timeout: const Duration(seconds: 15));
      final t = await _chars(_tDev!), p = await _chars(_pDev!);
      _tData = t.$1;
      _tCtl = t.$2;
      _pData = p.$1;
      _pCtl = p.$2;
      for (final d in [_tDev!, _pDev!]) {
        _subs.add(d.connectionState.listen((s) {
          if (s == BluetoothConnectionState.disconnected && _cur != SourceState.idle) {
            _set(SourceState.error);
          }
        }));
      }
      _set(SourceState.connected);
    } catch (e) {
      _set(SourceState.error);
      rethrow;
    }
  }

  Future<(BluetoothCharacteristic, BluetoothCharacteristic)> _chars(BluetoothDevice d) async {
    final services = await d.discoverServices();
    final svc = services.firstWhere((s) => s.uuid == _service,
        orElse: () => throw StateError('${d.remoteId.str} is not a LiftRight sensor'));
    BluetoothCharacteristic find(Guid g) => svc.characteristics
        .firstWhere((c) => c.uuid == g, orElse: () => throw StateError('missing characteristic $g'));
    return (find(_dataChar), find(_ctlChar));
  }

  @override
  Future<void> identify(SensorRole role) async {
    final c = role == SensorRole.thorax ? _tCtl : _pCtl;
    await c?.write([SensorProtocol.opBlink]);
  }

  @override
  Future<void> startStreaming() async {
    if (_tData == null || _pData == null) throw StateError('Not connected');
    void listen(BluetoothCharacteristic c, bool thorax) {
      _subs.add(c.onValueReceived.listen((bytes) {
        try {
          final pkt = SensorProtocol.decode(Uint8List.fromList(bytes));
          thorax ? _pairer.addThorax(pkt.seq, pkt.samples) : _pairer.addPelvis(pkt.seq, pkt.samples);
          for (final p in _pairer.drain()) {
            _samples.add(p);
          }
        } on FormatException {
          // Malformed packet: drop it. Counted implicitly via seq gaps.
        }
      }));
    }

    listen(_tData!, true);
    listen(_pData!, false);
    await _tData!.setNotifyValue(true);
    await _pData!.setNotifyValue(true);
    await _tCtl!.write([SensorProtocol.opStart]);
    await _pCtl!.write([SensorProtocol.opStart]);
    _set(SourceState.streaming);
  }

  @override
  Future<void> stopStreaming() async {
    try {
      await _tCtl?.write([SensorProtocol.opStop]);
      await _pCtl?.write([SensorProtocol.opStop]);
      await _tData?.setNotifyValue(false);
      await _pData?.setNotifyValue(false);
    } catch (_) {
      // Sensor may already be gone; disconnect handles cleanup.
    }
    if (_cur == SourceState.streaming) _set(SourceState.connected);
  }

  @override
  Future<void> disconnect() async {
    await stopStreaming();
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    await _tDev?.disconnect();
    await _pDev?.disconnect();
    _tDev = _pDev = null;
    _tData = _pData = _tCtl = _pCtl = null;
    _set(SourceState.idle);
  }
}
