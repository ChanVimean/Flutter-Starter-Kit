abstract final class ProductEndpoint {
  static const String products = '/products';

  static String productById(int id) => '/products/$id';
}
