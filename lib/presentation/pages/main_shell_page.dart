import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_bloc.dart';
import 'package:rick_and_morty_app/presentation/blocs/favorites/favorites_state.dart';
import 'package:rick_and_morty_app/presentation/pages/characters_list_page.dart';
import 'package:rick_and_morty_app/presentation/pages/favorites_page.dart';
import 'package:rick_and_morty_app/presentation/theme/app_theme.dart';
import 'package:rick_and_morty_app/presentation/widgets/favorites_error_snackbars.dart';

final class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key});

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _selectedIndex = 0;
  final ValueNotifier<int> _visibleTab = ValueNotifier<int>(0);

  @override
  void dispose() {
    _visibleTab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemUiOverlayStyle,
      child: FavoritesErrorSnackbars(
        child: Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              const CharactersListPage(),
              FavoritesPage(visibleTab: _visibleTab),
            ],
          ),
          bottomNavigationBar: DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colorScheme.outlineVariant,
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (int index) {
                setState(() => _selectedIndex = index);
                _visibleTab.value = index;
              },
              destinations: const <Widget>[
                NavigationDestination(
                  icon: Icon(Icons.grid_view_outlined),
                  selectedIcon: Icon(Icons.grid_view_rounded),
                  label: 'БАЗА',
                ),
                NavigationDestination(
                  icon: _FavoritesBadgeIcon(
                    icon: Icon(Icons.bookmark_border_rounded),
                  ),
                  selectedIcon: _FavoritesBadgeIcon(
                    icon: Icon(Icons.bookmark_rounded),
                  ),
                  label: 'АРХИВ',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _FavoritesBadgeIcon extends StatelessWidget {
  const _FavoritesBadgeIcon({required this.icon});

  final Icon icon;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocSelector<FavoritesBloc, FavoritesState, int>(
      selector: (FavoritesState state) => state.items.length,
      builder: (BuildContext context, int count) {
        return Badge.count(
          count: count,
          isLabelVisible: count > 0,
          backgroundColor: colorScheme.primary,
          textColor: colorScheme.onPrimary,
          textStyle: const TextStyle(
            fontFamily: AppTheme.monoFont,
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
          child: icon,
        );
      },
    );
  }
}
