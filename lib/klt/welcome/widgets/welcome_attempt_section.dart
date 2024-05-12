import '../../../helpers/app_common.dart';

class WelcomeAttemptSection extends StatelessWidget {
  const WelcomeAttemptSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        buildAttemptsContainerItems(title: "Best", value: "N/A"),
        // check state.testDataList?.elementAt(1) == "null"? firstAttempt ?? "N/A"
        buildAttemptsContainerItems(title: "First", value: "N/A"),
        buildAttemptsContainerItems(title: "Last", value: "N/A")
      ],
    );
  }

  Widget buildAttemptsContainerItems({required String title, String? value}) {
    return Container(
      margin: const EdgeInsets.all(15.0),
      padding: const EdgeInsets.all(20.0),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: const PoppinsTextStyle.medium().size16()),
          Text(value ?? "N/A", style: const PoppinsTextStyle.medium().size16())
        ],
      ),
    );
  }
}
