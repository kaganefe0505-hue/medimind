import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/protocol.dart';
import 'device_transport.dart';
import 'simulated_transport.dart';

enum LinkState { disconnected, connecting, connected }

enum MotorState { idle, running }

enum DeviceMode { test, dispense }

class LogEntry {
  final DateTime time;
  final String text;
  final bool isError;
  const LogEntry(this.time, this.text, {this.isError = false});
}

class DeviceState {
  final LinkState link;
  final MotorState motor;
  final DeviceMode mode;
  final DateTime? lastConnected;
  final DateTime? lastOpTime;
  final String? lastResult;
  final String? error;
  final List<LogEntry> log;

  const DeviceState({
    this.link = LinkState.disconnected,
    this.motor = MotorState.idle,
    this.mode = DeviceMode.test,
    this.lastConnected,
    this.lastOpTime,
    this.lastResult,
    this.error,
    this.log = const [],
  });

  DeviceState copyWith({
    LinkState? link,
    MotorState? motor,
    DeviceMode? mode,
    DateTime? lastConnected,
    DateTime? lastOpTime,
    String? lastResult,
    String? error,
    bool clearError = false,
    List<LogEntry>? log,
  }) =>
      DeviceState(
        link: link ?? this.link,
        motor: motor ?? this.motor,
        mode: mode ?? this.mode,
        lastConnected: lastConnected ?? this.lastConnected,
        lastOpTime: lastOpTime ?? this.lastOpTime,
        lastResult: lastResult ?? this.lastResult,
        error: clearError ? null : (error ?? this.error),
        log: log ?? this.log,
      );
}

/// Gerçek BLE hazır olduğunda bu provider BleTransport döndürecek.
final transportProvider = Provider<DeviceTransport>((ref) => SimulatedTransport());

final deviceProvider =
    NotifierProvider<DeviceController, DeviceState>(DeviceController.new);

class DeviceController extends Notifier<DeviceState> {
  static const _testMs = 3000;
  static const _dispenseMs = 2500;

  DeviceTransport get _t => ref.read(transportProvider);

  @override
  DeviceState build() => const DeviceState();

  void _log(String text, {bool isError = false}) {
    final next = [LogEntry(DateTime.now(), text, isError: isError), ...state.log];
    state = state.copyWith(log: next.take(50).toList());
  }

  Future<void> connect() async {
    if (state.link != LinkState.disconnected) return;
    state = state.copyWith(link: LinkState.connecting, clearError: true);
    _log('Bağlanılıyor…');
    try {
      await _t.connect();
      state = state.copyWith(link: LinkState.connected, lastConnected: DateTime.now());
      _log('Cihaza bağlanıldı');
    } catch (e) {
      state = state.copyWith(link: LinkState.disconnected, error: 'Bağlantı kurulamadı');
      _log('Bağlantı hatası: $e', isError: true);
    }
  }

  Future<void> disconnect() async {
    if (state.link != LinkState.connected) return;
    if (state.motor == MotorState.running) await stop();
    await _t.disconnect();
    state = state.copyWith(link: LinkState.disconnected, motor: MotorState.idle);
    _log('Bağlantı kesildi');
  }

  void setMode(DeviceMode mode) {
    if (state.motor == MotorState.running) return;
    state = state.copyWith(mode: mode);
    _log(mode == DeviceMode.test ? 'Test moduna geçildi' : 'Dağıtım moduna geçildi');
  }

  Future<void> run() async {
    if (state.link != LinkState.connected || state.motor == MotorState.running) return;
    final isTest = state.mode == DeviceMode.test;
    final cmd = isTest
        ? const DeviceCommand(CommandType.motorTest, durationMs: _testMs)
        : const DeviceCommand(CommandType.motorDispense, durationMs: _dispenseMs);
    state = state.copyWith(motor: MotorState.running, clearError: true);
    _log(isTest ? 'Mekanizma testi başladı' : 'Dağıtım başladı');
    try {
      final reply = await _t.send(cmd);
      final suffix = isTest ? '' : ' Aktarım doğrulanmadı (sensör yok).';
      state = state.copyWith(
        motor: MotorState.idle,
        lastOpTime: DateTime.now(),
        lastResult: '${reply.message}.$suffix'.replaceAll('..', '.'),
        error: reply.ok ? null : reply.message,
        clearError: reply.ok,
      );
      _log(reply.message, isError: !reply.ok);
    } catch (e) {
      state = state.copyWith(
        motor: MotorState.idle,
        lastOpTime: DateTime.now(),
        lastResult: 'İşlem başarısız',
        error: 'İletişim hatası',
      );
      _log('İletişim hatası: $e', isError: true);
    }
  }

  Future<void> stop() async {
    if (state.motor != MotorState.running) return;
    await _t.send(const DeviceCommand(CommandType.motorStop));
    _log('Durdurma komutu gönderildi');
  }
}
