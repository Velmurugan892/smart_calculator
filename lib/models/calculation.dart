class SubscriptionPlan {
  final String id;
  final String name;
  final int durationInMinutes;
  final int amount;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.durationInMinutes,
    required this.amount,
  });
}

final List<SubscriptionPlan> plans = [
  SubscriptionPlan(id: 'hour', name: '1 Hour Unlimited', durationInMinutes: 60, amount: 49),
  SubscriptionPlan(id: 'day', name: '1 Day Unlimited', durationInMinutes: 1440, amount: 799),
  SubscriptionPlan(id: 'month', name: 'Monthly Unlimited', durationInMinutes: 43200, amount: 4999),
];
