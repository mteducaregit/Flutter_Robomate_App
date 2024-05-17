import 'package:flutter/cupertino.dart';

class KTAnswersOutputScreen extends StatefulWidget {
  const KTAnswersOutputScreen({super.key});

  @override
  State<StatefulWidget> createState() => KTAnswersOutputScreenState();
}

class KTAnswersOutputScreenState extends State<KTAnswersOutputScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      child: const Text('Answers Output Screen'),
    );
  }
}
