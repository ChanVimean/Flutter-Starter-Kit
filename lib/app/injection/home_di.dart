import 'package:flutter_riverpod/misc.dart';

import '../../core/core.dart';
import '../../features/home/data/datasources/product_data_source.dart';
import '../../features/home/data/repository/product_repository_impl.dart';
import '../../features/home/presentation/providers/product_provider.dart';

final List<Override> homeDi = [
  productRepositoryProvider.overrideWith((ref) {
    final dio = ref.watch(dioProvider);
    final remote = ProductRemoteDataSource(dio);

    return ProductRepositoryImpl(remote);
  }),
];
