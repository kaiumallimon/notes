import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_dimensions.dart';
import '../../../../core/constants/app_spacing.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/strings/app_strings.dart';
import '../../../../core/utils/app_haptics.dart';
import '../../../settings/presentation/providers/settings_provider.dart';
import '../providers/search_provider.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final SearchNotesProvider _searchProvider;
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchProvider = sl<SearchNotesProvider>();
  }

  @override
  void dispose() {
    _textController.dispose();
    _searchProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isGridView = context.watch<SettingsProvider>().isGridView;

    return ChangeNotifierProvider.value(
      value: _searchProvider,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: AppDimensions.iconStandard),
            tooltip: AppStrings.tooltipBack,
            onPressed: () {
              AppHaptics.lightImpact();
              context.pop();
            },
          ),
          title: TextField(
            controller: _textController,
            autofocus: true,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface,
            ),
            decoration: InputDecoration(
              hintText: AppStrings.searchHint,
              hintStyle: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.outline,
              ),
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: _searchProvider.onQueryChanged,
          ),
          actions: [
            if (_textController.text.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.close_rounded, size: AppDimensions.iconStandard),
                tooltip: AppStrings.actionClear,
                onPressed: () {
                  AppHaptics.selectionClick();
                  _textController.clear();
                  _searchProvider.clear();
                },
              ),
            AppSpacing.gapW8,
          ],
        ),
        body: Consumer<SearchNotesProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (provider.query.isEmpty) {
              return const EmptyNotesView(
                icon: Icons.search_rounded,
                title: AppStrings.titleSearch,
                subtitle: AppStrings.emptySearchSubtitle,
              );
            }

            if (provider.results.isEmpty) {
              return const EmptyNotesView(
                icon: Icons.search_off_rounded,
                title: AppStrings.emptySearchTitle,
                subtitle: AppStrings.emptySearchSubtitle,
              );
            }

            return Padding(
              padding: AppSpacing.paddingScreenHorizontal,
              child: isGridView
                  ? GridView.builder(
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.space3,
                        crossAxisSpacing: AppSpacing.space3,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: provider.results.length,
                      itemBuilder: (context, index) {
                        final note = provider.results[index];
                        return NoteCard(
                          items: provider.results.length,
                          index: index,
                          note: note,
                          onTap: () async {
                            await context.push(AppRoutes.editor, extra: note);
                            if (mounted) {
                              provider.onQueryChanged(_textController.text);
                            }
                          },
                        );
                      },
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
                      itemCount: provider.results.length,
                      separatorBuilder: (context, index) => AppSpacing.gapH12,
                      itemBuilder: (context, index) {
                        final note = provider.results[index];
                        return NoteCard(
                          index:index,
                          items: provider.results.length,
                          note: note,
                          onTap: () async {
                            await context.push(AppRoutes.editor, extra: note);
                            if (mounted) {
                              provider.onQueryChanged(_textController.text);
                            }
                          },
                        );
                      },
                    ),
            );
          },
        ),
      ),
    );
  }
}
