import '../../domain/entities/home_entity.dart';
import '../models/home_model.dart';

abstract interface class HomeRemoteDataSource {
  Future<HomeModel> getHomeData({OnHomeHeaderChanged? onHeaderChanged});
}
