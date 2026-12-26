import 'package:bookly/constants.dart';
import 'package:bookly/core/widgets/brand.dart';
import 'package:bookly/features/library/presentation/manager/library_cubit.dart';
import 'package:bookly/features/library/presentation/views/library_view.dart';
import 'package:bookly/features/search/presentation/views/search_view.dart';
import 'package:bookly/features/home/domain/repos/home_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../manager/discover_cubit.dart';
import 'widgets/offline_shelf.dart';
import 'widgets/online_shelf.dart';
import 'widgets/reading_spotlight.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int index = 0;
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DiscoverCubit(context.read<HomeRepo>())..load(),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Frame(
            IndexedStack(
              index: index,
              children: [
                TickerMode(enabled: index == 0, child: const _DiscoverView()),
                TickerMode(enabled: index == 1, child: const SearchView()),
                TickerMode(
                  enabled: index == 2,
                  child: LibraryView(explore: () => setState(() => index = 0)),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBarTheme(
          data: NavigationBarThemeData(
            backgroundColor: const Color(0xff211b2f),
            indicatorColor: const Color(0xff533446),
            labelTextStyle: WidgetStateProperty.resolveWith(
              (states) => TextStyle(
                fontSize: 12,
                color: states.contains(WidgetState.selected) ? accent : mist,
              ),
            ),
          ),
          child: NavigationBar(
            height: 68,
            selectedIndex: index,
            onDestinationSelected: (i) {
              FocusScope.of(context).unfocus();
              setState(() => index = i);
            },
            destinations: const [
              NavigationDestination(
                tooltip: '',
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore, color: accent),
                label: 'Discover',
              ),
              NavigationDestination(
                tooltip: '',
                icon: Icon(Icons.search),
                selectedIcon: Icon(Icons.search, color: accent),
                label: 'Search',
              ),
              NavigationDestination(
                tooltip: '',
                icon: Icon(Icons.bookmarks_outlined),
                selectedIcon: Icon(Icons.bookmarks, color: accent),
                label: 'My library',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverView extends StatelessWidget {
  const _DiscoverView();
  @override
  Widget build(BuildContext context) {
    final offline = context.select((LibraryCubit c) => c.state.warn);
    return RefreshIndicator(
      onRefresh: () => context.read<DiscoverCubit>().load(),
      child: ListView(
        key: const PageStorageKey('discover'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 26),
        children: [
          Row(
            children: [
              const Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Brand(),
                ),
              ),
              IconButton(
                tooltip: 'About Bookly',
                onPressed: () => showAboutDialog(
                  context: context,
                  applicationName: 'Bookly',
                  applicationIcon: Image.asset(
                    'assets/images/mark.png',
                    width: 46,
                  ),
                  applicationVersion: '1.1.1',
                  children: const [
                    Text(
                      'Six English classics are included for offline reading. Other titles open on Google Books. Reading history and saved books stay on this device.',
                    ),
                  ],
                ),
                icon: const Icon(Icons.info_outline_rounded, color: mist),
              ),
            ],
          ),
          if (offline)
            const Text(
              'Storage unavailable. Changes may only last this session.',
              style: TextStyle(color: accent),
            ),
          const SizedBox(height: 16),
          const ReadingSpotlight(),
          const SizedBox(height: 26),
          const OfflineShelf(),
          const OnlineShelf(),
        ],
      ),
    );
  }
}
