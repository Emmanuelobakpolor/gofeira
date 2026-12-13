import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../models/seller_models.dart';

/// Lets a dashboard page switch tabs or open a detail page inside the
/// shell, and go back from one.
class SellerNav extends InheritedWidget {
  const SellerNav({
    super.key,
    required this.go,
    required this.open,
    required this.back,
    required super.child,
  });

  /// Switch to the sidebar item at the index.
  final void Function(int index) go;

  /// Show a detail page in place of the current tab.
  final void Function(Widget page) open;
  final VoidCallback back;

  @override
  bool updateShouldNotify(SellerNav old) => false;

  static SellerNav of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SellerNav>()!;
}

/// Sidebar positions.
class Tabs {
  Tabs._();

  static const overview = 0;
  static const orders = 1;
  static const inventory = 2;
  static const storefront = 3;
  static const earnings = 4;
  static const analytics = 5;
  static const markets = 6;
  static const settings = 7;
}

/// Scrolling page body, centred and capped in width.
class DashPage extends StatelessWidget {
  const DashPage({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Page title, quiet line beneath and optional actions on the right.
class PageHeader extends StatelessWidget {
  const PageHeader(
    this.title,
    this.subtitle, {
    super.key,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final String subtitle;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (onBack != null)
          TextButton.icon(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('Back'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 30),
            ),
          ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: LayoutBuilder(
        builder: (context, c) {
          if (c.maxWidth < 640 || actions.isEmpty) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                text,
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
                ],
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(child: text),
              Wrap(spacing: 8, children: actions),
            ],
          );
        },
      ),
    );
  }
}

/// White bordered panel with a heading.
class DashPanel extends StatelessWidget {
  const DashPanel({
    super.key,
    required this.child,
    this.title,
    this.action,
    this.onAction,
    this.padding = const EdgeInsets.all(18),
  });

  final String? title;
  final String? action;
  final VoidCallback? onAction;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    title!,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (action != null)
                  TextButton(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 28),
                    ),
                    child: Text(
                      action!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// Number card for a row of headline figures.
class DashStat extends StatelessWidget {
  const DashStat(this.label, this.value, this.note, {super.key, this.tint});

  final String label;
  final String value;
  final String note;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint ?? Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            note,
            style: const TextStyle(fontSize: 11, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

/// Lays stats out 4 across on wide screens, 2 on narrow.
class StatRow extends StatelessWidget {
  const StatRow(this.stats, {super.key});

  final List<Widget> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 800 ? stats.length.clamp(1, 4) : 2;
        const gap = 12.0;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [for (final s in stats) SizedBox(width: w, child: s)],
        );
      },
    );
  }
}

/// Main column plus a narrower side column; stacks below 960px.
class TwoColumn extends StatelessWidget {
  const TwoColumn({super.key, required this.main, required this.side});

  final Widget main;
  final Widget side;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 960) {
      return Column(children: [main, const SizedBox(height: 16), side]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: main),
        const SizedBox(width: 16),
        Expanded(flex: 2, child: side),
      ],
    );
  }
}

enum Tone { green, amber, red, grey }

/// Small rounded status label.
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, this.tone = Tone.green});

  final String label;
  final Tone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (tone) {
      Tone.green => (AppColors.primaryLight, AppColors.primary),
      Tone.amber => (const Color(0xFFFFF7E6), const Color(0xFF8A5A00)),
      Tone.red => (AppColors.errorLight, AppColors.error),
      Tone.grey => (const Color(0xFFF1F1F1), AppColors.textSecondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  static Tone forOrder(OrderStatus s) => switch (s) {
    OrderStatus.newOrder => Tone.amber,
    OrderStatus.preparing || OrderStatus.ready => Tone.green,
    OrderStatus.delivered => Tone.grey,
    OrderStatus.declined => Tone.red,
  };
}

/// Header row plus data rows with proportional column widths.
class DataGrid extends StatelessWidget {
  const DataGrid({
    super.key,
    required this.headers,
    required this.rows,
    required this.flex,
    this.onRowTap,
  });

  final List<String> headers;
  final List<List<Widget>> rows;
  final List<int> flex;
  final void Function(int row)? onRowTap;

  @override
  Widget build(BuildContext context) {
    Widget line(List<Widget> cells, {VoidCallback? onTap}) {
      return InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              for (var i = 0; i < cells.length; i++)
                Expanded(
                  flex: flex[i],
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: cells[i],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        line([
          for (final h in headers)
            Text(
              h,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.textHint,
              ),
            ),
        ]),
        for (var i = 0; i < rows.length; i++) ...[
          const Divider(height: 1, color: AppColors.divider),
          line(rows[i], onTap: onRowTap == null ? null : () => onRowTap!(i)),
        ],
      ],
    );
  }
}

/// Plain cell text.
class Cell extends StatelessWidget {
  const Cell(this.text, {super.key, this.bold = false, this.muted = false});

  final String text;
  final bool bold;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 13,
        fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
        color: muted ? AppColors.textSecondary : AppColors.textPrimary,
      ),
    );
  }
}

/// Row of selectable filter chips.
class FilterBar extends StatelessWidget {
  const FilterBar({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o),
            selected: o == selected,
            onSelected: (_) => onSelected(o),
            selectedColor: AppColors.primaryLight,
            backgroundColor: Colors.white,
            showCheckmark: false,
            side: BorderSide(
              color: o == selected ? AppColors.primary : AppColors.border,
            ),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: o == selected
                  ? AppColors.primary
                  : AppColors.textSecondary,
            ),
          ),
      ],
    );
  }
}

/// Green filled button sized for dashboards.
class DashButton extends StatelessWidget {
  const DashButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    this.destructive = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    const pad = EdgeInsets.symmetric(horizontal: 16, vertical: 14);
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 6)],
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
    return outlined
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color),
              shape: shape,
              padding: pad,
            ),
            child: child,
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: color,
              shape: shape,
              padding: pad,
            ),
            child: child,
          );
  }
}

/// Label / value row inside a panel.
class KeyValue extends StatelessWidget {
  const KeyValue(this.label, this.value, {super.key, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: bold ? 15 : 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
