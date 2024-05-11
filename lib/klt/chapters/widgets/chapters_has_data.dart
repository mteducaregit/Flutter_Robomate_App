import 'package:flutter/material.dart';
import 'package:robomate/klt/chapters/list/test_list.dart';
import 'package:robomate/klt/chapters/model/test_type.dart';

import '../../../models/product_content_details_model.dart';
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
        ),
        body: _tabBarView(
            tabs: tabs,
            modules: modules,
            lectures: lectures,
            chapters: chapters),
      ),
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
                ),
              TestType.lecture => KTestListInChaptersScreen(
                  data: lectures,
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  enabled: false,
                  isSubjectivePaperUploadEnabled:
                      isSubjectivePaperUploadEnabled,
                ),
              TestType.chapter => KTestListInChaptersScreen(
                  data: chapters,
                  hasUnlocked: hasUnlocked,
                  isValidCourse: isValidCourse,
                  limit: limit,
                  enabled: false,
                  isSubjectivePaperUploadEnabled:
                      isSubjectivePaperUploadEnabled,
                ),
            })
        .toList();

    return TabBarView(
      children: views,
    );
  }
}
