// lib/utils/incentive_calculator.dart

/// Kebele:   every 10 crates = 1 incentive
/// Stockist: every 20 crates = 1 incentive (up to 100)
///           every 10 crates = 1 incentive (above 100)
///           e.g. 100 = 10,  110 = 11,  150 = 15,  200 = 20
double calculateIncentive(String channelType, int dropSize) {
  if (dropSize <= 0) return 0.0;

  if (channelType == 'KEBELE') {
    return (dropSize ~/ 10).toDouble();
  } else if (channelType == 'STOCKIEST') {
    if (dropSize < 100) {
      return (dropSize ~/ 20).toDouble();
    } else {
      // Above 100: simply divide total by 10
      return (dropSize ~/ 10).toDouble();
    }
  }
  return 0.0;
}

String incentiveDescription(String channelType) {
  if (channelType == 'KEBELE') {
    return 'Every 10 crates = 1 incentive';
  } else if (channelType == 'STOCKIEST') {
    return 'Up to 100: every 20 = 1  |  Above 100: every 10 = 1';
  }
  return '';
}