import 'package:dawa_today/src/app_db.dart';

class Product {
  int? id;

  String? name;
  String? nameAr;

  String? code;

  String? category;

  String? form;

  String? active;

  String? uses;

  String? desc;

  double? price;

  double? oldPrice;

  String? dateCreated;

  String? dateModified;

  String? image;

  String? company;
  int? score;

  bool? shortage;
  bool isFavorite = false;
  bool get hasOldPrice {
    final old = oldPrice?.round() ?? 0;
    final curr = price?.round() ?? 0;
    return old == curr
        ? false
        : old == 0
        ? false
        : true;
  }

  Product({
    this.id,
    this.name,
    this.nameAr,
    this.code,
    this.price,
    this.category,
    this.form,
    this.dateCreated,
    this.oldPrice,
    this.image,
    this.dateModified,
    this.shortage,
    this.desc,
    this.uses,
    this.score,
    this.active,
    this.company,
  });

  String get activeC => active?.split('+').join(' • ').trim() ?? "";
  String get descC => desc?.replaceAll(('--'), '\n').trim() ?? "";
  String get usesC =>
      uses
          ?.replaceAll('--', ' • ')
          .replaceAll(RegExp(r'\d+\-\s*'), '• ')
          .trim() ??
      "";
  bool get hasShortage => (shortage == true);
  double get priceChange {
    if (oldPrice == null || oldPrice == 0) return 0;
    return ((price ?? 0) - oldPrice!) / oldPrice! * 100;
  }

  Product.fromJson(Map<String, dynamic> json) {
    id = int.tryParse("${json['id']}") ?? 0;
    name = json['name'];
    nameAr = json['nameAr'];
    code = json['code'];
    price = double.tryParse("${json['price']}") ?? 0;
    oldPrice = double.tryParse("${json['oldPrice']}") ?? 0;
    category = json['description'];
    active = json['active'];
    uses = json['uses'];
    company = json['company']
        .toString()
        .split(' ')
        .map(
          (r) => r.isEmpty
              ? r
              : '${r[0].toUpperCase()}${r.toLowerCase().substring(1)}',
        )
        .join(' ');
    image = "https://dwaprices.com/${json['image']}";
    desc = json['pharmacology'];
    form = json['form'];
    shortage = json['shortage'] == 1;
    dateCreated = json['dateCreated'];
    dateModified = json['dateModified'];
    isFavorite = true;
  }

  Product.fromApiJson(Map<String, dynamic> json) {
    id = int.parse(json['id'].toString());
    isFavorite = AppDB.favoritesList.any((element) => element.id == id);
    name = "${json['name']}";
    nameAr = "${json['arabic']}";
    code = json['barcode'];
    price = double.tryParse("${json['price']}") ?? 0;
    oldPrice = double.tryParse("${json['oldprice']}") ?? 0;
    form = json['dosage_form'];
    active = json['active'];
    category = json['description'];
    desc = json['pharmacology'];
    uses = json['uses'];
    shortage = json['shortage'] == "0" ? false : true;
    image = "https://dwaprices.com/${json['img']}";
    dateModified = int.tryParse(json['Date_updated']) == null
        ? ""
        : DateTime.fromMillisecondsSinceEpoch(
            int.parse(json['Date_updated']) * 1000,
          ).toString();
    company = json['company']
        .toString()
        .split(' ')
        .map(
          (r) => r.isEmpty
              ? r
              : '${r[0].toUpperCase()}${r.toLowerCase().substring(1)}',
        )
        .join(' ');
  }

  Map<String, dynamic> toJson(Product product) {
    return {
      'id': product.id,
      'name': product.name,
      'nameAr': product.nameAr,
      'code': product.code,
      'category': product.category,
      'form': product.form,
      'active': product.active,
      'uses': product.uses,
      'description': product.desc,
      'price': product.price,
      'oldPrice': product.oldPrice,
      'dateCreated': product.dateCreated,
      'dateModified': product.dateModified,
      'image': product.image!.replaceAll('https://dwaprices.com/', ''),
      'company': product.company,
      'shortage': product.shortage == true ? 1 : 0,
    };
  }

  Map<String, dynamic> updateJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_id'] = id.toString();
    data['product_name'] = name;
    data['product_nameAr'] = nameAr;
    data['product_price'] = price.toString();
    data['product_category'] = category;
    data['product_code'] = code;
    data['product_uses'] = uses;
    data['product_desc'] = desc;
    data['product_active'] = active;
    data['product_form'] = form;
    data['product_company'] = company;
    return data;
  }
}

class ProductsModel {
  bool? success;

  String? message;

  List<Product>? products;

  List<String?>? categories;

  ProductsModel({this.success, this.message, this.products, this.categories});

  ProductsModel.fromApiJson(Map<String, dynamic> json) {
    products = <Product>[];
    if (json['data'] != null) {
      json['data'].forEach((v) {
        products!.add(Product.fromApiJson(v));
      });
    }
  }
  ProductsModel.fromAltJson(List<dynamic> json) {
    products = <Product>[];
    if (json.isNotEmpty) {
      for (var v in json) {
        products!.add(Product.fromApiJson(v));
      }
    }
  }
}
