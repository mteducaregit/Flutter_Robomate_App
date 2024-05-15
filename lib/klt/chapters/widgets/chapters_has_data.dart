import 'package:flutter/material.dart';
import 'package:robomate/klt/chapters/list/test_list.dart';
import 'package:robomate/klt/chapters/model/test_type.dart';

import '../../../models/product_content_details_model.dart';
import '../../../theme/themes.dart';
import 'chapters_has_data_top_app_bar.dart';

class KChaptersHasData extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
          appBar: KChaptersHasDataTopAppBar(
            title: title,
            subTitle: subTitle,
            color: color,
            tabs: tabs,
            onBackClick: onBackClick,
            onSyncClick: onSyncClick,
          ),
          body: _tabBarView(
              tabs: tabs,
              modules: modules,
              lectures: lectures,
              chapters: chapters),
          floatingActionButton: FloatingActionButton(
            onPressed: onClickFab,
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
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  enabled: true,
                  isSubjectivePaperUploadEnabled:
                      isSubjectivePaperUploadEnabled,
                  onClickAttempt: onClickAttempt,
                  onClickSolution: onClickSolution,
                ),
              TestType.lecture => KTestListInChaptersScreen(
                  data: lectures,
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  enabled: false,
                  isSubjectivePaperUploadEnabled:
                      isSubjectivePaperUploadEnabled,
                  onClickAttempt: onClickAttempt,
                  onClickSolution: onClickSolution,
                ),
              TestType.chapter => KTestListInChaptersScreen(
                  data: chapters,
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  enabled: false,
                  isSubjectivePaperUploadEnabled:
                      isSubjectivePaperUploadEnabled,
                  onClickAttempt: onClickAttempt,
                  onClickSolution: onClickSolution,
                ),
            })
        .toList();

    return TabBarView(
      children: views,
    );
  }
}
