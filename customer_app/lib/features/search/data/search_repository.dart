import '../../../core/network/dio_client.dart';
import '../../home/data/restaurant_model.dart';
import 'search_models.dart';

class SearchRepository {
  final DioClient _dioClient;

  SearchRepository(this._dioClient);

  Future<SearchResultModel> getSearchData(String query, {Map<String, dynamic>? params}) async {
    try {
      final queryParams = {'keyword': query, ...?params};
      final response = await _dioClient.get('/customer/search', queryParameters: queryParams);
      return SearchResultModel.fromJson(response.data['data']);
    } catch (e) {
      return _getMockSearchResults(query);
    }
  }

  Future<List<TrendingSearchModel>> getTrending() async {
    try {
      final response = await _dioClient.get('/customer/search/trending');
      final list = response.data['data'] as List<dynamic>;
      return list.map((item) => TrendingSearchModel.fromJson(item)).toList();
    } catch (e) {
      return _getMockTrending();
    }
  }

  Future<List<RecentSearchModel>> getRecentSearches() async {
    try {
      final response = await _dioClient.get('/customer/search/recent');
      final list = response.data['data'] as List<dynamic>;
      return list.map((item) => RecentSearchModel.fromJson(item)).toList();
    } catch (e) {
      return _getMockRecent();
    }
  }

  Future<bool> addRecentSearch(String query) async {
    try {
      await _dioClient.post('/customer/search/recent', data: {'query': query});
      return true;
    } catch (e) {
      return true;
    }
  }

  Future<bool> deleteRecentSearch(int id) async {
    try {
      await _dioClient.dio.delete('/customer/search/recent/$id');
      return true;
    } catch (e) {
      return true;
    }
  }

  Future<bool> clearRecentSearches() async {
    try {
      await _dioClient.dio.delete('/customer/search/recent');
      return true;
    } catch (e) {
      return true;
    }
  }

  SearchResultModel _getMockSearchResults(String query) {
    if (query.isEmpty) {
      return SearchResultModel(restaurants: [], foods: [], categories: []);
    }
    // Filter matching dummy items
    final matchesBurger = query.toLowerCase().contains('burger');
    final matchesPizza = query.toLowerCase().contains('pizza');

    return SearchResultModel(
      restaurants: [
        if (matchesBurger)
          RestaurantModel(
            id: 1,
            name: 'The Burger Club',
            logo: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=100',
            cuisine: 'Burgers, Fast Food',
            city: 'Mumbai',
            rating: 4.5,
            deliveryTime: 25,
            distance: 1.2,
            minimumOrder: 150.0,
            isOpen: true,
            isFavorite: false,
            reviewsCount: 120,
            coverImage: 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800',
            hasVeg: true,
            hasNonVeg: true,
          ),
        if (matchesPizza)
          RestaurantModel(
            id: 2,
            name: 'Pizzeria Napoli',
            logo: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=100',
            cuisine: 'Pizza, Italian',
            city: 'Mumbai',
            rating: 4.8,
            deliveryTime: 35,
            distance: 2.5,
            minimumOrder: 250.0,
            isOpen: true,
            isFavorite: true,
            reviewsCount: 340,
            coverImage: 'https://images.unsplash.com/photo-1513104890138-7c749659a591?w=800',
            hasVeg: true,
            hasNonVeg: true,
          ),
      ],
      foods: [],
      categories: [],
    );
  }

  List<TrendingSearchModel> _getMockTrending() {
    return [
      TrendingSearchModel(id: 1, keyword: 'Double Patty Burger', type: 'food'),
      TrendingSearchModel(id: 2, keyword: 'Margherita Pizza', type: 'food'),
      TrendingSearchModel(id: 3, keyword: 'Hyderabadi Biryani', type: 'food'),
    ];
  }

  List<RecentSearchModel> _getMockRecent() {
    return [
      RecentSearchModel(id: 10, keyword: 'burger', date: '2026-07-23'),
      RecentSearchModel(id: 11, keyword: 'pizza', date: '2026-07-23'),
    ];
  }
}
