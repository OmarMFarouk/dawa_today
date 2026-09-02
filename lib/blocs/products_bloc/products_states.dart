abstract class ProductsStates {}

class ProductsLoading extends ProductsStates {}

class ProductsLoaded extends ProductsStates {}

class ProductsInitial extends ProductsStates {}

class ProductsFailure extends ProductsStates {
  String msg = '';
  ProductsFailure({required this.msg});
}

class ProductsSuccess extends ProductsStates {
  String msg = '';
  ProductsSuccess({required this.msg});
}
