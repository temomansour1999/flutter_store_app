import 'package:flutter/cupertino.dart';

class Product {
  late String name;
  late String Catigure;
  late double price;
  late String details;
  late String MejorCat;
  bool isFavorite = false; // 👈 New

  Product(this.name, this.Catigure, this.price, this.details, this.MejorCat);

  bool matchesSearch(String query) {
    return name.toLowerCase().contains(query.toLowerCase()) ||
        Catigure.toLowerCase().contains(query.toLowerCase());
  }

  @override
  String toString() {
    return 'Product{name: $name, Catigure: $Catigure, price: $price}';
  }
}

class Cart extends ChangeNotifier {
  final List<Product> _items = [];
  final List<Product> _favorites = [];
  List<Product> get items => _items;
  List<Product> get favorites => _favorites;
  void addItem(Product item) {
    _items.add(item);
    notifyListeners();
  }

  void removeItem(Product item) {
    _items.remove(item);
    notifyListeners();
  }

  void removeAll() {
    _items.removeRange(0, _items.length);
    notifyListeners();
  }

  void toggleFavorite(Product item) {
    item.isFavorite = !item.isFavorite;

    if (item.isFavorite) {
      _favorites.add(item);
    } else {
      _favorites.remove(item);
    }
    notifyListeners();
  }

  bool isFavorite(Product item) {
    return _favorites.contains(item);
  }

  double get total => _items.fold(0, (sum, item) => sum + item.price);
}
