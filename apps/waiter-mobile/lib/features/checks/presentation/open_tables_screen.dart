import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/time.dart';
import '../../../core/widgets/choice_pills.dart';
import '../../../core/widgets/load_error_view.dart';
import '../../../core/widgets/search_field.dart';
import '../../order/presentation/order_draft_controller.dart';
import '../domain/table_check.dart';
import 'check_providers.dart';

/// Todas as comandas abertas do restaurante, de qualquer garçom ou do caixa.
class OpenTablesScreen extends ConsumerStatefulWidget {
  const OpenTablesScreen({super.key});

  @override
  ConsumerState<OpenTablesScreen> createState() => _OpenTablesScreenState();
}

class _OpenTablesScreenState extends ConsumerState<OpenTablesScreen> {
  final _search = TextEditingController();
  CheckOrigin _origin = CheckOrigin.all;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  PillChoice _originChoice(String label, CheckOrigin origin) => PillChoice(
    label: label,
    selected: _origin == origin,
    onTap: () => setState(() => _origin = origin),
  );

  @override
  Widget build(BuildContext context) {
    final snapshot = ref.watch(openChecksProvider);
    final count = snapshot.value?.checks.length;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        title: const Text('Mesas abertas'),
        actions: [
          if (count != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  count == 1 ? '1 mesa' : '$count mesas',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.borderStrong,
                  ),
                ),
              ),
            ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(124),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              spacing: 12,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SearchField(
                    fieldKey: const Key('open-tables-search'),
                    hint: 'Buscar mesa',
                    keyboardType: TextInputType.number,
                    controller: _search,
                    onChanged: () => setState(() {}),
                  ),
                ),
                ChoicePills(
                  choices: [
                    _originChoice('Todas', CheckOrigin.all),
                    _originChoice('Pelo app', CheckOrigin.app),
                    _originChoice('Pelo caixa', CheckOrigin.pos),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      body: snapshot.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => LoadErrorView(
          message: 'Não foi possível carregar as mesas.',
          onRetry: () => ref.invalidate(openChecksProvider),
        ),
        data: _buildList,
      ),
    );
  }

  Widget _buildList(OpenChecksSnapshot snapshot) {
    final checks = filterChecks(
      snapshot.checks,
      query: _search.text,
      origin: _origin,
    );

    return RefreshIndicator(
      onRefresh: () => ref.refresh(openChecksProvider.future),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.all(16),
        children: [
          if (checks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Nenhuma mesa aberta encontrada.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: AppColors.muted),
              ),
            ),
          for (final check in checks)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _CheckTile(check),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Atualizado às ${formatTime(snapshot.fetchedAt)}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile(this.check);

  final TableCheck check;

  @override
  Widget build(BuildContext context) {
    final details =
        '${itemCountLabel(check.itemCount)} · '
        'desde ${formatTime(check.openedAt.toLocal())}';

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(AppRoutes.tableDetail(check.tableNumber)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            spacing: 14,
            children: [
              _TableBadge(check.tableNumber),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Wrap(
                      spacing: 8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          formatBrl(check.totalCents),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        _OriginBadge(openedByPos: check.openedByPos),
                      ],
                    ),
                    Text(
                      details,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class _TableBadge extends StatelessWidget {
  const _TableBadge(this.number);

  final String number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(14),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            const Text(
              'MESA',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.borderStrong,
              ),
            ),
            Text(
              number,
              style: const TextStyle(
                fontSize: 22,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OriginBadge extends StatelessWidget {
  const _OriginBadge({required this.openedByPos});

  final bool openedByPos;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: openedByPos ? AppColors.border : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        openedByPos ? 'Caixa' : 'App',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: openedByPos ? AppColors.inkSoft : AppColors.primary,
        ),
      ),
    );
  }
}
