import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/clock.dart';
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
  final restaurantId = ref.watch(restaurantIdProvider);
  final checks = await ref
      .watch(checkRepositoryProvider)
      .getOpenChecks(restaurantId: restaurantId);
  return OpenChecksSnapshot(
    checks: checks,
    fetchedAt: ref.read(clockProvider)(),
  );
}, retry: (_, _) => null);

final tableCheckProvider = FutureProvider.autoDispose
    .family<TableCheck?, String>((ref, tableNumber) {
      return ref
          .watch(checkRepositoryProvider)
          .getCheck(
            restaurantId: ref.watch(restaurantIdProvider),
            tableNumber: tableNumber,
          );
    }, retry: (_, _) => null);

/// Atualiza as telas depois de um pedido enviado ou de um fechamento.
void invalidateChecks(Ref ref, String tableNumber) {
  ref.invalidate(openChecksProvider);
  ref.invalidate(tableCheckProvider(tableNumber));
}
