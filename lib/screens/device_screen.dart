import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../services/device_controller.dart';
import '../widgets/common.dart';

class DeviceScreen extends ConsumerWidget {
  const DeviceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(deviceProvider);
    final ctrl = ref.read(deviceProvider.notifier);
    final sim = ref.watch(transportProvider).isSimulation;
    final connected = d.link == LinkState.connected;
    final running = d.motor == MotorState.running;
    final isTest = d.mode == DeviceMode.test;
    final fmt = DateFormat('d MMM, HH:mm:ss', 'tr_TR');

    final linkText = switch (d.link) {
      LinkState.connected => 'Bağlı',
      LinkState.connecting => 'Bağlanıyor…',
      LinkState.disconnected => 'Bağlı değil',
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(children: [
          const Expanded(
            child: Text('Cihaz kontrolü', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          ),
          if (sim) const Pill('Simülasyon', color: C.warn),
        ]),
        if (sim)
          const Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text('Gerçek donanım bağlı değil. Komutlar sanal cihaza gider.',
                style: TextStyle(color: C.text2, fontSize: 13)),
          ),
        const SizedBox(height: 18),
        AppCard(
          child: Column(children: [
            _Row('ESP32 bağlantısı', linkText,
                color: connected ? C.ok : (d.link == LinkState.connecting ? C.warn : C.text2)),
            _Row('Motor', running ? 'Çalışıyor' : 'Beklemede', color: running ? C.blue : C.text2),
            _Row('Mekanizma', running ? 'Aktif' : (connected ? 'Hazır' : 'Kullanılamıyor')),
            _Row('Son bağlantı', d.lastConnected == null ? '—' : fmt.format(d.lastConnected!)),
            _Row('Son işlem', d.lastResult ?? '—'),
            _Row('Hata', d.error ?? 'Yok', color: d.error == null ? C.text2 : C.error, last: true),
          ]),
        ),
        const SizedBox(height: 16),
        SegmentedButton<DeviceMode>(
          segments: const [
            ButtonSegment(value: DeviceMode.test, label: Text('Test modu'), icon: Icon(Icons.science_outlined)),
            ButtonSegment(value: DeviceMode.dispense, label: Text('Dağıtım modu'), icon: Icon(Icons.medication_outlined)),
          ],
          selected: {d.mode},
          onSelectionChanged: running ? null : (s) => ctrl.setMode(s.first),
        ),
        const SizedBox(height: 10),
        Text(
          isTest
              ? 'Yalnızca güvenli koşullarda ve temsili nesnelerle test edin.'
              : 'Dağıtım modu gerçek aktarım içindir. Sensör olmadığından aktarım doğrulanmaz.',
          style: TextStyle(color: isTest ? C.text2 : C.warn, fontSize: 12.5, height: 1.4),
        ),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: d.link == LinkState.connecting
              ? null
              : () => connected ? ctrl.disconnect() : ctrl.connect(),
          style: connected ? FilledButton.styleFrom(backgroundColor: C.card, foregroundColor: C.text) : null,
          child: Text(connected ? 'Bağlantıyı kes' : 'Cihaza bağlan'),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: (connected && !running) ? () => _run(context, ctrl, isTest) : null,
          child: Text(isTest ? 'Mekanizmayı test et' : 'İlacı aktar'),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: running ? ctrl.stop : null,
          style: FilledButton.styleFrom(backgroundColor: C.error, foregroundColor: Colors.white),
          child: const Text('İşlemi durdur'),
        ),
        const SizedBox(height: 22),
        const Text('Cihaz günlüğü', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        const SizedBox(height: 10),
        AppCard(
          child: d.log.isEmpty
              ? const Text('Kayıt yok.', style: TextStyle(color: C.text2, fontSize: 13))
              : Column(
                  children: [
                    for (final e in d.log.take(8))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(DateFormat('HH:mm:ss').format(e.time),
                              style: const TextStyle(color: C.text2, fontSize: 12)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(e.text,
                                style: TextStyle(fontSize: 13, color: e.isError ? C.error : C.text)),
                          ),
                        ]),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _run(BuildContext context, DeviceController ctrl, bool isTest) async {
    if (isTest) return ctrl.run();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: C.card,
        title: const Text('Aktarımı başlat?'),
        content: const Text('Motor çalışacak ve içerik çıkışa taşınacak. Devam etmek istiyor musunuz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Başlat')),
        ],
      ),
    );
    if (ok == true) await ctrl.run();
  }
}

class _Row extends StatelessWidget {
  final String label, value;
  final Color color;
  final bool last;
  const _Row(this.label, this.value, {this.color = C.text, this.last = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(bottom: last ? 0 : 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 4, child: Text(label, style: const TextStyle(color: C.text2, fontSize: 13))),
          Expanded(
            flex: 6,
            child: Text(value,
                textAlign: TextAlign.right,
                style: TextStyle(color: color, fontSize: 13.5, fontWeight: FontWeight.w600)),
          ),
        ]),
      );
}
