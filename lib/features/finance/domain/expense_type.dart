import 'package:material_ui/material_ui.dart';

/// The expense types required by FR-13 / AC-13-1.
enum ExpenseType {
  salary('salary', 'Salary', Icons.payments_rounded),
  petrol('petrol', 'Petrol', Icons.local_gas_station_rounded),
  rental('rental', 'Rental', Icons.home_work_rounded),
  waterBill('water_bill', 'Water Bill', Icons.water_drop_rounded),
  electricityBill('electricity_bill', 'Electricity Bill', Icons.bolt_rounded),
  transportationFee(
    'transportation_fee',
    'Transportation Fee',
    Icons.directions_bus_rounded,
  ),
  teamBuilding('team_building', 'Team Building', Icons.groups_rounded);

  const ExpenseType(this.dbValue, this.label, this.icon);

  /// Value stored in the `expense_type` column.
  final String dbValue;
  final String label;
  final IconData icon;

  static ExpenseType? fromDb(String? value) {
    if (value == null) return null;
    final v = value.trim().toLowerCase();
    for (final t in ExpenseType.values) {
      if (t.dbValue == v) return t;
    }
    return null;
  }
}

/// How the record was created (ENTRY_METHOD in the data dictionary).
enum EntryMethod {
  manual('manual'),
  aiScan('ai_scan');

  const EntryMethod(this.dbValue);
  final String dbValue;

  static EntryMethod fromDb(String? v) =>
      v == 'ai_scan' ? EntryMethod.aiScan : EntryMethod.manual;
}
