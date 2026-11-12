import 'package:flutter_test/flutter_test.dart';
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_repository.dart';
import 'package:waiter_mobile/features/checks/data/mock_check_store.dart';
import 'package:waiter_mobile/features/checks/domain/check_repository.dart';
import 'package:waiter_mobile/features/checks/presentation/close_check_controller.dart';
import 'package:waiter_mobile/features/order/presentation/order_draft_controller.dart';

import '../../helpers/provider_harness.dart';

void main() {
  late MockCheckStore store;

  setUp(() => store = MockCheckStore(clock: () => DateTime(2026, 11, 9, 18)));

  test('fecha a comanda e descarta o pedido não enviado da mesa', () async {
    final container = await signedInContainer([
      checkRepositoryProvider.overrideWithValue(
        MockCheckRepository(store: store, delay: Duration.zero),
      ),
    ]);
    container.listen(closeCheckProvider('9'), (_, _) {});
    container.read(orderDraftProvider('9').notifier).add(simpleItem());

    final closed = await container
        .read(closeCheckProvider('9').notifier)
        .close();

    expect(closed, isTrue);
    expect(store.check('chill-burger', '9'), isNull);
    expect(container.read(orderDraftProvider('9')).isEmpty, isTrue);
  });

  test('informa quando a mesa não tem comanda aberta', () async {
    final container = await signedInContainer([
      checkRepositoryProvider.overrideWithValue(
        MockCheckRepository(store: store, delay: Duration.zero),
      ),
    ]);
    container.listen(closeCheckProvider('12'), (_, _) {});
    container.read(orderDraftProvider('12').notifier).add(simpleItem());

    final closed = await container
        .read(closeCheckProvider('12').notifier)
        .close();

    expect(closed, isFalse);
    expect(
      container.read(closeCheckProvider('12')).error,
      isA<CheckNotFoundException>(),
    );
    expect(container.read(orderDraftProvider('12')).itemCount, 1);
  });
}
