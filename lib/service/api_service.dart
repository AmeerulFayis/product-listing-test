import 'package:productlisting/data/api/products_response.dart';
import 'package:productlisting/service/api_client.dart';
import 'package:productlisting/util/app_urls.dart';

class APIService {
  final ApiClient apiClient = ApiClient();

  Future<List<ProductsResponse>> getProducts() async {
    return await apiClient.request<List<ProductsResponse>>(
      path: AppUrls.productsUrl,
      method: HttpMethod.get,
      decoder: (data) => (data as List)
          .map((json) => ProductsResponse.fromJson(json))
          .toList(),
    );
  }
}
