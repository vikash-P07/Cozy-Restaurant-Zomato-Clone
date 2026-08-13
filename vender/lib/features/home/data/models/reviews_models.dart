class ReviewReplyModel {
  final int id;
  final String reply;
  final String createdAt;

  ReviewReplyModel({
    required this.id,
    required this.reply,
    required this.createdAt,
  });

  factory ReviewReplyModel.fromJson(Map<String, dynamic> json) {
    return ReviewReplyModel(
      id: json['id'] as int? ?? 0,
      reply: json['reply'] as String? ?? '',
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class ReviewModel {
  final int id;
  final String customerName;
  final String? customerPhoto;
  final int orderId;
  final String orderCode;
  final String orderDate;
  final double rating;
  final int? foodRating;
  final int? deliveryRating;
  final int? packagingRating;
  final String? comment;
  final List<String> photos;
  final ReviewReplyModel? reply;
  final String createdAt;

  ReviewModel({
    required this.id,
    required this.customerName,
    this.customerPhoto,
    required this.orderId,
    required this.orderCode,
    required this.orderDate,
    required this.rating,
    this.foodRating,
    this.deliveryRating,
    this.packagingRating,
    this.comment,
    required this.photos,
    this.reply,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final photoList = json['photos'] as List? ?? [];
    return ReviewModel(
      id: json['id'] as int? ?? 0,
      customerName: json['customer_name'] as String? ?? 'Guest User',
      customerPhoto: json['customer_photo'] as String?,
      orderId: json['order_id'] as int? ?? 0,
      orderCode: json['order_code'] as String? ?? '',
      orderDate: json['order_date'] as String? ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      foodRating: json['food_rating'] as int?,
      deliveryRating: json['delivery_rating'] as int?,
      packagingRating: json['packaging_rating'] as int?,
      comment: json['comment'] as String?,
      photos: photoList.map((e) => e.toString()).toList(),
      reply: json['reply'] != null ? ReviewReplyModel.fromJson(json['reply'] as Map<String, dynamic>) : null,
      createdAt: json['created_at'] as String? ?? '',
    );
  }
}

class ReviewsAnalyticsModel {
  final double overallRating;
  final int totalReviews;
  final double foodRating;
  final double deliveryRating;
  final double packagingRating;
  final Map<String, int> distribution;
  final int positiveCount;
  final int negativeCount;

  ReviewsAnalyticsModel({
    required this.overallRating,
    required this.totalReviews,
    required this.foodRating,
    required this.deliveryRating,
    required this.packagingRating,
    required this.distribution,
    required this.positiveCount,
    required this.negativeCount,
  });

  factory ReviewsAnalyticsModel.fromJson(Map<String, dynamic> json) {
    final distJson = json['distribution'] as Map<String, dynamic>? ?? {};
    final Map<String, int> distMap = {};
    distJson.forEach((key, value) {
      distMap[key] = value as int? ?? 0;
    });

    return ReviewsAnalyticsModel(
      overallRating: (json['overall_rating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      foodRating: (json['food_rating'] as num?)?.toDouble() ?? 0.0,
      deliveryRating: (json['delivery_rating'] as num?)?.toDouble() ?? 0.0,
      packagingRating: (json['packaging_rating'] as num?)?.toDouble() ?? 0.0,
      distribution: distMap,
      positiveCount: json['positive_count'] as int? ?? 0,
      negativeCount: json['negative_count'] as int? ?? 0,
    );
  }
}
