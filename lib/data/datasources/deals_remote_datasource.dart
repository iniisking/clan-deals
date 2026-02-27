import 'dart:convert';

import 'package:clan_test/data/models/deal_model.dart';
import 'package:clan_test/domain/repositories/deals_repository.dart';
import 'package:clan_test/utils/logger.dart';
import 'package:http/http.dart' as http;

/// Remote data source for get_deals API (POST).
class DealsRemoteDatasource {
  DealsRemoteDatasource({
    http.Client? client,
    this.baseUrl =
        'https://lendnode.creditclan.com/gateway/store/stores/get_deals',
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<DealsResult> getDeals({
    String search = '',
    int page = 1,
    String platform = '1688',
    int isDeals = 0,
    bool isTrend = false,
  }) async {
    final body = {
      'search': search,
      'page': page,
      'platform': platform,
      'is_deals': isDeals,
      'is_trend': isTrend,
    };

    final response = await _client
        .post(
          Uri.parse(baseUrl),
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            'User-Agent': 'ClanDeals/1.0 (Android)',
          },
          body: jsonEncode(body),
        )
        .timeout(
          const Duration(seconds: 30),
          onTimeout: () => throw DealsApiException('Request timed out'),
        );

    try {
      final bodyPreview = response.body.length > 500
          ? '${response.body.substring(0, 500)}...'
          : response.body;
      AppLogger.info(
        'get_deals response | statusCode: ${response.statusCode} | body: $bodyPreview',
      );
    } catch (_) {}

    if (response.statusCode != 200) {
      AppLogger.error(
        'get_deals API error',
        'statusCode: ${response.statusCode}, body: ${response.body}',
      );
      throw DealsApiException(
        'Request failed: ${response.statusCode}',
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>?;
    if (decoded == null) {
      throw DealsApiException('Invalid response: null body');
    }

    return _parseResponse(decoded, page);
  }

  DealsResult _parseResponse(Map<String, dynamic> json, int page) {
    // API root: data (array), end (bool), pages, prev, next, count, total_count, status
    final rawList = json['data'] is List
        ? json['data'] as List<dynamic>
        : <dynamic>[];

    final deals = rawList
        .map((e) => e is Map<String, dynamic> ? DealModel.fromJson(e) : null)
        .whereType<DealModel>()
        .map((m) => m.toEntity())
        .toList();

    // end: false = more pages; next: next page number
    final end = json['end'] == true;
    final hasMore = !end;

    return DealsResult(
      deals: deals,
      page: page,
      hasMore: hasMore,
    );
  }
}

class DealsApiException implements Exception {
  final String message;
  final int? statusCode;

  DealsApiException(this.message, {this.statusCode});

  @override
  String toString() => 'DealsApiException: $message';
}
