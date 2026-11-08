import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/auth_redirect.dart';
import '../../../app/providers.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/button_spinner.dart';
import '../../auth/presentation/session_controller.dart';
import '../domain/table_number.dart';
import 'table_keypad.dart';

/// Tela principal do garçom: informar o número da mesa a atender.
class TableEntryScreen extends ConsumerStatefulWidget {
  const TableEntryScreen({super.key});

  @override
  ConsumerState<TableEntryScreen> createState() => _TableEntryScreenState();
}

class _TableEntryScreenState extends ConsumerState<TableEntryScreen> {
  static const double _compactHeight = 480;

  String _number = '';
  bool _checking = false;
  String? _error;

  void _setNumber(String number) {
    if (_checking) return;
    setState(() {
      _number = number;
      _error = null;
    });
  }

  Future<void> _openTable() async {
    final session = ref.read(sessionProvider);
    if (_checking || session == null) return;

    final number = _number;
    setState(() {
      _checking = true;
      _error = null;
    });

    String? error;
    var exists = false;
    try {
      exists = await ref
          .read(tableRepositoryProvider)
          .tableExists(restaurantId: session.restaurantId, number: number);
      if (!exists) error = 'A mesa $number não existe.';
    } on Exception {
      error = 'Não foi possível consultar a mesa. Tente novamente.';
    }
    if (!mounted) return;

    setState(() {
      _checking = false;
      _error = error;
      if (exists) _number = '';
    });
    if (exists) context.push<void>(AppRoutes.tableDetail(number));
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sair da conta?'),
        content: const Text('Os pedidos não enviados serão perdidos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Continuar'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sair'),
          ),
        ],
      ),
    );
    if (confirmed == true) await ref.read(sessionProvider.notifier).signOut();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Comanda'),
            if (session != null)
              Text(
                session.restaurantName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.border,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: _confirmSignOut,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.white,
              minimumSize: const Size(48, 48),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: const Text('Sair'),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) =>
            _buildBody(compact: constraints.maxHeight < _compactHeight),
      ),
    );
  }

  Widget _buildBody({required bool compact}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24, compact ? 8 : 20, 24, compact ? 8 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Qual é a mesa?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
            ),
          ),
          _NumberDisplay(number: _number, compact: compact),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 24),
            child: Semantics(
              liveRegion: true,
              child: Text(
                _error ?? '',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 4 : 8),
          Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 324),
                child: TableKeypad(
                  onDigit: (digit) =>
                      _setNumber(appendTableDigit(_number, digit)),
                  onBackspace: () => _setNumber(removeLastTableDigit(_number)),
                  onClear: () => _setNumber(''),
                ),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 16),
          FilledButton(
            onPressed: _number.isEmpty ? null : _openTable,
            style: compact
                ? FilledButton.styleFrom(minimumSize: const Size.fromHeight(56))
                : null,
            child: _checking
                ? const ButtonSpinner()
                : Text(
                    _number.isEmpty
                        ? 'Digite o número da mesa'
                        : 'Abrir mesa $_number',
                  ),
          ),
        ],
      ),
    );
  }
}

class _NumberDisplay extends StatelessWidget {
  const _NumberDisplay({required this.number, required this.compact});

  final String number;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: compact ? 52 : 84,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            number.isEmpty ? '—' : number,
            style: TextStyle(
              fontSize: compact ? 40 : 64,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: number.isEmpty ? AppColors.muted : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
