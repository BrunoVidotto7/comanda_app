import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/clock.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/catalog.dart';
import '../domain/catalog_repository.dart';

/// The restaurant's loaded menu. Reloading requires invalidating this provider.
final catalogMenuProvider = FutureProvider.autoDispose<CatalogMenu>((ref) {
  return ref
      .watch(catalogRepositoryProvider)
      .getMenu(restaurantId: ref.watch(restaurantIdProvider));
}, retry: (_, _) => null);

/// Menu available now. Screens stay open for a long time, so the section hours
/// are reapplied every minute, without a new query.
final catalogProvider = Provider.autoDispose<AsyncValue<Catalog>>((ref) {
  final now = ref.watch(currentMinuteProvider);
  return ref.watch(catalogMenuProvider).whenData((menu) => menu.resolveAt(now));
});
