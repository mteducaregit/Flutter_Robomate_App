import 'package:flutter/material.dart';
import 'package:robomate/helpers/app_common.dart';

import '../../../../models/product_content_details_model.dart';
import '../../../../theme/themes.dart';
import '../../../../ui/base/base_page.dart';
import '../list/test_list.dart';
import '../../../core/types/test_type.dart';
import 'chapters_has_data_top_app_bar.dart';

class KChaptersHasData extends BasePage {
  final String title;
  final String subTitle;
  final String color;
  final List<TestType> tabs;
  final List<ProductContentDetailModel> modules;
  final List<ProductContentDetailModel> lectures;
  final List<ProductContentDetailModel> chapters;
  final bool hasUnlocked;
  final bool isValidCourse;
  final String limit;
  final bool isSubjectivePaperUploadEnabled;
  final VoidCallback onSyncClick;
  final VoidCallback onBackClick;
  final VoidCallback onClickFab;
  final Function(ProductContentDetailModel data) onClickAttempt;
  final Function(ProductContentDetailModel data) onClickSolution;

  const KChaptersHasData({
    super.key,
    required this.tabs,
    required this.title,
    required this.subTitle,
    required this.color,
    required this.modules,
    required this.lectures,
    required this.chapters,
    required this.hasUnlocked,
    required this.isValidCourse,
    required this.limit,
    required this.isSubjectivePaperUploadEnabled,
    required this.onSyncClick,
    required this.onClickAttempt,
    required this.onClickSolution,
    required this.onBackClick,
    required this.onClickFab,
  });

  @override
  State<KChaptersHasData> createState() => _KChaptersHasDataState();
}

class _KChaptersHasDataState extends BaseState<KChaptersHasData> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: widget.tabs.length,
      child: Scaffold(
          appBar: context.deviceType()==ScreenType.mobile ? KChaptersHasDataTopAppBar(
            title: widget.title,
            subTitle: widget.subTitle,
            color: widget.color,
            tabs: widget.tabs,
            onBackClick: widget.onBackClick,
            onSyncClick: widget.onSyncClick,
          ) : null,
          body: _tabBarView(
              tabs: widget.tabs,
              modules: widget.modules,
              lectures: widget.lectures,
              chapters: widget.chapters),
          floatingActionButton: FloatingActionButton(
            onPressed: widget.onClickFab,
            backgroundColor: redDarkColor,
            shape: const CircleBorder(),
            child: Text(
              "BuyNow",
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size14(),
            ),
          )),
    );
  }

  Widget _tabBarView(
      {required List<TestType> tabs,
      required List<ProductContentDetailModel> modules,
      required List<ProductContentDetailModel> lectures,
      required List<ProductContentDetailModel> chapters}) {
    List<Widget> views = tabs
        .map((e) => switch (e) {
              TestType.module => KTestListInChaptersScreen(
                  data: modules,
                  hasUnlocked: widget.hasUnlocked,
                  isValidCourse: widget.isValidCourse,
                  limit: widget.limit,
                  enabled: true,
                  isSubjectivePaperUploadEnabled:
                      widget.isSubjectivePaperUploadEnabled,
                  onClickAttempt: widget.onClickAttempt,
                  onClickSolution: widget.onClickSolution,
                ),
              TestType.lecture => KTestListInChaptersScreen(
                  data: lectures,
                  hasUnlocked: widget.hasUnlocked,
                  isValidCourse: widget.isValidCourse,
                  limit: widget.limit,
                  enabled: false,
                  isSubjectivePaperUploadEnabled:
                      widget.isSubjectivePaperUploadEnabled,
                  onClickAttempt: widget.onClickAttempt,
                  onClickSolution: widget.onClickSolution,
                ),
              TestType.chapter => KTestListInChaptersScreen(
                  data: chapters,
                  hasUnlocked: widget.hasUnlocked,
                  isValidCourse: widget.isValidCourse,
                  limit: widget.limit,
                  enabled: false,
                  isSubjectivePaperUploadEnabled:
                      widget.isSubjectivePaperUploadEnabled,
                  onClickAttempt: widget.onClickAttempt,
                  onClickSolution: widget.onClickSolution,
                ),
            })
        .toList();

    return TabBarView(

      children: views,
    );
  }
}
