class DashboardStats {
  final String restaurantName;
  final String? restaurantLogo;
  final String status;
  final int todayOrders;
  final int pendingOrders;
  final int preparingOrders;
  final int readyOrders;
  final double todayEarnings;
  final String avgPreparationTime;
  final int completedOrders;
  final int cancelledOrders;
  final double rating;
  final double grossSales;

  DashboardStats({
    required this.restaurantName,
    this.restaurantLogo,
    required this.status,
    required this.todayOrders,
    required this.pendingOrders,
    required this.preparingOrders,
    required this.readyOrders,
    required this.todayEarnings,
    required this.avgPreparationTime,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.rating,
    required this.grossSales,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      restaurantName: json['restaurant_name'] as String? ?? '',
      restaurantLogo: json['restaurant_logo'] as String?,
      status: json['status'] as String? ?? 'Closed',
      todayOrders: json['today_orders'] as int? ?? 0,
      pendingOrders: json['pending_orders'] as int? ?? 0,
      preparingOrders: json['preparing_orders'] as int? ?? 0,
      readyOrders: json['ready_orders'] as int? ?? 0,
      todayEarnings: (json['today_earnings'] as num?)?.toDouble() ?? 0.0,
      avgPreparationTime: json['avg_preparation_time'] as String? ?? '25 mins',
      completedOrders: json['completed_orders'] as int? ?? 0,
      cancelledOrders: json['cancelled_orders'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      grossSales: (json['gross_sales'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'restaurant_name': restaurantName,
      'restaurant_logo': restaurantLogo,
      'status': status,
      'today_orders': todayOrders,
      'pending_orders': pendingOrders,
      'preparing_orders': preparingOrders,
      'ready_orders': readyOrders,
      'today_earnings': todayEarnings,
      'avg_preparation_time': avgPreparationTime,
      'completed_orders': completedOrders,
      'cancelled_orders': cancelledOrders,
      'rating': rating,
      'gross_sales': grossSales,
    };
  }

  DashboardStats copyWith({
    String? restaurantName,
    String? restaurantLogo,
    String? status,
    int? todayOrders,
    int? pendingOrders,
    int? preparingOrders,
    int? readyOrders,
    double? todayEarnings,
    String? avgPreparationTime,
    int? completedOrders,
    int? cancelledOrders,
    double? rating,
    double? grossSales,
  }) {
    return DashboardStats(
      restaurantName: restaurantName ?? this.restaurantName,
      restaurantLogo: restaurantLogo ?? this.restaurantLogo,
      status: status ?? this.status,
      todayOrders: todayOrders ?? this.todayOrders,
      pendingOrders: pendingOrders ?? this.pendingOrders,
      preparingOrders: preparingOrders ?? this.preparingOrders,
      readyOrders: readyOrders ?? this.readyOrders,
      todayEarnings: todayEarnings ?? this.todayEarnings,
      avgPreparationTime: avgPreparationTime ?? this.avgPreparationTime,
      completedOrders: completedOrders ?? this.completedOrders,
      cancelledOrders: cancelledOrders ?? this.cancelledOrders,
      rating: rating ?? this.rating,
      grossSales: grossSales ?? this.grossSales,
    );
  }
}
