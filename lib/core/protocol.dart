/// MediMind <-> ESP32 BLE protokolü (TASLAK v0.1).
/// Firmware henüz kesinleşmedi; bu değerler örnektir ve firmware ile
/// eşleştirilirken yalnızca bu dosya güncellenir.
class BleConfig {
  static const deviceNamePrefix = 'MediMind';
  // Örnek UUID'ler (Nordic UART tabanlı taslak)
  static const serviceUuid = '6e400001-b5a3-f393-e0a9-e50e24dcca9e';
  static const commandCharUuid = '6e400002-b5a3-f393-e0a9-e50e24dcca9e'; // yaz
  static const notifyCharUuid = '6e400003-b5a3-f393-e0a9-e50e24dcca9e'; // bildirim
}

enum CommandType { ping, status, motorTest, motorDispense, motorStop }

/// Metin tabanlı komutlar (UTF-8, satır sonu '\n'):
///   PING | STATUS | MOTOR:TEST:<ms> | MOTOR:DISPENSE:<ms> | MOTOR:STOP
/// Yanıtlar: OK:<mesaj> | ERR:<kod>:<mesaj>
class DeviceCommand {
  final CommandType type;
  final int durationMs;
  const DeviceCommand(this.type, {this.durationMs = 0});

  String encode() {
    switch (type) {
      case CommandType.ping:
        return 'PING\n';
      case CommandType.status:
        return 'STATUS\n';
      case CommandType.motorTest:
        return 'MOTOR:TEST:$durationMs\n';
      case CommandType.motorDispense:
        return 'MOTOR:DISPENSE:$durationMs\n';
      case CommandType.motorStop:
        return 'MOTOR:STOP\n';
    }
  }
}

class DeviceReply {
  final bool ok;
  final String message;
  const DeviceReply(this.ok, this.message);
}
