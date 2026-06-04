import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import '../../core/config/app_config.dart';
import '../../shared/theme/app_theme.dart';


class AppAutocompleteField extends StatefulWidget {
  final List<LookupItem> items;
  final String label;
  final String hintText;
  final IconData? prefixIcon;
  final ValueChanged<int> onIdSelected;
  final VoidCallback? onSelectionCleared;
  final TextEditingController? controller;
  final LookupItem? initialValue;

  const AppAutocompleteField({
    super.key,
    required this.items,
    required this.label,
    required this.hintText,
    required this.onIdSelected,
    this.prefixIcon,
    this.onSelectionCleared,
    this.controller,
    this.initialValue,
  });

  @override
  State<AppAutocompleteField> createState() => _AppAutocompleteFieldState();
}

class _AppAutocompleteFieldState extends State<AppAutocompleteField> {
  late final TextEditingController _controller;
  bool _ownsController = false;
  bool _validSelectionMade = false;

  @override
  void initState() {
    super.initState();

    if (widget.controller == null) {
      _controller = TextEditingController();
      _ownsController = true;
    } else {
      _controller = widget.controller!;
    }

    if (widget.initialValue != null) {
      _controller.text = widget.initialValue!.name;
      _validSelectionMade = true;
    }

    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (_validSelectionMade) {
      final exactMatch = widget.items.any(
            (item) => item.name == _controller.text,
      );

      if (!exactMatch) {
        _validSelectionMade = false;
        widget.onSelectionCleared?.call();
      }
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  List<LookupItem> _getSuggestions(String query) {
    if (query.trim().isEmpty) return widget.items;

    final lowerQuery = query.toLowerCase().trim();
    return widget.items
        .where((item) => item.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            fontFamily: 'Almarai',
          ),
        ),
        const SizedBox(height: 8),
        TypeAheadField<LookupItem>(
          controller: _controller,
          suggestionsCallback: (query) async {
            await Future.delayed(const Duration(milliseconds: 200));
            return _getSuggestions(query);
          },
          itemBuilder: (context, LookupItem item) {
            final isMatch = _controller.text.isNotEmpty &&
                item.name.toLowerCase().contains(
                  _controller.text.toLowerCase(),
                );

            return Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: AppColors.goldAccent.withValues(alpha: 0.1),
                  ),
                ),
              ),
              child: ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                leading: CircleAvatar(
                  radius: 14,
                  backgroundColor: AppColors.goldAccent.withValues(alpha: 0.15),
                  child: Text(
                    item.name.isNotEmpty ? item.name[0].toUpperCase() : '?',
                    style: const TextStyle(
                      color: AppColors.goldAccent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: _buildHighlightedText(item.name, _controller.text),
                trailing: isMatch
                    ? const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.goldAccent,
                  size: 16,
                )
                    : null,
              ),
            );
          },
          onSelected: (LookupItem selectedItem) {
            _controller.text = selectedItem.name;
            _validSelectionMade = true;
            widget.onIdSelected(selectedItem.id);
            FocusScope.of(context).unfocus();
          },
          decorationBuilder: (context, child) {
            return Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.burgundyMid,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.goldAccent.withValues(alpha: 0.3),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: child,
                ),
              ),
            );
          },
          builder: (context, controller, focusNode) {
            return TextField(
              controller: controller,
              focusNode: focusNode,
              textDirection: TextDirection.rtl,
              style: const TextStyle(color: Colors.white, fontSize: 15),
              cursorColor: AppColors.goldAccent,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
                prefixIcon: widget.prefixIcon != null
                    ? Icon(
                  widget.prefixIcon,
                  color: AppColors.goldAccent,
                  size: 20,
                )
                    : null,
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: controller,
                  builder: (_, value, _) {
                    if (value.text.isEmpty) return const SizedBox.shrink();
                    return IconButton(
                      icon: const Icon(
                        Icons.close,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () {
                        controller.clear();
                        _validSelectionMade = false;
                        widget.onSelectionCleared?.call();
                      },
                    );
                  },
                ),
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.goldAccent,
                    width: 1,
                  ),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: AppColors.goldAccent,
                    width: 2,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 4,
                ),
              ),
            );
          },
          emptyBuilder: (context) => Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off,
                  color: AppColors.textMuted.withValues(alpha: 0.5),
                  size: 18,
                ),
                const SizedBox(width: 8),
                const Text(
                  "لا توجد نتائج مطابقة",
                  style: TextStyle(
                    color: AppColors.textMuted,
                    fontFamily: 'Almarai',
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          constraints: const BoxConstraints(maxHeight: 220),
          hideOnUnfocus: true,
          hideOnEmpty: false,
          hideOnLoading: false,
        ),
      ],
    );
  }

  Widget _buildHighlightedText(String fullText, String query) {
    if (query.isEmpty) {
      return Text(
        fullText,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Almarai',
          fontSize: 14,
        ),
      );
    }

    final lowerFull = fullText.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerFull.indexOf(lowerQuery);

    if (index == -1) {
      return Text(
        fullText,
        style: const TextStyle(
          color: Colors.white,
          fontFamily: 'Almarai',
          fontSize: 14,
        ),
      );
    }

    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'Almarai',
          fontSize: 14,
          color: Colors.white,
        ),
        children: [
          TextSpan(text: fullText.substring(0, index)),
          TextSpan(
            text: fullText.substring(index, index + query.length),
            style: const TextStyle(
              color: AppColors.goldAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: fullText.substring(index + query.length)),
        ],
      ),
    );
  }
}