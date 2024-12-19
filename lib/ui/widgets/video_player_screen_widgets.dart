import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/widgets/gamification_view.dart';
import 'package:robomate/utils/session_manager.dart';

class VideoPlayerScreenWidgets {
  final BuildContext context;
  final HomeBloc homeBloc;
  final bool isConnectionAvailable;

  VideoPlayerScreenWidgets(
    this.context,
    this.homeBloc,
    this.isConnectionAvailable,
  );

  AppBar buildAppBar(Map? arg) {
    return AppBar(
      shadowColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      elevation: 0,
      flexibleSpace: Image.asset(
        "assets/images/subject_bg.png",
        fit: BoxFit.cover,
      ),
      backgroundColor: HexColor.fromHex(
          SessionManager.instance.selectedSubject?.subjectColor ?? ""),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("${SessionManager.instance.selectedSubject?.subjectDisplayName}",
              style:
                  const TextStyle(fontFamily: "OpenSans", color: Colors.white)
                      .size16()),
          Text("${(arg?["chapterModuleDisplayName"] as String?)}",
              style:
                  const TextStyle(fontFamily: "OpenSans", color: Colors.white)
                      .size16()),
        ],
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          Navigator.pop(context);
        },
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              handleGamification();
            },
            child: Image.asset(
              "assets/images/coinbag.png",
              height: 35,
              width: 35,
            ),
          ),
        ),
        Stack(
          children: [
            IconButton(
              onPressed: () {
                handleSyncActionBar();
              },
              icon: const Text(
                "S",
                style: TextStyle(
                  fontFamily: 'Robo',
                  fontSize: 25,
                  color: Colors.white,
                ),
              ),
            ),
            if (homeBloc.state.syncCountIsVisible)
              Positioned(
                top: 0,
                right: 15,
                child: Container(
                  // color: Colors.green,
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                      color: Colors.green,
                      border: Border.all(
                        color: Colors.green,
                      ),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(20))),
                  child: Center(
                    child: Text(
                      homeBloc.state.syncCountValue ?? "",
                      style: const PoppinsTextStyle.medium(color: Colors.white)
                          .size12(),
                    ),
                  ),
                ),
              )
          ],
        )
      ],
    );
  }

  handleGamification() {
    AppLogger.log("handleGamification");
    showDialog(
        context: context,
        builder: (context) {
          return const PopScope(
              canPop: true, child: AlertDialog(content: GamificationScreen()));
        }).then((value) {});
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      homeBloc.handleSyncActionBar().then((value) {
        hideLoader(context);
        if (value) {
          goToSynchronizePage();
        }
      });
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  void goToSynchronizePage() {
    Navigator.of(context).pushNamed(Routes.synchronizeScreen);
  }
}
