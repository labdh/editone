import 'package:core/models/layout.dart';
import 'package:flutter/cupertino.dart';

abstract class BaseHomeScreenModule extends StatefulWidget {
  final LayoutSubSection layoutSubSection;
  final int? index;

  const BaseHomeScreenModule({super.key, required this.layoutSubSection, this.index});
}
