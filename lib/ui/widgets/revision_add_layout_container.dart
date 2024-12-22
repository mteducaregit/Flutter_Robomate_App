import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/subject_details/video_play_bloc.dart';
import '../../helpers/app_common.dart';
import '../../utils/session_manager.dart';

class RevisionAddLayoutContainer extends StatefulWidget {
  var isRemoveInRevision;
  RevisionAddLayoutContainer(this.isRemoveInRevision, {super.key});

  @override
  State<RevisionAddLayoutContainer> createState() =>
      _RevisionAddLayoutContainerState();
}

class _RevisionAddLayoutContainerState
    extends State<RevisionAddLayoutContainer> {
  late VideoPlayBloc bloc;
  var AVFileUrlOnline;

  late TextEditingController revisionNoteController;

  @override
  void initState() {
    revisionNoteController = TextEditingController();
    revisionNoteController.text =
        SessionManager.instance.selectedChapterModule?.moduleDisplayName ?? "";
    bloc = context.read<VideoPlayBloc>();
    AVFileUrlOnline = bloc.state.avFileUrlOnline;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: 10.h,
            child: Row(
              children: [
                const Text(
                  "ż",
                  style: TextStyle(fontFamily: "Robo", fontSize: 30),
                ),
                Text("Add to Revision List",
                    style: const PoppinsTextStyle.medium().size18())
              ],
            ),
          ),
          isLandscape
              ? Expanded(
                  child: TextFormField(
                      maxLines: null,
                      expands: true,
                      controller: revisionNoteController,
                      keyboardType: TextInputType.multiline,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        contentPadding: EdgeInsets.only(
                            left: 15, bottom: 11, top: 11, right: 15),
                      )),
                )
              : SizedBox(
                  height: 200,
                  child: TextFormField(
                    maxLines: 1,
                    expands: false,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      contentPadding: EdgeInsets.only(
                          left: 15, bottom: 11, top: 11, right: 15),
                    ),
                  ),
                ),
          SizedBox(
            height: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ButtonStyle(
                    shape: MaterialStateProperty.all(RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    )),
                  ),
                  child: const Text(
                    "Cancel",
                    style: TextStyle(color: Colors.green),
                  ),
                ),
                OutlinedButton(
                  onPressed: () {
                    bloc
                        .getCreatedThumbnailPath(revisionNoteController.text,
                            widget.isRemoveInRevision)
                        .then((value) {
                      Navigator.pop(context);
                    });
                  },
                  style: ButtonStyle(
                    backgroundColor:
                        MaterialStateProperty.all<Color>(Colors.green),
                    shape: MaterialStateProperty.all(RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30.0))),
                  ),
                  child: const Text(
                    "Add",
                    style: TextStyle(color: Colors.white),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
