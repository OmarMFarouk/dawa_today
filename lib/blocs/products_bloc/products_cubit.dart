import 'dart:async';

import 'package:dawa_today/src/app_db.dart';
import 'package:dawa_today/src/app_shared.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/drug_model.dart';
import '../../apis/drugs.dart';
import 'products_states.dart';

class ProductsCubit extends Cubit<ProductsStates> {
  ProductsCubit() : super(ProductsInitial());
  static ProductsCubit get(context) => BlocProvider.of(context);
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController priceCont = TextEditingController();
  TextEditingController usesCont = TextEditingController();
  TextEditingController descCont = TextEditingController();
  TextEditingController activeCont = TextEditingController();
  TextEditingController companyCont = TextEditingController();
  TextEditingController costCont = TextEditingController();
  TextEditingController unitCont = TextEditingController(text: "1");
  TextEditingController searchCont = TextEditingController();
  final formKey = GlobalKey<FormState>();
  List<Product?> drugSearchList = [];
  List<Product?> alternativesList = [];
  List<String> searchesList = [];
  SearchController categoryCont = SearchController();
  Timer? _debounce;
  AppDB appDB = AppDB.instance;
  // Duration for debouncing - waits 800ms after user stops typing
  static const Duration _debounceDuration = Duration(milliseconds: 800);

  Future<void> fetchApiDrugs() async {
    // Cancel any pending timer
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
    }

    // Only proceed if search text is not empty
    if (searchCont.text.trim().isEmpty) {
      drugSearchList.clear();
      emit(ProductsInitial());
      return;
    }
    emit(ProductsLoading());
    clear(shouldRefresh: false);
    // Create new timer - API will only be called after user stops typing
    _debounce = Timer(_debounceDuration, () async {
      final r = await DrugsApi().fetchApiDrugs(keyWord: searchCont.text.trim());

      if (r == null || r.toString().startsWith('error')) {
        emit(ProductsFailure(msg: 'تحقق من الإنترنت'));
      } else if (r['success'] == false) {
        emit(ProductsFailure(msg: r['message']));
      } else {
        drugSearchList = ProductsModel.fromApiJson(r).products!;
        await populateMissingProductImages(drugSearchList);
        emit(ProductsInitial());
      }
    });
  }

  Future<void> fetchByAlts(String cat) async {
    emit(ProductsLoading());
    var r = await DrugsApi().fetchAlternatives(keyWord: cat.toLowerCase());
    if (r == null || r.toString().startsWith('error')) {
      emit(ProductsFailure(msg: 'تحقق من الإنترنت'));
    } else {
      alternativesList = ProductsModel.fromAltJson(
        r,
      ).products!.take(10).toList();
      await populateMissingProductImages(alternativesList);
    }
    emit(ProductsLoaded());
  }

  Future<void> fetchByCats(String cat) async {
    emit(ProductsLoading());
    clear(shouldRefresh: false);
    var r = await DrugsApi().fetchAlternatives(keyWord: cat);
    if (r == null || r.toString().startsWith('error')) {
      emit(ProductsFailure(msg: 'تحقق من الإنترنت'));
    } else {
      drugSearchList.clear();
      drugSearchList.addAll(ProductsModel.fromAltJson(r).products!.toList());
      await populateMissingProductImages(drugSearchList);
    }
    emit(ProductsLoaded());
  }

  Future<void> favoritesApiRefresh() async {
    emit(ProductsLoading());
    clear(shouldRefresh: false);
    for (Product product in AppDB.favoritesList) {
      var r = await DrugsApi().fetchApiDrugs(keyWord: product.id.toString());
      if (r == null || r.toString().startsWith('error')) {
        emit(ProductsFailure(msg: 'تحقق من الإنترنت'));
      } else if (r['success'] == false) {
        emit(ProductsFailure(msg: r['message']));
      } else {
        await appDB.deleteFavorite(product.id!);
        await appDB.addFavorite(Product.fromApiJson(r['data'][0]));
        emit(ProductsInitial());
      }
    }
    emit(ProductsLoaded());
  }

  manageFavorites(Product product) async {
    if (!product.isFavorite) {
      await appDB.addFavorite(product);
    } else {
      await appDB.deleteFavorite(product.id!);
    }
    if (drugSearchList.isNotEmpty) {
      final drug = drugSearchList.firstWhere((r) => r!.id == product.id);
      if (drug != null) {
        drug.isFavorite = !product.isFavorite;
      }
    }

    emit(ProductsLoaded());
  }

  // void getMatch() async {
  //   searchList.clear();
  //   final String keyWord = searchCont.text;
  //   if (keyWord == "") {
  //     searchList.clear();
  //   } else {
  //     var result = await AppHive.favoritesBox.getAllValues();
  //     for (var item in AppHive.favoritesList) {
  //       if (item!.company!.toLowerCase().contains(keyWord.toLowerCase()) ||
  //           item.name!.toLowerCase().contains(keyWord.toLowerCase()) ||
  //               !searchList.contains(item)) {
  //         searchList.add(item);
  //       }
  //     }
  //   }
  //   emit(ProductsInitial());
  // }

  // void onCheckAll() {
  //   if (checkedList.isEmpty) {
  //     checkedList.clear();
  //     checkedList.addAll(
  //       searchList.isNotEmpty
  //           ? searchList
  //           : AppGlobals.productsModel!.products! as List<Product>,
  //     );
  //   } else {
  //     checkedList.clear();
  //   }
  //   emit(ProductsInitial());
  // }

  void refreshState() => emit(ProductsInitial());
  void fetchSearches() {
    searchesList = AppShared.getSearches();
    refreshState();
  }

  void clearSearches() async {
    await AppShared.clearSearches();
    searchesList.clear();
    refreshState();
  }

  void saveSearches() async {
    await AppShared.saveSearch(searchCont.text);
    fetchSearches();
  }

  Future<void> populateMissingProductImages(List<Product?> productList) async {
    final List<Future<void>> tasks = [];

    for (final element in productList) {
      if (element != null &&
          (element.image == "" || element.image!.endsWith('/'))) {
        final task = DrugsApi().fetchAltImage(element.name!).then((
          scrapedImageUrl,
        ) {
          if (scrapedImageUrl.isNotEmpty) {
            element.image = scrapedImageUrl;
          }
        });

        tasks.add(task);
      }
    }

    if (tasks.isNotEmpty) {
      await Future.wait(tasks);
    }
  }

  void clear({shouldRefresh = true}) {
    nameController.clear();
    codeController.clear();
    priceCont.clear();
    costCont.clear();
    companyCont.clear();
    usesCont.clear();
    activeCont.clear();
    descCont.clear();
    selectedCategory = '';
    selectedForm = '';
    drugSearchList.clear();
    alternativesList.clear();
    if (shouldRefresh) refreshState();
  }
}

String selectedCategory = "";
String selectedForm = "";
