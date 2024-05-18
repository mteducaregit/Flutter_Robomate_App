import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/klt/features/summary/widgets/radical_progress.dart';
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
        final Color color = Colors.green;

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(children: [
            const SummaryHeader(username: 'Kyaw Linn Thant'),
            RadicalProgress(
              answers: 2,
              questions: 5,
              color: color,
            ),
            const SummaryResultSection(),
            SummaryButtonSection(
              onCancel: () {},
              onView: () {},
              color: color,
            )
          ]),
        );
      },
    );
  }
}
