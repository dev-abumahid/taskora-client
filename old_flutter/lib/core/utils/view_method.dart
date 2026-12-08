int getNumberOfPeriods(String frequency, String durationString) {
  // 1. Extract the digit from strings like "1_month", "3_months", "6_months"
  // Splits by "_" and takes the first element, parsing it to an integer.
  final int durationMonths = int.parse(durationString.split('_').first);

  // 2. Compute cycles based on the parsed integer multiplier
  switch (frequency.toLowerCase()) {
    case 'weekly':
      return durationMonths * 4;

    case 'fortnightly':
      return durationMonths * 2;

    case 'monthly':
      return durationMonths * 1;

    default:
      throw ArgumentError('Unsupported payment frequency: $frequency');
  }
}

/// Step 2: Calculate the exact installment amount per cycle.

double calculateInstallment({
  required double totalAmount,
  required String durationMonths,
  required String frequency,
}) {
  final int periods = getNumberOfPeriods(frequency, durationMonths);

  if (periods <= 0) {
    throw ArgumentError('Calculated periods must be greater than zero.');
  }

  return totalAmount / periods;
}
