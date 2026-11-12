import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:waiter_mobile/app/providers.dart';
import 'package:waiter_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:waiter_mobile/features/auth/presentation/session_controller.dart';
import 'package:waiter_mobile/features/catalog/domain/catalog.dart';
import 'package:waiter_mobile/features/order/domain/item_configuration.dart';

/// Container com os [overrides] e o usuário `garcom` conectado.
Future<ProviderContainer> signedInContainer(List<Override> overrides) async {
  final container = ProviderContainer.test(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        MockAuthRepository(delay: Duration.zero),
      ),
      ...overrides,
    ],
  );
  await container
      .read(sessionProvider.notifier)
      .signIn(username: 'garcom', password: '1234');
  return container;
}

/// Produto simples, sem opções, com o preço informado.
ItemConfiguration simpleItem({int priceCents = 1000, int quantity = 1}) =>
    ItemConfiguration.initial(
      CatalogProduct(
        id: 'P-$priceCents',
        type: ProductType.item,
        name: 'Produto',
        description: null,
        priceCents: priceCents,
        available: true,
        plu: null,
        ageRestriction: null,
        groups: const [],
      ),
    ).withQuantity(quantity);
