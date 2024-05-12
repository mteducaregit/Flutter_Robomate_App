import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/chapters/bloc/chapters_test_bloc.dart';
import 'package:robomate/klt/chapters/widgets/chapters_empty.dart';
import 'package:robomate/klt/chapters/widgets/chapters_has_data.dart';
import 'package:robomate/klt/welcome/bloc/welcome_bloc.dart';
import 'package:robomate/klt/welcome/model/welcome_test.dart';

import '../../models/product_content_details_model.dart';
import 'event/chapters_one_time_bloc.dart';

class KChaptersListScreen extends StatefulWidget {
  const KChaptersListScreen({super.key});

  @override
  State<StatefulWidget> createState() => KChapterListScreenState();
}

class KChapterListScreenState extends State<KChaptersListScreen> {
  @override
  void initState() {
    BlocProvider.of<ChaptersTestBloc>(context).add(
      ChaptersTestInitEvent(),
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
      {required String route, required Map<String, String>? arguments}) {
    Navigator.of(context).pushNamed(route, arguments: arguments);
  }

  void _passWelcome({required WelcomeTestModel data}) {
    BlocProvider.of<KWelcomeBloc>(context).add(
      KWelcomePassDataEvent(data: data),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChaptersOneTimeBloc, ChaptersOneTimeState>(
      listener: (context, state) {
        switch (state) {
          case ChapterOneTimeInitial():
            break;
          case ChapterOneTimeNavigate():
            _navigate(route: state.route, arguments: state.arguments);
            break;
          case ChapterOneTimeDialog():
            _showSnackBar(message: "${state.shouldShow}");
            break;
          case ChapterOneTimeSnackBar():
            _showSnackBar(message: state.message);
            break;
          case ChapterOneTimePassWelcome():
            _passWelcome(data: state.model);
            break;
        }
      },
      child: BlocBuilder<ChaptersTestBloc, ChaptersTestState>(
          builder: (BuildContext context, ChaptersTestState state) {
        return state.tabs.isNotEmpty
            ? KChaptersHasData(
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
                onClickFab: () {
                  BlocProvider.of<ChaptersTestBloc>(context).add(
                    ChaptersClickFabEvent(
                        BlocProvider.of<ChaptersOneTimeBloc>(context)),
                  );
                },
                onClickAttempt: (ProductContentDetailModel data) {
                  BlocProvider.of<ChaptersTestBloc>(context).add(
                    ChaptersClickAttemptEvent(
                        oneTimeBloc:
                            BlocProvider.of<ChaptersOneTimeBloc>(context),
                        data: data),
                  );
                },
              )
            : KChaptersEmptyScreen(
                title: state.title,
                subTitle: state.subTitle,
                color: state.color);
      }),
    );
  }
}
