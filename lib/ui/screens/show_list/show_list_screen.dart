import 'package:component_library/component_library.dart';
import 'package:core/models/base_enum.dart';
import 'package:core/models/show.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:reels/models/enums/positions.dart';
import 'package:reels/ui/base/base_page.dart';
import 'package:reels/ui/screens/show_list/bloc/show_list_bloc.dart';
import 'package:reels/ui/screens/show_list/components/horizontal_chip_list.dart';
import 'package:reels/ui/screens/show_list/components/horizontal_show_list.dart';

class ShowListScreen extends BasePage {
  final String classifiers;
  final String title;
  final Position source;

  const ShowListScreen({
    super.key,
    required this.classifiers,
    required this.title,
    required this.source,
  });

  @override
  State<ShowListScreen> createState() => _ShowListScreenState();
}

class _ShowListScreenState extends BaseState<ShowListScreen> with BasicPage {
  TextEditingController _controller = TextEditingController();
  String currentGenre = 'All';
  bool isEmpty = true;
  List<Show> shows = [];
  List<Show> filteredShow = [];

  @override
  BaseEnum screenName() => Position.showListScreen;

  @override
  Widget pageBody() {
    return BlocProvider(
      create: (context) => ShowListBloc()..add(ShowListFetch(widget.classifiers)),
      child: Scaffold(
          backgroundColor: AppColor.black1,
          appBar: AppBar(
            elevation: 0,
            backgroundColor: AppColor.black1,
            surfaceTintColor: AppColor.black1,
            titleSpacing: AppSpacing.m,
            leadingWidth: 40,
            leading: DashBackButton(
              padding: EdgeInsets.only(
                left: AppSpacing.m,
                right: AppSpacing.s,
              ),
              onTap: () {
                context.pop();
              },
            ),
            title: Container(
              decoration: BoxDecoration(
                color: AppColor.black2,
                borderRadius: BorderRadius.circular(AppBorder.m),
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                    child: Icon(Icons.search, color: AppColor.gray2),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      onChanged: (value) {
                        if (value.isEmpty && !isEmpty) {
                          setState(() {
                            isEmpty = true;
                          });
                        } else if (value.isNotEmpty && isEmpty) {
                          setState(() {
                            isEmpty = false;
                          });
                        }
                        setShows();
                      },
                      style: TextStyle(color: AppColor.gray2),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search for "Billionaire Story"',
                        hintStyle: TextStyle(color: AppColor.gray1),
                      ),
                    ),
                  ),
                  if (!isEmpty)
                    IconButton(
                      onPressed: () {
                        setState(() {
                          isEmpty = true;
                          _controller.clear();
                          setShows();
                        });
                      },
                      icon: Icon(
                        Icons.cancel,
                        color: AppColor.gray2,
                      ),
                    ),
                ],
              ),
            ),
          ),
          body: BlocConsumer<ShowListBloc, ShowListState>(
            listener: (BuildContext context, ShowListState state) {
              if (state is ShowListLoaded) {
                shows = state.shows;
                setShows();
              }
            },
            builder: (context, state) {
              if (state is ShowListLoading || state is ShowListInitial) {
                return Center(child: CircularProgressIndicator());
              }
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HorizontalChipList(
                      onClick: (String newGenre) {
                        setState(() {
                          currentGenre = newGenre.trim();
                        });
                        setShows();
                      },
                      chipList: shows
                          .map((e) => e.genres)
                          .expand((element) => element)
                          .where((genre) => genre.isNotEmpty)
                          .map((e) => e.trim())
                          .toSet()
                          .toList(),
                    ),
                    Container(
                      padding: EdgeInsets.only(left: AppSpacing.m,right: AppSpacing.m, top: AppSpacing.s),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.title,
                        style: AppText.heading2,
                      ),
                    ),
                    HorizontalShowList(
                      shows: filteredShow,
                      source: widget.source,
                      replaceRoutes: true,
                      isBlockbusterModule: false,
                    ),
                  ],
                ),
              );
            },
          )),
    );
  }

  void setShows() {
    if (currentGenre == 'All') {
      filteredShow =
          shows.where((element) => element.name.toLowerCase().contains(_controller.text.trim().toLowerCase())).toList();
    } else {
      filteredShow = shows
          .where((element) =>
              element.genres.map((genere) => genere.trim()).contains(currentGenre) &&
              element.name.toLowerCase().contains(_controller.text.toLowerCase()))
          .toList();
    }
    setState(() {});
  }
}
