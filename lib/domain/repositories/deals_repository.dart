import '../entities/deal.dart';

/// Result of a paginated deals fetch.
class DealsResult {
  final List<Deal> deals;
  final int page;
  final bool hasMore;

  const DealsResult({
    required this.deals,
    required this.page,
    required this.hasMore,
  });
}

/// Repository interface for deals (clean architecture).
abstract class DealsRepository {
  Future<DealsResult> getDeals({
    String search = '',
    int page = 1,
    String platform = '1688',
    int isDeals = 0,
    bool isTrend = false,
  });
}
