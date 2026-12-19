# MediMind – Sürüm 0.1 (Panel + Cihaz kontrolü, simülasyon modu)

## Kurulum
```bash
flutter create --org com.medimind --project-name medimind --platforms android .
# flutter create mevcut lib/ ve pubspec.yaml dosyalarını ezmez; ezerse bu paketten geri kopyalayın.
flutter pub get
flutter run            # emülatör veya USB ile bağlı telefon
flutter build apk --release   # build/app/outputs/flutter-apk/app-release.apk
```

## Mimari
- `core/` tema ve BLE protokol taslağı (UUID'ler + komutlar tek dosyada)
- `services/` `DeviceTransport` arayüzü, `SimulatedTransport`, Riverpod `DeviceController`
- `screens/` açılış, panel, cihaz kontrolü
Gerçek BLE: `BleTransport implements DeviceTransport` yazıp `transportProvider`'ı değiştirmek yeterli.

## ESP32 protokol taslağı v0.1 (firmware ile eşleşmedi)
Metin komutlar, UTF-8, satır sonu `\n`: `PING`, `STATUS`, `MOTOR:TEST:<ms>`, `MOTOR:DISPENSE:<ms>`, `MOTOR:STOP`
Yanıt: `OK:<mesaj>` veya `ERR:<kod>:<mesaj>`
