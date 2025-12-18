import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/structure/bloc/structure_bloc.dart';
import 'package:robomate/klt/features/structure/event/structure_one_time_bloc.dart';
import 'package:robomate/klt/features/structure/widgets/structure_body.dart';
import 'package:robomate/klt/features/structure/widgets/structure_empty.dart';
import 'package:mtcomman/dialog/rate_dialog.dart';

import 'package:mtcomman/models/product_content_details_model.dart';
import '../../util/confirm_dialog.dart';
import '../answers/bloc/answer_bloc.dart';
import '../answers/model/answer_model.dart';
import '../upload/bloc/event/answer_upload_bloc.dart';
import '../upload/bloc/upload_bloc.dart';
import 'package:mtcomman/models/upload_model.dart';
import '../welcome/bloc/welcome_bloc.dart';
import 'package:mtcomman/models/welcome_model.dart';

class KTStructureScreen extends StatefulWidget {
  const KTStructureScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTStructureScreenState();
}

class KTStructureScreenState extends State<KTStructureScreen> {
  @override
  void initState() {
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
    Navigator.of(context).pushReplacementNamed(route, arguments: arguments);
  }

  void _passWelcome({required KTWelcomeModel data, required String color}) {
    BlocProvider.of<KTWelcomeBloc>(context).add(
      KTWelcomePassDataEvent(data: data, color: color),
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

  void _showDownloadDialog({required bool shouldShow}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTConfirmDialog(
                    title: "Download Confirmation",
                    description:
                        'Do you want to save this video locally for offline viewing? \n '
                        'Use of WiFi connection for video download is recommended',
                    onCancel: () {
                      Navigator.of(context).pop();
                    },
                    onConfirm: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ))
        : Navigator.of(context).pop();
  }

  void _showRatingDialog(
      {required bool shouldShow, required RateIconSelection selectedType}) {
    shouldShow
        ? showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => PopScope(
                  canPop: false,
                  child: KTRateDialog(
                    title: 'Rate this lecture by selecting an emotion',
                    onRateLaterClick: () {
                      Navigator.of(context).pop();
                    },
                    onIconClick: (RateIconSelection select) {
                      BlocProvider.of<KTStructureBloc>(context).add(
                        StructureRateEvent(rate: select),
                      );
                      Navigator.of(context).pop();
                    },
                    checkedType: selectedType,
                  ),
                ))
        : Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<StructureOneTimeBloc, StructureOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case StructureOneTimeInitial():
            break;
          case StructureOneTimePassAnswers():
            _passAnswers(data: state.model);
            break;
          case StructureOneTimePassUpload():
            _passUpload(data: state.model);
            break;
          case StructureOneTimePassWelcome():
            _passWelcome(data: state.model, color: state.color);
            break;
          case StructureOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case StructureOneTimeSnackBar():
            _showSnackBar(message: state.message);
            break;
          case StructureOneTimeDownloadDialog():
            _showDownloadDialog(shouldShow: state.shouldShow);
            break;
          case StructureOneTimeRateDialog():
            _showRatingDialog(
              shouldShow: state.shouldShow,
              selectedType: state.rate,
            );
            break;
        }
      },
      child: BlocBuilder<KTStructureBloc, KTStructureState>(
          builder: (BuildContext context, KTStructureState state) {
        return switch (state.state) {
          StructureLoading() =>
            const Center(child: CircularProgressIndicator()),
          StructureHasData() => StructureBody(
              data: (state.state as StructureHasData).products,
              title: (state.state as StructureHasData).moduleName,
              size: (state.state as StructureHasData).size,
              duration: (state.state as StructureHasData).duration,
              view: (state.state as StructureHasData).viewCount.toString(),
              limit: (state.state as StructureHasData).limit,
              enabled: (state.state as StructureHasData).enabled,
              hasUnlocked: (state.state as StructureHasData).hasUnlocked,
              isValidCourse: (state.state as StructureHasData).isValidCourse,
              isSubjectivePaperUploadEnabled: (state.state as StructureHasData)
                  .isSubjectivePaperUploadEnabled,
              onSave: () {
                BlocProvider.of<KTStructureBloc>(context).add(
                  StructureClickSaveEvent(
                    oneTimeBloc: BlocProvider.of<StructureOneTimeBloc>(context),
                  ),
                );
              },
              onRate: () {
                BlocProvider.of<KTStructureBloc>(context).add(
                  StructureClickRateEvent(
                    oneTimeBloc: BlocProvider.of<StructureOneTimeBloc>(context),
                  ),
                );
              },
              onAttempt: (ProductContentDetailModel data) {
                BlocProvider.of<KTStructureBloc>(context).add(
                  StructureClickAttemptEvent(
                      oneTimeBloc:
                          BlocProvider.of<StructureOneTimeBloc>(context),
                      data: data),
                );
              },
              onSolution: (ProductContentDetailModel data) {
                BlocProvider.of<KTStructureBloc>(context).add(
                  StructureClickSolutionEvent(
                      oneTimeBloc:
                          BlocProvider.of<StructureOneTimeBloc>(context),
                      data: data),
                );
              },
              selectedRate: state.rateSelection,
            ),
          StructureEmpty() => const StructureEmptyScreen(
              isLocked: false,
            ),
          StructureLock() => StructureEmptyScreen(
              isLocked: true,
              title: (state.state as StructureLock).title,
              description: (state.state as StructureLock).description),
        };
      }),
    );
  }
}
