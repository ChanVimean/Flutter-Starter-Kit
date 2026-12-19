import '../../domain/entities/product.dart';
import '../../domain/repository/product_repository.dart';
import '../datasources/product_data_source.dart';
import '../models/product_model.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._remote);

  final ProductRemoteDataSource _remote;

  @override
  Future<List<Product>> getProducts() async {
    final products = await _remote.getProducts();

    return products.map(_mapToEntity).toList();
  }

  @override
  Future<Product> getProductById(int id) async {
    final product = await _remote.getProductById(id);

    return _mapToEntity(product);
  }

  Product _mapToEntity(ProductModel model) {
    return Product(
      id: model.id,
      title: model.title,
      price: model.price,
      category: model.category,
      image: model.image,
      description: model.description,
      rating: model.rating,
      ratingCount: model.ratingCount,
    );
  }
}
