import 'package:analytics/analytics.dart';
import 'package:collection/collection.dart';
import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';

class DashDropDown extends StatefulWidget {
  final List<DashDropDownItem> items;
  final String? value;
  final ValueChanged<String?>? onChanged;
  final String? hint;
  final double height;
  final double? menuMaxHeight;
  final BorderRadius? borderRadius;
  final Color? borderColor;
  final String? listTitle;
  final Color? focusedBorderColor;
  final String? searchHint;
  final String? defaultValue;
  final TextStyle? textStyle; // Added TextStyle property

  const DashDropDown({
    super.key,
    required this.items,
    this.height = 52,
    this.value,
    required this.onChanged,
    this.hint,
    this.borderRadius,
    this.borderColor,
    this.focusedBorderColor,
    this.listTitle,
    this.searchHint,
    this.defaultValue,
    this.menuMaxHeight,
    this.textStyle, // Added TextStyle property
  });

  @override
  DashDropDownState createState() => DashDropDownState();
}

class DashDropDownState extends State<DashDropDown> {
  bool isFocused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      onFocusChange: (value) {
        setState(() {
          isFocused = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
        height: widget.height,
        decoration: BoxDecoration(
          borderRadius: widget.borderRadius,
          border: Border.all(
            width: 1,
            color: isFocused ? widget.focusedBorderColor ?? Colors.white : widget.borderColor ?? Colors.grey,
          ),
        ),
        child: DashTouchable(
          onTap: () {
            showDashBottomSheet(
              context: context,
              child: DropDownItemList(
                listTitle: widget.listTitle,
                items: widget.items,
                maxHeight: widget.menuMaxHeight,
                searchHint: widget.searchHint,
                defaultValue: widget.defaultValue,
                onChanged: widget.onChanged,
                textStyle: widget.textStyle, // Pass TextStyle property
              ),
            );
          },
          name: AnalyticsEvent.dashDropDown,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: widget.value != null
                    ? Text(
                        widget.items.firstWhereOrNull((element) => element.value == widget.value)?.name ??
                            widget.hint ??
                            '',
                        style: widget.textStyle, // Apply TextStyle
                      )
                    : widget.hint != null
                        ? Text(
                            widget.hint!,
                            style: widget.textStyle, // Apply TextStyle
                          )
                        : Container(),
              ),
              const Icon(Icons.keyboard_arrow_down_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class DropDownItemList extends StatefulWidget {
  final List<DashDropDownItem> items;
  final double? maxHeight;
  final String? listTitle;
  final String? searchHint;
  final String? defaultValue;
  final ValueChanged<String?>? onChanged;
  final TextStyle? textStyle; // Added TextStyle property

  const DropDownItemList({
    super.key,
    required this.items,
    this.maxHeight,
    this.searchHint,
    this.listTitle,
    this.defaultValue,
    this.onChanged,
    this.textStyle, // Added TextStyle property
  });

  @override
  DropDownItemListState createState() => DropDownItemListState();
}

class DropDownItemListState extends State<DropDownItemList> {
  late TextEditingController searchController;
  List<DashDropDownItem> filteredItems = [];

  @override
  void initState() {
    super.initState();
    searchController = TextEditingController();
    searchController.addListener(_onSearchChanged);
    filteredItems = widget.items;
    if (widget.defaultValue != null) {
      searchController.text = widget.defaultValue.toString();
    }
  }

  void _onSearchChanged() {
    final query = searchController.text.toLowerCase();
    setState(() {
      filteredItems = widget.items.where((item) => item.name.toString().toLowerCase().contains(query)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: widget.maxHeight ?? MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (widget.listTitle != null)
            Column(
              children: [
                Text(
                  widget.listTitle!,
                ),
                const SizedBox(
                  height: AppSpacing.s,
                ),
              ],
            ),
          if (widget.searchHint != null)
            Column(
              children: [
                TextField(
                  autofocus: true,
                  controller: searchController,
                  decoration: InputDecoration(
                    fillColor: Colors.transparent,
                    hintText: widget.searchHint,
                  ),
                ),
                const SizedBox(
                  height: AppSpacing.s,
                ),
              ],
            ),
          Expanded(
            child: ListView(
              children: filteredItems.map((item) {
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.only(left: 0.0, right: 0.0),
                  title: Text(
                    item.name,
                    style: widget.textStyle, // Apply TextStyle
                  ),
                  onTap: () {
                    //context.router.pop();
                    widget.onChanged?.call(item.value);
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}

class DashDropDownItem {
  final String name;
  final String value;

  DashDropDownItem({
    required this.name,
    required this.value,
  });
}
