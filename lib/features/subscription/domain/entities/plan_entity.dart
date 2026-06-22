import 'package:equatable/equatable.dart';

enum BillingPeriod { weekly, monthly, yearly }

class PlanEntity extends Equatable {
  final String id;
  final String name;
  final double price;
  final BillingPeriod period;
  final List<String> features;
  final bool isPopular;

  const PlanEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.period,
    required this.features,
    this.isPopular = false,
  });

  @override
  List<Object> get props => [id];
}
