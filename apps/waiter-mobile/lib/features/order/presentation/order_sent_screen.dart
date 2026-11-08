import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../domain/order_repository.dart';
import 'order_draft_controller.dart';

class OrderSentSummary {
  const OrderSentSummary({
    required this.order,
    required this.itemCount,
    required this.totalCents,
  });

  final SubmittedOrder order;
  final int itemCount;
  final int totalCents;
}

/// Confirmação do envio. Voltar leva à tela de mesa, nunca ao pedido já enviado.
class OrderSentScreen extends StatelessWidget {
  const OrderSentScreen({
    required this.tableNumber,
    required this.summary,
    super.key,
  });

  final String tableNumber;
  final OrderSentSummary summary;

  @override
  Widget build(BuildContext context) {
    final details = [
      'Mesa $tableNumber',
      itemCountLabel(summary.itemCount),
      formatBrl(summary.totalCents),
    ].join(' · ');

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.table);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: Semantics(
                        liveRegion: true,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 112,
                              height: 112,
                              decoration: const BoxDecoration(
                                color: AppColors.ink,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.check,
                                color: AppColors.white,
                                size: 56,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Pedido enviado para a cozinha!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              details,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                color: AppColors.inkSoft,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _OrderNumber(summary.order.displayNumber),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      FilledButton(
                        onPressed: () => context.go(AppRoutes.table),
                        child: const Text('Nova mesa'),
                      ),
                      OutlinedButton(
                        onPressed: () =>
                            context.go(AppRoutes.tableDetail(tableNumber)),
                        child: Text('Ver comanda da mesa $tableNumber'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderNumber extends StatelessWidget {
  const _OrderNumber(this.number);

  final String number;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        spacing: 2,
        children: [
          const Text(
            'Número do pedido',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          Text(
            number,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
