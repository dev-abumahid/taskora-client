String currencyFormat(String standardCurrency, double amount) {
  switch (standardCurrency) {
    case "AUD":
      return "AU \$${amount.toStringAsFixed(2)}";

    default:
      return "$standardCurrency ${amount.toStringAsFixed(2)}";
  }
}

DateTime subtractYears(DateTime date, int years) {
  DateTime targetYear = DateTime.now().subtract(Duration(days: (365 * years)));
  return targetYear;
}
