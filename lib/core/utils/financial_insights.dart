class FinancialInsights {
  static String generateInsight({
    required double income,
    required double expense,
  }) {
    final balance = income - expense;

    if (income == 0 && expense == 0) {
      return 'Comienza agregando movimientos.';
    }

    if (balance < 0) {
      return 'Tus gastos son mayores que tus ingresos.';
    }

    if (expense > income * 0.8) {
      return 'Estás gastando gran parte de tus ingresos.';
    }

    if (balance > 0 && expense < income * 0.5) {
      return 'Excelente manejo financiero.';
    }

    return 'Tus finanzas están equilibradas.';
  }
}
