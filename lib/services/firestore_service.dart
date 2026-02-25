import 'package:clan_test/data/repositories/deals_repository_impl.dart';
import 'package:clan_test/domain/entities/deal.dart';
import 'package:clan_test/domain/repositories/deals_repository.dart';
import 'package:clan_test/utils/logger.dart';

Map<String, String> _dealToMap(Deal d) => {
      'id': d.id,
      'name': d.name,
      'price': d.price.toString(),
      'oldPrice': d.oldPrice ?? '',
      'imageUrl': d.imageUrl ?? '',
    };

class FirestoreService {
  FirestoreService({DealsRepository? repository})
      : _repository = repository ?? DealsRepositoryImpl();

  final DealsRepository _repository;

  Future<List<Map<String, String>>> fetchCategories() async {
    try {
      return [];
    } catch (e) {
      AppLogger.error('Error fetching categories', e);
      return [];
    }
  }

  Future<List<Map<String, String>>> fetchTopSellingProducts() async {
    try {
      final result = await _repository.getDeals(
        search: '',
        page: 1,
        platform: '1688',
        isDeals: 0,
        isTrend: false,
      );
      return result.deals.map(_dealToMap).toList();
    } catch (e) {
      AppLogger.error('Error fetching top-selling products', e);
      return [];
    }
  }

  Future<List<Map<String, String>>> fetchNewInProducts() async {
    try {
      final result = await _repository.getDeals(
        search: '',
        page: 1,
        platform: '1688',
        isDeals: 0,
        isTrend: false,
      );
      return result.deals.map(_dealToMap).toList();
    } catch (e) {
      AppLogger.error('Error fetching new-in products', e);
      return [];
    }
  }

  Future<DealsPageResult> fetchDealsPage({
    int page = 1,
    String search = '',
  }) async {
    try {
      final result = await _repository.getDeals(
        search: search,
        page: page,
        platform: '1688',
        isDeals: 0,
        isTrend: false,
      );
      return DealsPageResult(
        list: result.deals.map(_dealToMap).toList(),
        hasMore: result.hasMore,
      );
    } catch (e) {
      AppLogger.error('Error fetching deals page', e);
      return DealsPageResult(list: [], hasMore: false);
    }
  }
}

class DealsPageResult {
  final List<Map<String, String>> list;
  final bool hasMore;

  DealsPageResult({required this.list, required this.hasMore});
}
