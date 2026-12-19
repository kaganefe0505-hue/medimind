import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../core/theme.dart';
import '../providers.dart';
import '../services/device_controller.dart';
import '../widgets/common.dart';
import '../widgets/logo.dart';

String _greeting(int h) {
  if (h < 6) return 'İyi geceler';
  if (h < 12) return 'Günaydın';
  if (h < 18) return 'İyi günler';
  return 'İyi akşamlar';
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.watch(nowProvider).value ?? DateTime.now();
    final name = ref.watch(userNameProvider);
    final dev = ref.watch(deviceProvider);
    final ctrl = ref.read(deviceProvider.notifier);
    final sim = ref.watch(transportProvider).isSimulation;

    final (linkText, linkColor) = switch (dev.link) {
      LinkState.connected => ('Bağlı', C.ok),
      LinkState.connecting => ('Bağlanıyor…', C.warn),
      LinkState.disconnected => ('Bağlı değil', C.text2),
    };

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Row(children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${_greeting(now.hour)},', style: const TextStyle(color: C.text2, fontSize: 15)),
              Text(name, style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                '${DateFormat('d MMMM EEEE', 'tr_TR').format(now)} · ${DateFormat('HH:mm').format(now)}',
                style: const TextStyle(color: C.text2, fontSize: 13),
              ),
            ]),
          ),
          const MediMindLogo(size: 48),
        ]),
        const SizedBox(height: 22),
        AppCard(
          onTap: () => ref.read(tabProvider.notifier).state = 1,
          child: Row(children: [
            StatusDot(color: linkColor, pulse: dev.link == LinkState.connected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('MediMind cihazı', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 2),
                Text(linkText, style: TextStyle(color: linkColor, fontSize: 13)),
              ]),
            ),
            if (sim) const Pill('Simülasyon', color: C.warn),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _Stat(label: 'Sonraki hatırlatma', value: '—', hint: 'Plan yok')),
          const SizedBox(width: 14),
          Expanded(child: _Stat(label: 'Bugün tamamlanan', value: '0 / 0', hint: 'Plan yok')),
        ]),
        const SizedBox(height: 14),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Bugünkü ilaç programı', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            const Text('Henüz ilaç planı eklenmedi. İlaç takvimi bir sonraki sürümde eklenecek.',
                style: TextStyle(color: C.text2, fontSize: 13, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 14),
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Son mekanik işlem', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 10),
            if (dev.lastOpTime == null)
              const Text('Henüz işlem yapılmadı.', style: TextStyle(color: C.text2, fontSize: 13))
            else ...[
              Text(dev.lastResult ?? '', style: const TextStyle(fontSize: 14, height: 1.4)),
              const SizedBox(height: 4),
              Text(DateFormat('d MMM, HH:mm', 'tr_TR').format(dev.lastOpTime!),
                  style: const TextStyle(color: C.text2, fontSize: 12)),
            ],
          ]),
        ),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(
            child: FilledButton.tonal(
              onPressed: dev.link == LinkState.connecting
                  ? null
                  : () => dev.link == LinkState.connected ? ctrl.disconnect() : ctrl.connect(),
              child: Text(dev.link == LinkState.connected ? 'Bağlantıyı kes' : 'Cihaza bağlan'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: () => ref.read(tabProvider.notifier).state = 1,
              child: const Text('Cihaz kontrolü'),
            ),
          ),
        ]),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value, hint;
  const _Stat({required this.label, required this.value, required this.hint});

  @override
  Widget build(BuildContext context) => AppCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: C.text2, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(hint, style: const TextStyle(color: C.text2, fontSize: 12)),
        ]),
      );
}
