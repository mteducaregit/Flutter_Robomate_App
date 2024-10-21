import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/klt/features/questions/timer/timer_cubit.dart';

import '../../../util/time_display_converter.dart';

class TimerScreen extends StatelessWidget {
  final VoidCallback onEnd;

  const TimerScreen({super.key, required this.onEnd});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimerCubit, TimerCubicState>(
      builder: (context, state) {
        return SizedBox(
          width: 40,
          height: 40,
          child: _body(
              totalSecond: state.totalSecond,
              countDownSecond: state.countDownSecond),
        );
      },
    );
  }

  Widget _body({required int totalSecond, required int countDownSecond}) {
    String displayTime = formatTime(seconds: countDownSecond);
    return _item(
        progress: countDownSecond.toDouble(),
        all: totalSecond.toDouble(),
        text: displayTime);
  }

  Widget _item(
      {required double progress, required double all, required String text}) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              value: all == 0 ? 0 : progress / all,
              strokeWidth: 4,
              color: Colors.green,
              backgroundColor: Colors.grey.withOpacity(0.7),
            ),
          ),
          Center(
            child: FittedBox(
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
