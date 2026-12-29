import 'package:flutter/material.dart';
import 'package:flutter_application_1/widgets/home/home_theme.dart';

/// Two white pill dropdowns: "All Brands" and "Relevance" (with orange star).
class FilterDropdownRow extends StatelessWidget {
  final String selectedBrand;
  final List<String> brandOptions;
  final ValueChanged<String> onBrandChanged;
  final String selectedSort;
  final List<String> sortOptions;
  final ValueChanged<String> onSortChanged;

  const FilterDropdownRow({
    super.key,
    required this.selectedBrand,
    required this.brandOptions,
    required this.onBrandChanged,
    required this.selectedSort,
    required this.sortOptions,
    required this.onSortChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: _PillDropdown(
              value: selectedBrand,
              options: brandOptions,
              icon: Icons.tune_rounded,
              iconColor: HomeDesignTokens.darkText,
              onChanged: onBrandChanged,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _PillDropdown(
              value: selectedSort,
              options: sortOptions,
              icon: Icons.star_rounded,
              iconColor: HomeDesignTokens.starOrange,
              onChanged: onSortChanged,
            ),
          ),
        ],
      ),
    );
  }
}

class _PillDropdown extends StatelessWidget {
  final String value;
  final List<String> options;
  final IconData icon;
  final Color iconColor;
  final ValueChanged<String> onChanged;

  const _PillDropdown({
    required this.value,
    required this.options,
    required this.icon,
    required this.iconColor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAE6F2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A101828),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: options.contains(value) ? value : options.first,
          isExpanded: true,
          icon: const Icon(
            Icons.arrow_drop_down_rounded,
            size: 19,
            color: HomeDesignTokens.darkText,
          ),
          style: HomeDesignTokens.poppins(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: HomeDesignTokens.darkText,
          ),
          items: [
            for (final o in options)
              DropdownMenuItem<String>(
                value: o,
                child: Row(
                  children: [
                    Icon(icon, size: 14, color: iconColor),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        o,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}
