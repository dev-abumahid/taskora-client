import 'package:service_marketplace_au_frontend/app/constants/app_constants.dart';

class GetFavouriteProviderRequest {
  final int page;
  final int limit;
  final String sortBy;
  final String order;
  final String? search;
  final String? categoryID;
  final String? suburb;
  final String? state;
  final String? minRate;
  final String? maxRate;

  const GetFavouriteProviderRequest({
    this.page = 1,
    this.limit = AppConstants.defaultLimitSize,
    this.sortBy = 'price_desc',
    this.order = 'DESC',
    this.search,
    this.categoryID,
    this.suburb,
    this.state,
    this.minRate,
    this.maxRate,
  });

  Map<String, dynamic> toQueryParamsJson() {
    final Map<String, dynamic> params = {
      'page': page,
      'limit': limit,
      'sortBy': sortBy,
      'order': order,
      if (search != null) 'search': search,
      if (categoryID != null) 'categoryId': categoryID,
      if (suburb != null) 'suburb': suburb,
      if (state != null) 'state': state,
      if (minRate != null) 'minRate': minRate,
      if (maxRate != null) 'maxRate': maxRate,
    };

    return params;
  }
}
