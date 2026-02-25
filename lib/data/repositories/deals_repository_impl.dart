import '../../domain/repositories/deals_repository.dart';
import '../datasources/deals_remote_datasource.dart';

class DealsRepositoryImpl implements DealsRepository {
  DealsRepositoryImpl({DealsRemoteDatasource? remote})
      : _remote = remote ?? DealsRemoteDatasource();

  final DealsRemoteDatasource _remote;

  @override
  Future<DealsResult> getDeals({
    String search = '',
    int page = 1,
    String platform = '1688',
    int isDeals = 0,
    bool isTrend = false,
  }) {
    return _remote.getDeals(
      search: search,
      page: page,
      platform: platform,
      isDeals: isDeals,
      isTrend: isTrend,
    );
  }
}
