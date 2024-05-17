import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/summary/widgets/pie_chart.dart';
import 'package:robomate/klt/features/summary/widgets/summary_button.dart';
import 'package:robomate/klt/features/summary/widgets/summary_header.dart';
import 'package:robomate/klt/features/summary/widgets/summary_result.dart';

import 'bloc/summary_bloc.dart';

class KTSummaryScreen extends StatefulWidget {
  const KTSummaryScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTSummaryScreenState();
}

class KTSummaryScreenState extends State<KTSummaryScreen> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<KTSummaryBloc, KTSummaryState>(
      builder: (context, state) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(children: [
            const SummaryHeader(username: 'Kyaw Linn Thant'),
            const PieChartSection(answers: 2, questions: 5),
            const SummaryResultSection(),
            SummaryButtonSection(
                onCancel: () {},
                onView: () {}
            )
          ]),
        );
      },
    );
  }
}
