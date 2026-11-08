import '../domain/table_check.dart';

/// Comandas fictícias já abertas, com produtos dos cardápios mock. As mesas
/// foram escolhidas para deixar outras livres em demonstrações.
Map<String, List<TableCheck>> seedMockChecks(DateTime now) => {
  'chill-burger': [
    TableCheck(
      number: '4101',
      tableNumber: '3',
      openedAt: now.subtract(const Duration(minutes: 52)),
      openedByPos: true,
      totalCents: 2820,
      lines: const [
        CheckLine(
          name: 'Hambúrguer Duplo',
          quantity: 2,
          details: [],
          notes: '',
          totalCents: 2300,
        ),
        CheckLine(
          name: 'Chope',
          quantity: 1,
          details: [],
          notes: '',
          totalCents: 520,
        ),
      ],
    ),
    TableCheck(
      number: '4102',
      tableNumber: '15',
      openedAt: now.subtract(const Duration(minutes: 25)),
      openedByPos: true,
      totalCents: 1295,
      lines: const [
        CheckLine(
          name: 'Combo Hambúrguer',
          quantity: 1,
          details: ['Clássico', 'Batata frita', 'Refrigerante'],
          notes: '',
          totalCents: 1295,
        ),
      ],
    ),
    TableCheck(
      number: '4103',
      tableNumber: '9',
      openedAt: now.subtract(const Duration(minutes: 8)),
      openedByPos: false,
      totalCents: 1370,
      lines: const [
        CheckLine(
          name: 'Hambúrguer Clássico',
          quantity: 1,
          details: ['sem Tomate', '+ Queijo extra'],
          notes: 'Bem passado',
          totalCents: 1050,
        ),
        CheckLine(
          name: 'Refrigerante',
          quantity: 1,
          details: ['Grande'],
          notes: '',
          totalCents: 320,
        ),
      ],
    ),
  ],
  'bar-da-praca': [
    TableCheck(
      number: '7001',
      tableNumber: '5',
      openedAt: now.subtract(const Duration(minutes: 30)),
      openedByPos: true,
      totalCents: 2000,
      lines: const [
        CheckLine(
          name: 'Sangria de Frutas',
          quantity: 1,
          details: [],
          notes: '',
          totalCents: 2000,
        ),
      ],
    ),
  ],
};
