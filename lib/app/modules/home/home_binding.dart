import 'package:get/get.dart';
import '../../data/repositories/movie_repository.dart';
import 'home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MovieRepository>(() => MovieRepository());
    Get.lazyPut<HomeController>(() => HomeController(Get.find<MovieRepository>()));
  }
}
