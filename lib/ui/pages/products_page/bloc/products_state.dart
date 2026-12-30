part of 'products_bloc.dart';

@immutable
abstract class ProductsState extends Equatable {
  const ProductsState();
}

class ProductsInitial extends ProductsState {
  @override
  List<Object?> get props => [];
}

class ProductsLoading extends ProductsState {
  @override
  List<Object?> get props => [];
}

class ProductsLoaded extends ProductsState {
  final List<ProductsResponse> response;
  const ProductsLoaded(this.response);
  @override
  List<Object?> get props => [response];
}

class ProductsError extends ProductsState {
  final String message;
  const ProductsError(this.message);
  @override
  List<Object?> get props => [message];
}

class ProductsUnAuthorized extends ProductsState {
  @override
  List<Object?> get props => [];
}

class ProductsNoInternet extends ProductsState {
  @override
  List<Object?> get props => [];
}
