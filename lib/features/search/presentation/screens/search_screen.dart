// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/widgets/animations/animated_press_card.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/core/widgets/async_value_view.dart';
import 'package:saldocerto/core/widgets/list_skeleton.dart';
import 'package:saldocerto/core/widgets/state_views.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/domain/category_icons.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/home/presentation/widgets/screen_tutorial.dart';
import 'package:saldocerto/features/search/application/search_controller.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> with ScreenTutorialHost<SearchScreen> {
  final _controller = TextEditingController();

  final _kField = GlobalKey();
  final _kFilters = GlobalKey();
  final _kResults = GlobalKey();

  @override
  String get tourId => TourIds.search;

  @override
  String get tutorialScope => 'search';

  @override
  List<TutorialStep> tutorialSteps(AppLocalizations l10n) => [
    TutorialStep(key: _kField, title: l10n.tutorialSearchFieldTitle, description: l10n.tutorialSearchFieldDesc),
    TutorialStep(key: _kFilters, title: l10n.tutorialSearchTypeTitle, description: l10n.tutorialSearchTypeDesc),
    TutorialStep(key: _kResults, title: l10n.tutorialSearchFiltersTitle, description: l10n.tutorialSearchFiltersDesc),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Tx>> resultsAsync = ref.watch(searchResultsProvider);
    final filter = ref.watch(searchFilterProvider);
    final categories = ref.watch(categoriesControllerProvider).asData?.value ?? const <Category>[];
    final accounts = ref.watch(accountsControllerProvider).asData?.value ?? const <Account>[];
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    maybeStartTutorial();

    return Scaffold(
      appBar: AppBar(
        title: tutorialTarget(
          tutorialSteps(l10n)[0],
          tutorialScope,
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              border: InputBorder.none,
              hintStyle: TextStyle(color: scheme.onSurfaceVariant),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        _controller.clear();
                        ref.read(searchFilterProvider.notifier).setQuery('');
                      },
                    )
                  : null,
            ),
            onChanged: (v) => ref.read(searchFilterProvider.notifier).setQuery(v),
          ),
        ),
      ),
      body: Column(
        children: [
          tutorialTarget(
            tutorialSteps(l10n)[1],
            tutorialScope,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  FilterChip(
                    label: Text(l10n.searchFilterIncomes),
                    selected: filter.type == TxType.income,
                    avatar: const Icon(Icons.north_east_rounded, size: 18),
                    onSelected: (on) => ref.read(searchFilterProvider.notifier).setType(on ? TxType.income : null),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilterChip(
                    label: Text(l10n.searchFilterExpenses),
                    selected: filter.type == TxType.expense,
                    avatar: const Icon(Icons.south_west_rounded, size: 18),
                    onSelected: (on) => ref.read(searchFilterProvider.notifier).setType(on ? TxType.expense : null),
                  ),
                  if (accounts.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.sm),
                    DropdownButton<String?>(
                      value: filter.accountId,
                      underline: const SizedBox(),
                      hint: Text(l10n.searchWalletHint),
                      items: [
                        DropdownMenuItem(value: null, child: Text(l10n.searchAllWallets)),
                        for (final a in accounts) DropdownMenuItem(value: a.id, child: Text(a.name)),
                      ],
                      onChanged: (v) => ref.read(searchFilterProvider.notifier).setAccount(v),
                    ),
                  ],
                  if (categories.isNotEmpty) ...[
                    const SizedBox(width: AppSpacing.sm),
                    DropdownButton<String?>(
                      value: filter.categoryId,
                      underline: const SizedBox(),
                      hint: Text(l10n.searchCategoryHint),
                      items: [
                        DropdownMenuItem(value: null, child: Text(l10n.searchAllCategories)),
                        for (final c in categories) DropdownMenuItem(value: c.id, child: Text(c.name)),
                      ],
                      onChanged: (v) => ref.read(searchFilterProvider.notifier).setCategory(v),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: tutorialTarget(
              tutorialSteps(l10n)[2],
              tutorialScope,
              AsyncValueView(
                value: resultsAsync,
                onRetry: () => ref.invalidate(searchResultsProvider),
                loading: const ListSkeleton(),
                data: (List<Tx> txs) {
                  if (txs.isEmpty) {
                    return EmptyView(
                      icon: Icons.search_off_rounded,
                      message: l10n.searchEmpty,
                      action: OutlinedButton(
                        onPressed: () {
                          _controller.clear();
                          ref.read(searchFilterProvider.notifier).reset();
                        },
                        child: Text(l10n.searchClearFilters),
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
                        child: Text(
                          l10n.searchResultCount(txs.length),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: txs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                          itemBuilder: (context, i) {
                            final tx = txs[i];
                            final isExpense = tx.type == TxType.expense;
                            final category = categories.cast<Category?>().firstWhere(
                              (c) => c?.id == tx.categoryId,
                              orElse: () => null,
                            );
                            final account = accounts.cast<Account?>().firstWhere(
                              (a) => a?.id == tx.accountId,
                              orElse: () => null,
                            );
                            final iconColor = category != null
                                ? Color(category.colorValue)
                                : (isExpense ? AppColors.expense : AppColors.income);

                            final subtitleParts = <String>[
                              Formatters.date(tx.occurredOn),
                              if (category != null) category.name,
                              if (account != null) account.name,
                              if (tx.installmentLabel != null) tx.installmentLabel!,
                            ];

                            return StaggeredItem(
                              index: i,
                              child: AnimatedPressCard(
                                onTap: () => showAddTransactionSheet(context, existing: tx),
                                borderRadius: BorderRadius.circular(AppRadii.lg),
                                child: Card(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 44,
                                          height: 44,
                                          decoration: BoxDecoration(
                                            color: iconColor.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(AppRadii.sm),
                                          ),
                                          child: Icon(
                                            category != null
                                                ? CategoryIcons.resolve(category.iconKey)
                                                : (isExpense ? Icons.south_west_rounded : Icons.north_east_rounded),
                                            color: iconColor,
                                            size: 22,
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.md),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                tx.description.isEmpty ? subtitleParts.first : tx.description,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.titleSmall?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                subtitleParts.join(' • '),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme.textTheme.bodySmall?.copyWith(
                                                  color: scheme.onSurfaceVariant,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: AppSpacing.sm),
                                        Text(
                                          '${isExpense ? "- " : "+ "}${Formatters.money(tx.amount)}',
                                          style: theme.textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w800,
                                            color: isExpense ? AppColors.expense : AppColors.income,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
