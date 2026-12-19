import 'package:flutter_riverpod/flutter_riverpod.dart';

final tabProvider = StateProvider<int>((ref) => 0);

final userNameProvider = StateProvider<String>((ref) => 'Kağan');

final nowProvider = StreamProvider<DateTime>(
  (ref) => Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now()),
);
