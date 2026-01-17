import 'package:component_library/component_library.dart';
import 'package:flutter/material.dart';
import 'package:reels/ui/screens/show_list/components/chip.dart';

class HorizontalChipList extends StatefulWidget {
  final void Function(String) onClick;
  final List<String> chipList;

  const HorizontalChipList({
    super.key,
    required this.onClick,
    required this.chipList,
  });

  @override
  State<HorizontalChipList> createState() => _HorizontalChipListState();
}

class _HorizontalChipListState extends State<HorizontalChipList> {
  List<String> availableChip = [];
  String currentChip = 'All';

  @override
  void initState() {
    super.initState();
    List<String> listOfChips = ['All'] + widget.chipList;
    setState(() {
      availableChip = listOfChips;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(left: AppSpacing.m, top: AppSpacing.s, bottom: AppSpacing.s),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: availableChip
              .map<Widget>((chip) => Row(
                    children: [
                      GenericChip(
                        name: chip,
                        onClick: (String chipClicked) {
                          debugPrint('Chip clicked: $chipClicked');
                          setState(() {
                            currentChip = chipClicked;
                          });
                          widget.onClick(chipClicked);
                        },
                        isSelected: chip == currentChip,
                      ),
                      SizedBox(width: AppSpacing.xs), // Add space between chips
                    ],
                  ))
              .toList(),
        ),
      ),
    );
  }
}
