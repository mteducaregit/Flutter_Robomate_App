import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/chapters/bloc/chapters_test_bloc.dart';
import 'package:robomate/klt/chapters/widgets/chapters_empty.dart';
import 'package:robomate/klt/chapters/widgets/chapters_has_data.dart';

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

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChaptersTestBloc, ChaptersTestState>(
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
            )
          : KChaptersEmptyScreen(
              title: state.title, subTitle: state.subTitle, color: state.color);
    });
  }
}
