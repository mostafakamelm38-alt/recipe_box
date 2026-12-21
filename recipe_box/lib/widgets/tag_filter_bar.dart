import 'package:flutter/material.dart';

/// The horizontal row of filter chips above the Home list.
/// The first chip ("All") clears the filter, every other chip is one tag.
class TagFilterBar extends StatelessWidget {
  const TagFilterBar({
    super.key,
    required this.tags,
    required this.selectedTag,
    required this.onSelected,
  });

  final List<String> tags;
  final String? selectedTag;

  /// Called with the tag name, or with null for "All".
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('All'),
              selected: selectedTag == null,
              onSelected: (bool _) => onSelected(null),
            ),
          ),
          for (final String tag in tags)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(tag),
                selected: selectedTag == tag,
                onSelected: (bool selected) =>
                    onSelected(selected ? tag : null),
              ),
            ),
        ],
      ),
    );
  }
}
