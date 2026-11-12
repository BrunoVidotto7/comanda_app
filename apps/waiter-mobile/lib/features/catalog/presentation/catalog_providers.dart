import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/clock.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';

/// Cardápio carregado do restaurante. Recarregar exige invalidar este
/// provider.
final catalogMenuProvider = FutureProvider.autoDispose<CatalogMenu>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) throw StateError('Sessão encerrada');
  return ref
      .watch(catalogRepositoryProvider)
      .getMenu(restaurantId: session.restaurantId);
}, retry: (_, _) => null);

/// Cardápio disponível agora. As telas ficam abertas por muito tempo, então
/// os horários das seções são reaplicados a cada minuto, sem nova consulta.
final catalogProvider = Provider.autoDispose<AsyncValue<Catalog>>((ref) {
  final now = ref.watch(currentMinuteProvider);
  return ref.watch(catalogMenuProvider).whenData((menu) => menu.resolveAt(now));
});
