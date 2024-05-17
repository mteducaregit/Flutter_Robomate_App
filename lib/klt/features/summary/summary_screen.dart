import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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
        return Container(
          alignment: Alignment.center,
          child: Center(
            child: Text(state.data.testDisplayName),
          ),
        );
      },
    );
  }
}
