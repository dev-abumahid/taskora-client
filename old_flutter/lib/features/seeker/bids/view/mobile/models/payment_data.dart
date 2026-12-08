import '../../../../../../routing/route_names.dart';

class PaymentData {
  final String serviceId;
  final String routeName;
  final String title;
  final String providerName;
  final String location;
  final String duration;
  final String currency;
  final double acceptedPrice;
  final bool isLongTerm;

  PaymentData({
    required this.serviceId,
    this.routeName = RouteNames.taskBidding,
    required this.title,
    required this.providerName,
    required this.location,
    required this.duration,
    required this.currency,
    required this.acceptedPrice,
    this.isLongTerm = false,
  });
}
