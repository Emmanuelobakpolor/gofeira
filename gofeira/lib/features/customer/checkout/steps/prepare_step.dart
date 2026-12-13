import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/dates.dart';
import '../../../../core/widgets/qty_stepper.dart';
import '../../models/checkout_options.dart';
import '../../state/shop_controller.dart';
import '../../widgets/day_picker.dart';
import '../../widgets/select_chip.dart';
import '../checkout_draft.dart';
import '../clean_per_item_sheet.dart';
import '../widgets/checkout_widgets.dart';

/// Step 1: how items are readied, and optional cooking.
class PrepareStep extends StatelessWidget {
  const PrepareStep({super.key, required this.draft});

  final CheckoutDraft draft;

  Future<void> _choosePerItem(BuildContext context) async {
    final anyOn = await showCleanPerItemSheet(context);
    if (anyOn == false) {
      draft.update(() => draft.preparation = Preparation.asReceived);
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = ShopScope.of(context);
    final cleaningFee = shop.cartLines.length * CheckoutFees.cleaningPerItem;

    return ListenableBuilder(
      listenable: draft,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        children: [
          const StepHeading(
            title: 'Preparation',
            subtitle: 'How should we get your items ready?',
          ),
          OptionCard(
            icon: Icons.water_drop_outlined,
            title: 'Clean & package',
            subtitle: 'Washed, sorted and packed, ready to use',
            fee: draft.preparation == Preparation.cleanAndPackage
                ? draft.preparationFee(shop)
                : cleaningFee,
            selected: draft.preparation == Preparation.cleanAndPackage,
            onTap: () => draft.update(() {
              draft.preparation = Preparation.cleanAndPackage;
              if (draft.preparationFee(shop) == 0) {
                for (final line in shop.cartLines) {
                  shop.setCleanAndPackage(line, true);
                }
              }
            }),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: draft.preparation == Preparation.cleanAndPackage ? 1 : 0,
              child: TextButton(
                onPressed: draft.preparation == Preparation.cleanAndPackage
                    ? () => _choosePerItem(context)
                    : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
                child: const Text(
                  'Choose per item',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          OptionCard(
            icon: Icons.shopping_bag_outlined,
            title: 'Proceed without cleaning',
            subtitle: 'Delivered as received from the market',
            selected: draft.preparation == Preparation.asReceived,
            onTap: () =>
                draft.update(() => draft.preparation = Preparation.asReceived),
          ),
          const SizedBox(height: 26),
          const StepHeading(
            title: 'Cooking',
            subtitle: 'Want it cooked too? Optional.',
          ),
          OptionCard(
            icon: Icons.inventory_2_outlined,
            title: 'No cooking',
            subtitle: 'Just deliver my items',
            selected: draft.cooking == Cooking.none,
            onTap: () => draft.update(() => draft.cooking = Cooking.none),
          ),
          const SizedBox(height: 12),
          OptionCard(
            icon: Icons.soup_kitchen_outlined,
            title: 'Cook for me',
            subtitle: 'We cook it and deliver it ready to eat',
            fee: Cooking.cookForMe.fee,
            selected: draft.cooking == Cooking.cookForMe,
            onTap: () => draft.update(() => draft.cooking = Cooking.cookForMe),
            details: _CookDetails(draft: draft),
          ),
          const SizedBox(height: 12),
          OptionCard(
            icon: Icons.restaurant_outlined,
            title: 'Book a chef',
            subtitle: 'A chef cooks it at your home',
            fee: Cooking.bookChef.fee,
            selected: draft.cooking == Cooking.bookChef,
            onTap: () => draft.update(() => draft.cooking = Cooking.bookChef),
            details: _ChefDetails(draft: draft),
          ),
        ],
      ),
    );
  }
}

class _CookDetails extends StatelessWidget {
  const _CookDetails({required this.draft});

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: Color(0x22036A08)),
        const SizedBox(height: 12),
        const FieldLabel('What should we cook?'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final dish in cookDishes)
              SelectChip(
                label: dish,
                height: 36,
                selected: draft.dish == dish,
                onTap: () => draft.update(() => draft.dish = dish),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _CounterRow(
          title: 'Servings',
          subtitle:
              'Enough for ${draft.servings} '
              '${draft.servings == 1 ? 'person' : 'people'}',
          value: draft.servings,
          min: 1,
          max: 20,
          onChanged: (v) => draft.update(() => draft.servings = v),
        ),
        const SizedBox(height: 12),
        NoteField(
          controller: draft.cookNotes,
          hint: 'Notes for the cook (optional)',
        ),
      ],
    );
  }
}

class _ChefDetails extends StatelessWidget {
  const _ChefDetails({required this.draft});

  final CheckoutDraft draft;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = upcomingDays(5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(height: 1, color: Color(0x22036A08)),
        const SizedBox(height: 12),
        const FieldLabel('When should the chef arrive?'),
        DayPicker(
          days: days,
          selected: draft.chefDay,
          onSelected: (day) => draft.update(() {
            draft.chefDay = day;
            if (!_hourOpen(day, draft.chefHour, now)) {
              draft.chefHour = chefArrivalHours.firstWhere(
                (h) => _hourOpen(day, h, now),
                orElse: () => chefArrivalHours.last,
              );
            }
          }),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            for (var i = 0; i < chefArrivalHours.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: SelectChip(
                  label: hourLabel(chefArrivalHours[i]),
                  height: 36,
                  expand: true,
                  selected: draft.chefHour == chefArrivalHours[i],
                  onTap: _hourOpen(draft.chefDay, chefArrivalHours[i], now)
                      ? () => draft.update(
                          () => draft.chefHour = chefArrivalHours[i],
                        )
                      : null,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        _CounterRow(
          title: 'Guests',
          subtitle: 'Up to 4 hours of cooking',
          value: draft.guests,
          min: 1,
          max: 30,
          onChanged: (v) => draft.update(() => draft.guests = v),
        ),
        const SizedBox(height: 12),
        NoteField(
          controller: draft.chefRequest,
          hint: 'What should the chef cook?',
        ),
      ],
    );
  }

  /// A chef needs at least two hours' notice.
  static bool _hourOpen(DateTime day, int hour, DateTime now) =>
      !isSameDay(day, now) || hour >= now.hour + 2;
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        QtyStepper(
          value: value,
          buttonSize: 30,
          valueWidth: 36,
          onDecrement: value > min ? () => onChanged(value - 1) : null,
          onIncrement: value < max ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}
