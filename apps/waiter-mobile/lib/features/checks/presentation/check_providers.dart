import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/table_check.dart';

class OpenChecksSnapshot {
  const OpenChecksSnapshot({required this.checks, required this.fetchedAt});

  final List<TableCheck> checks;
  final DateTime fetchedAt;
}

final openChecksProvider = FutureProvider.autoDispose<OpenChecksSnapshot>((
  ref,
) async {
  final session = ref.watch(sessionProvider);
  if (session == null) throw StateError('Sessão encerrada');
  final checks = await ref
      .watch(checkRepositoryProvider)
      .getOpenChecks(restaurantId: session.restaurantId);
  return OpenChecksSnapshot(checks: checks, fetchedAt: DateTime.now());
}, retry: (_, _) => null);

final tableCheckProvider = FutureProvider.autoDispose
    .family<TableCheck?, String>((ref, tableNumber) {
      final session = ref.watch(sessionProvider);
      if (session == null) throw StateError('Sessão encerrada');
      return ref
          .watch(checkRepositoryProvider)
          .getCheck(
            restaurantId: session.restaurantId,
            tableNumber: tableNumber,
          );
    }, retry: (_, _) => null);

/// Atualiza as telas depois de um pedido enviado ou de um fechamento.
void refreshChecks(WidgetRef ref, String tableNumber) {
  ref.invalidate(openChecksProvider);
  ref.invalidate(tableCheckProvider(tableNumber));
}
