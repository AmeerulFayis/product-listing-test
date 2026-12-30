import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';
import 'package:productlisting/data/api/products_response.dart';
import 'package:productlisting/service/api_exception.dart';
import 'package:productlisting/service/api_service.dart';

part 'products_event.dart';
part 'products_state.dart';

class ProductsBloc extends Bloc<ProductsEvent, ProductsState> {
  final APIService _apiService;

  ProductsBloc({APIService? apiService})
      : _apiService = apiService ?? APIService(),
        super(ProductsInitial()) {
    on<ProductsApiEvent>((event, emit) async {
      emit(ProductsLoading());
      try {
        final response = await _apiService.getProducts();
        emit(ProductsLoaded(response));
      } on ApiException catch (e) {
        switch (e.statusCode) {
          case 401:
            emit(ProductsUnAuthorized());
            break;

          case 422:
            String message = e.message;

            if (e.errors is Map && (e.errors as Map).isNotEmpty) {
              final firstError = (e.errors as Map).values.first;

              if (firstError is List && firstError.isNotEmpty) {
                message = firstError.first.toString();
              }
            }

            emit(ProductsError(message));
            break;

          case 408:
            emit(ProductsError(e.message));
            break;

          case 500:
            emit(const ProductsError("Internal Server Error"));
            break;

          case 503:
            emit(ProductsNoInternet());
            break;

          default:
            emit(ProductsError(e.message));
        }
      } catch (e) {
        emit(const ProductsError("Something went wrong"));
      }
    });
  }
}
