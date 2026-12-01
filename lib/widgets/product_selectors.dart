import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../models/product_model.dart';

class ColorSwatchSelector extends StatelessWidget {
  final List<ProductColor> colors;
  final String selectedColor;
  final ValueChanged<String> onSelect;

  const ColorSwatchSelector({
    super.key,
    required this.colors,
    required this.selectedColor,
    required this.onSelect,
  });

  Color _parseHex(String hex) {
    try {
      final clean = hex.replaceFirst('#', '');
      if (clean.length == 6) {
        return Color(int.parse('FF$clean', radix: 16));
      }
    } catch (_) {}
    return AuraColors.primary;
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 8,
      children: colors.map((c) {
        final isSelected = c.name == selectedColor;
        return GestureDetector(
          onTap: () => onSelect(c.name),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? AuraColors.primaryLight : AuraColors.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isSelected ? AuraColors.primary : AuraColors.border,
                width: isSelected ? 1.5 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _parseHex(c.hex),
                    shape: BoxShape.circle,
                    border: Border.all(color: AuraColors.border),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  c.name,
                  style: AuraTheme.sans(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? AuraColors.primary : AuraColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class SizeSelector extends StatelessWidget {
  final List<String> sizes;
  final String selectedSize;
  final ValueChanged<String> onSelect;

  const SizeSelector({
    super.key,
    required this.sizes,
    required this.selectedSize,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: sizes.map((size) {
        final isSelected = size == selectedSize;
        return GestureDetector(
          onTap: () => onSelect(size),
          child: Container(
            constraints: const BoxConstraints(minWidth: 48),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? AuraColors.primary : AuraColors.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected ? AuraColors.primary : AuraColors.border,
              ),
            ),
            child: Text(
              size,
              style: AuraTheme.sans(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AuraColors.textPrimary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class AccordionItem extends StatefulWidget {
  final String title;
  final Widget child;
  final bool initiallyExpanded;

  const AccordionItem({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
  });

  @override
  State<AccordionItem> createState() => _AccordionItemState();
}

class _AccordionItemState extends State<AccordionItem> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AuraColors.border)),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: AuraTheme.sans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AuraColors.textPrimary,
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AuraColors.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Align(
                alignment: Alignment.centerLeft,
                child: widget.child,
              ),
            ),
        ],
      ),
    );
  }
}
