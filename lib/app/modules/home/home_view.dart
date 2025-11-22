import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/movie.dart';
import 'home_controller.dart';
import 'widgets/movie_card.dart';
import 'widgets/movie_detail_screen.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  void _openDetails(Movie m) {
    Get.bottomSheet(
      MovieDetailSheet(movie: m),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Movie Discovery',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56), // height of the search row
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Obx(() {
              final hasText = controller.query.value.isNotEmpty;
              return TextField(
                controller: controller.searchCtrl,
                decoration: InputDecoration(
                  hintText: 'Search movies...',
                  isDense: true,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: hasText
                      ? IconButton(
                    onPressed: controller.onClearSearch,
                    icon: const Icon(Icons.clear),
                  )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              );
            }),
          ),
        ),
      ),

      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value && controller.movies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (controller.error.isNotEmpty && controller.movies.isEmpty) {
            return _ErrorState(
              message: controller.error.value,
              onRetry: controller.refreshList,
            );
          }
          return RefreshIndicator(
            onRefresh: controller.refreshList,
            child: LayoutBuilder(
              builder: (context, cons) {
                final isTablet = cons.maxWidth >= 600;
                if (!isTablet) {
                  // List for phones
                  return ListView.builder(
                    controller: controller.scrollCtrl,
                    padding: const EdgeInsets.all(8),
                    itemCount: controller.movies.length + (controller.isLoadingMore.value ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i >= controller.movies.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final m = controller.movies[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: MovieCard(
                          movie: m,
                          isGrid: false,
                          onTap: () => _openDetails(m),
                        ),
                      );
                    },
                  );
                } else {
                  // Grid for tablets/wide
                  final columns = cons.maxWidth >= 900 ? 3 : 2;
                  return GridView.builder(
                    controller: controller.scrollCtrl,
                    padding: const EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 2 / 3.2,
                    ),
                    itemCount: controller.movies.length + (controller.isLoadingMore.value ? 1 : 0),
                    itemBuilder: (ctx, i) {
                      if (i >= controller.movies.length) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final m = controller.movies[i];
                      return MovieCard(
                        movie: m,
                        isGrid: true,
                        onTap: () => _openDetails(m),
                      );
                    },
                  );
                }
              },
            ),
          );
        }),
      ),
    );
  }
}


class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
