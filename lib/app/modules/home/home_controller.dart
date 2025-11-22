import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/movie.dart';
import '../../data/repositories/movie_repository.dart';

class HomeController extends GetxController {
  HomeController(this._repo);

  final MovieRepository _repo;


  final RxList<Movie> movies = <Movie>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxString error = ''.obs;


  final TextEditingController searchCtrl = TextEditingController();
  final RxString query = ''.obs;

  int _page = 1;
  int _totalPages = 1;
  bool get hasMore => _page < _totalPages;


  final Map<String, List<Movie>> _firstPageCache = {};


  final ScrollController scrollCtrl = ScrollController();

  @override
  void onInit() {
    super.onInit();
    _loadFirst();

    debounce<String>(query, (q) {
      _onQueryChanged(q);
    }, time: const Duration(milliseconds: 500));

    scrollCtrl.addListener(_onScroll);
    searchCtrl.addListener(() {
      query.value = searchCtrl.text.trim();
    });
  }

  Future<void> _loadFirst() async {
    error.value = '';
    isLoading.value = true;
    _page = 1;

    try {
      if (query.value.isEmpty) {
        final (items, totalPages) = await _repo.fetchPopular(_page);
        _totalPages = totalPages;
        movies.assignAll(items);
      } else {

        final key = query.value.toLowerCase();
        if (_firstPageCache.containsKey(key)) {
          movies.assignAll(_firstPageCache[key]!);

          final (_, totalPages) = await _repo.search(query.value, 1);
          _totalPages = totalPages;
        } else {
          final (items, totalPages) = await _repo.search(query.value, 1);
          _totalPages = totalPages;
          movies.assignAll(items);
          _firstPageCache[key] = items;
        }
      }
    } catch (e) {
      error.value = 'Failed to load movies';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshList() async {
    _page = 1;
    await _loadFirst();
  }

  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore) return;
    isLoadingMore.value = true;
    error.value = '';

    try {
      _page++;
      if (query.value.isEmpty) {
        final (items, totalPages) = await _repo.fetchPopular(_page);
        _totalPages = totalPages;
        movies.addAll(items);
      } else {
        final (items, totalPages) = await _repo.search(query.value, _page);
        _totalPages = totalPages;
        movies.addAll(items);
      }
    } catch (_) {
      error.value = 'Couldn’t load more';
      _page--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void _onScroll() {
    final position = scrollCtrl.position;
    if (position.pixels > position.maxScrollExtent - 400) {
      loadMore();
    }
  }

  void onClearSearch() {
    searchCtrl.clear();
    query.value = '';
    _page = 1;
    _totalPages = 1;
    _loadFirst();
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _onQueryChanged(String q) {
    _page = 1;
    _totalPages = 1;
    _loadFirst();
  }

  @override
  void onClose() {
    scrollCtrl.dispose();
    searchCtrl.dispose();
    super.onClose();
  }
}
