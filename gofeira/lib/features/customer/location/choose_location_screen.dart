import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../auth/widgets/auth_app_bar.dart';
import '../data/mock_locations.dart';
import '../home/sheets/sheet_frame.dart';
import '../models/shop_location.dart';
import '../state/shop_controller.dart';
import '../widgets/select_chip.dart';

/// "Where are you shopping from?" Pops with `true` once a location is
/// confirmed and saved.
class ChooseLocationScreen extends StatefulWidget {
  const ChooseLocationScreen({super.key});

  @override
  State<ChooseLocationScreen> createState() => _ChooseLocationScreenState();
}

class _ChooseLocationScreenState extends State<ChooseLocationScreen> {
  final _search = TextEditingController();
  late MarketState _state;
  late ShopLocation? _selected;
  bool _locating = false;

  String get _query => _search.text.trim().toLowerCase();

  @override
  void initState() {
    super.initState();
    final current = ShopScope.read(context).location;
    _state = MockLocations.states.firstWhere(
      (s) => s.label == current.state.label,
      orElse: () => MockLocations.states.first,
    );
    _selected = current;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Frontend only: pretends to read GPS, then lands on the default area.
  Future<void> _useCurrentLocation() async {
    FocusScope.of(context).unfocus();
    setState(() => _locating = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final here = MockLocations.current;
    setState(() {
      _locating = false;
      _search.clear();
      _state = here.state;
      _selected = here;
    });
    _confirm(here);
  }

  Future<void> _confirm(ShopLocation location) async {
    FocusScope.of(context).unfocus();
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => _ConfirmLocationSheet(location: location),
    );
    if (confirmed != true || !mounted) return;
    ShopScope.read(context).setLocation(location);
    Navigator.of(context).pop(true);
  }

  /// Areas in the chosen state, or matches across every state while
  /// searching.
  List<ShopLocation> get _areas {
    if (_query.isEmpty) {
      return [
        for (final area in _state.areas)
          ShopLocation(state: _state, area: area),
      ];
    }
    return [
      for (final state in MockLocations.states)
        for (final area in state.areas)
          if (area.name.toLowerCase().contains(_query) ||
              state.label.toLowerCase().contains(_query))
            ShopLocation(state: state, area: area),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final areas = _areas;
    final searching = _query.isNotEmpty;
    final selected = _selected;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const AuthAppBar(title: 'Choose location'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          const Text(
            'Where are you shopping from?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'We’ll show the markets and goods in your area.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 18),
          _SearchBox(controller: _search, onChanged: () => setState(() {})),
          const SizedBox(height: 12),
          _CurrentLocationRow(
            locating: _locating,
            onUse: _locating ? null : _useCurrentLocation,
          ),
          if (!searching) ...[
            const SizedBox(height: 22),
            const _Label('State'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final state in MockLocations.states)
                  SelectChip(
                    label: state.label,
                    height: 36,
                    selected: state.label == _state.label,
                    onTap: () => setState(() {
                      _state = state;
                      if (_selected?.state.label != state.label) {
                        _selected = null;
                      }
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 22),
          _Label(searching ? 'Results' : 'City or area in ${_state.shortName}'),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Column(
              key: ValueKey('${_state.label}-$_query'),
              children: [
                if (areas.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Text(
                      'We’re not in that area yet. Try a nearby city.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                for (final location in areas) ...[
                  _AreaRow(
                    title: searching ? location.label : location.area.name,
                    subtitle: location.area.marketsLabel,
                    selected: location == selected,
                    onTap: () => setState(() => _selected = location),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: PrimaryButton(
            label: 'Continue',
            trailingIcon: Icons.arrow_forward,
            onPressed: selected == null ? null : () => _confirm(selected),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: AppColors.border),
    );
    return SizedBox(
      height: 48,
      child: TextField(
        controller: controller,
        onChanged: (_) => onChanged(),
        textInputAction: TextInputAction.search,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: 'Search your city or area',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.zero,
          prefixIcon: const Icon(
            Icons.search,
            size: 20,
            color: AppColors.textSecondary,
          ),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    controller.clear();
                    onChanged();
                  },
                  icon: const Icon(Icons.close, size: 18),
                ),
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
          ),
        ),
      ),
    );
  }
}

class _CurrentLocationRow extends StatelessWidget {
  const _CurrentLocationRow({required this.locating, required this.onUse});

  final bool locating;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryLight,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onUse,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              const Icon(Icons.my_location, size: 18, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  locating ? 'Finding you…' : 'Use my current location',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (locating)
                const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                const Text(
                  'Use',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AreaRow extends StatelessWidget {
  const _AreaRow({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primaryLight : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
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
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                height: 20,
                width: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 6 : 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmLocationSheet extends StatelessWidget {
  const _ConfirmLocationSheet({required this.location});

  final ShopLocation location;

  @override
  Widget build(BuildContext context) {
    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Confirm your location',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.of(context).pop(),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFF4F4F4),
                ),
                icon: const Icon(Icons.close, size: 18),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        location.label,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${location.area.marketsLabel} · delivery in about '
                        '2 hrs',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'You’ll get goods from markets in ${location.area.name}. You can '
            'switch location anytime from Home or Saved.',
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          PrimaryButton(
            label: 'Confirm location',
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Choose another',
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
