import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/timer/timer_bloc.dart';

import '../../../util/time_display_converter.dart';

class TimerScreen extends StatefulWidget {
  final int minute;
  final VoidCallback onEnd;

  const TimerScreen({super.key, required this.onEnd, required this.minute});

  @override
  State<StatefulWidget> createState() => TimerScreenState();
}

class TimerScreenState extends State<TimerScreen> {
  @override
  void initState() {
    BlocProvider.of<TimerBloc>(context).add(
      StartTimerEvent(minute: widget.minute),
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerBloc, TimerState>(
      builder: (context, state) {
        return SizedBox(
          width: 40,
          height: 40,
            child: _body(state: state),
        );
      },
    );
  }

  Widget _body({required TimerState state}) {
    switch (state) {
      case TimerInitial():
        final durationSecond = widget.minute * 60;
        final displayTime = formatTime(seconds: durationSecond);
        return _item(filled: 100, all: 100, text: displayTime);
      case TimerRunning():
        final displayTime = formatTime(seconds: state.remainingSeconds);
        final durationSecond = widget.minute * 60;
        return _item(
            filled: state.remainingSeconds.toDouble(),
            all: durationSecond.toDouble(),
            text: displayTime);
      case TimerEnd():
        widget.onEnd();
        final displayTime = formatTime(seconds: 0);
        return _item(filled: 0, all: 0, text: displayTime);
    }
  }

  Widget _item(
      {required double filled, required double all, required String text}) {
    return Center(
        child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            value: all == 0 ? 0 : filled / all,
            strokeWidth: 4,
            color: Colors.green,
            backgroundColor: Colors.grey.withOpacity(0.7),
          ),
        ),
        Text(
          text,
          style: const PoppinsTextStyle.bold(color: Colors.white).size12(),
        )
      ],
    ));
  }
}
