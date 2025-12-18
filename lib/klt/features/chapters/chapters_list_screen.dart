import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:robomate/klt/features/answers/bloc/answer_bloc.dart';
import 'package:robomate/klt/features/answers/model/answer_model.dart';
import 'package:robomate/klt/features/chapters/widgets/chapters_empty.dart';
import 'package:robomate/klt/features/chapters/widgets/chapters_has_data.dart';
import 'package:robomate/klt/features/structure/bloc/structure_bloc.dart';
import 'package:robomate/klt/features/structure/event/structure_one_time_bloc.dart';
import 'package:robomate/klt/util/loading_dialog.dart';

import 'package:mtcomman/models/product_content_details_model.dart';
import '../upload/bloc/event/answer_upload_bloc.dart';
import '../upload/bloc/upload_bloc.dart';
import 'package:mtcomman/models/upload_model.dart';
import '../welcome/bloc/welcome_bloc.dart';
import 'package:mtcomman/models/welcome_model.dart';
import 'bloc/chapters_test_bloc.dart';
import 'event/chapters_one_time_bloc.dart';

class KTChaptersListScreen extends StatefulWidget {
  const KTChaptersListScreen({super.key});

  @override
  State<StatefulWidget> createState() => KChapterListScreenState();
}

class KChapterListScreenState extends State<KTChaptersListScreen> {
  @override
  void initState() {
    BlocProvider.of<KTChaptersBloc>(context).add(
      KTChaptersInitEvent(),
    );
    super.initState();
  }

  void _showSnackBar({required String message}) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    scaffoldMessenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _navigate(
      {required String route, required Map<String, dynamic>? arguments}) {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  void _passWelcome({required KTWelcomeModel data, required String color}) {
    BlocProvider.of<KTWelcomeBloc>(context).add(
      KTWelcomePassDataEvent(data: data, color: color),
    );
  }

  void _passStructure({required String color}) {
    BlocProvider.of<KTStructureBloc>(context).add(
      StructureLoadCodeEvent(
          color: color,
          oneTimeBloc: BlocProvider.of<StructureOneTimeBloc>(context)),
    );
  }

  void _passUpload({required KTAnswerUploadModel data}) {
    BlocProvider.of<KTAnswerUploadBloc>(context).add(
      KTAnswerUploadPassDataEvent(data: data , answerUpload: BlocProvider.of<AnswerUploadBloc>(context)),
    );
    BlocProvider.of<AnswerUploadBloc>(context).add(
      AnswerUploadPassDataEvent(data: data),
    );
  }

  void _passAnswers({required KTAnswerModel data}) {
    BlocProvider.of<KTAnswerBloc>(context).add(
      KTAnswerSetDataEvent(model: data),
    );
  }

  void _showLoadingDialog({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const PopScope(
                  canPop: false,
                  child: KTLoadingDialog(title: "Please wait..."),
                ))
        : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return

      BlocListener<ChaptersOneTimeBloc, ChaptersOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case ChapterOneTimeInitial():
            break;
          case ChapterOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case ChapterOneTimeDialog():
            _showLoadingDialog(shouldShow: state.shouldShow);
            break;
          case ChapterOneTimeSnackBar():
            _showSnackBar(message: state.message);
            break;
          case ChapterOneTimePassWelcome():
            _passWelcome(data: state.model, color: state.color);
            break;
          case ChapterOneTimePassUpload():
            _passUpload(data: state.model);
            break;
          case ChaptersOneTimePassAnswers():
            _passAnswers(data: state.model);
            break;
          case ChaptersOneTimeStructure():
            _passStructure(color: state.color);
            break;
        }
      },
      child: BlocBuilder<KTChaptersBloc, KTChaptersState>(
          builder: (BuildContext context, KTChaptersState state) {
        return switch (state.uiState) {
          ChaptersUiLoading() =>
            const Center(child: CircularProgressIndicator()),
          ChaptersUiEmpty() => KChaptersEmptyScreen(
              title: state.title,
              subTitle: state.subTitle,
              color: state.color,
              onSyncClick: () {
                BlocProvider.of<KTChaptersBloc>(context).add(
                  KTChaptersClickSyncEvent(
                      oneTimeBloc:
                          BlocProvider.of<ChaptersOneTimeBloc>(context)),
                );
              },
              onBackClick: () {
                Navigator.pop(context);
              },
            ),
          ChaptersUiHasData() => KChaptersHasData(
              tabs: state.tabs,
              title: state.title,
              subTitle: state.subTitle,
              color: state.color,
              modules: state.modules ?? [],
              lectures: state.lectures ?? [],
              chapters: state.chapters ?? [],
              hasUnlocked: state.hasEnabled,
              isValidCourse: state.isValidCourse,
              limit: state.limit,
              isSubjectivePaperUploadEnabled:
                  state.isSubjectivePaperUploadEnabled,
              onBackClick: () {
                // BlocProvider.of<SubjectDetailsBloc>(context).getChapterList();
                Navigator.pop(context);
              },
              onSyncClick: () {
                BlocProvider.of<KTChaptersBloc>(context).add(
                  KTChaptersClickSyncEvent(
                      oneTimeBloc:
                          BlocProvider.of<ChaptersOneTimeBloc>(context)),
                );
              },
              onClickFab: () {
                BlocProvider.of<KTChaptersBloc>(context).add(
                  KTChaptersClickFabEvent(
                      oneTimeBloc:
                          BlocProvider.of<ChaptersOneTimeBloc>(context)),
                );
              },
              onClickAttempt: (ProductContentDetailModel data) {
                AppLogger.debug(
                    tag: "k.product.code.c", message: data.productContentCode);

                BlocProvider.of<KTChaptersBloc>(context).add(
                  KTChaptersClickAttemptEvent(
                      oneTimeBloc: BlocProvider.of<ChaptersOneTimeBloc>(context),
                      data: data),
                );
              },
              onClickSolution: (ProductContentDetailModel data) {
                BlocProvider.of<KTChaptersBloc>(context).add(
                  KTChaptersClickSolutionEvent(
                      oneTimeBloc: BlocProvider.of<ChaptersOneTimeBloc>(context),
                      data: data),
                );
              },
            ),
        };
      }),
    );
  }
}
