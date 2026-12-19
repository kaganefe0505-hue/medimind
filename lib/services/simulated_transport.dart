import '../core/protocol.dart';
import 'device_transport.dart';

class SimulatedTransport implements DeviceTransport {
  bool _stop = false;
  bool _connected = false;

  @override
  bool get isSimulation => true;

  @override
  Future<void> connect() async {
    await Future.delayed(const Duration(milliseconds: 1400));
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _connected = false;
  }

  @override
  Future<DeviceReply> send(DeviceCommand command) async {
    if (!_connected) return const DeviceReply(false, 'Cihaz bağlı değil');
    switch (command.type) {
      case CommandType.motorStop:
        _stop = true;
        return const DeviceReply(true, 'Durdurma komutu alındı');
      case CommandType.motorTest:
      case CommandType.motorDispense:
        _stop = false;
        var elapsed = 0;
        while (elapsed < command.durationMs && !_stop) {
          await Future.delayed(const Duration(milliseconds: 100));
          elapsed += 100;
        }
        return _stop
            ? const DeviceReply(false, 'İşlem kullanıcı tarafından durduruldu')
            : const DeviceReply(true, 'Motor döngüsü tamamlandı');
      case CommandType.ping:
      case CommandType.status:
        return const DeviceReply(true, 'Hazır');
    }
  }
}
