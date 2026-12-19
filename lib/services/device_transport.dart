import '../core/protocol.dart';

/// Cihaz iletişim katmanı. Simülasyon ve gerçek BLE aynı arayüzü kullanır.
abstract class DeviceTransport {
  bool get isSimulation;
  Future<void> connect();
  Future<void> disconnect();
  Future<DeviceReply> send(DeviceCommand command);
}
