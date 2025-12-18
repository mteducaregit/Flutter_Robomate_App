import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/subject_details/revision_bloc.dart';
import 'package:mtcomman/models/revision_model.dart';
import 'package:sprintf/sprintf.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';

class RevisionItemContainer extends BasePage {
  RevisionModel? revisionItem;
  RevisionItemContainer(this.revisionItem, {super.key});

  @override
  State<RevisionItemContainer> createState() => _RevisionItemContainerState();
}

class _RevisionItemContainerState extends BaseState<RevisionItemContainer> {
  late RevisionListBloc bloc;

  @override
  void initState() {
    bloc = context.read<RevisionListBloc>();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(child: buildCardItem());
  }

  Widget buildCardItem() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        SizedBox(
          height: 90,
          width: 150,
          child: FadeInImage(
            image: FileImage(File(widget.revisionItem?.thumbPath ?? "")),
            height: 50,
            width: 100,
            fit: BoxFit.cover,
            placeholder: const AssetImage("assets/images/video_thumbnail.webp"),
            imageErrorBuilder: (context, error, stackTrace) {
              return Image.asset(
                  height: 50, width: 100, 'assets/images/video_thumbnail.webp');
            },
          ),
        ),
        const SizedBox(
          width: 10,
        ),
        buildDetailsContainer(),
        GestureDetector(
            onTap: () {
              showPopupMenu(context);
            },
            child: const Text(
              "į",
              style: TextStyle(fontFamily: "Robo", fontSize: 16),
            ))
      ],
    );
  }

  Future<void> showPopupMenu(BuildContext context) async {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final Offset buttonPosition = button.localToGlobal(Offset.zero);
    final Size buttonSize = button.size;
    final double screenHeight = MediaQuery.of(context).size.height;

    final RelativeRect position = RelativeRect.fromLTRB(
      buttonPosition.dx + buttonSize.width, // Right edge of the button
      buttonPosition.dy, // Same top position as the button
      buttonPosition.dx + buttonSize.width, // Right edge of the button
      screenHeight -
          buttonPosition.dy -
          buttonSize.height, // Distance from bottom of the screen
    );

    await showMenu(
      context: context,
      position: position,
      items: [
        const PopupMenuItem(
          child: Text('Remove List'),
          value: true,
        ),
      ],
    ).then((value) {
      if (value == true) {
        showRemoveAlert();
      }
    });
  }

  showRemoveAlert() {
    AppMessage.showAlertDialog(
      context,
      title: "Remove",
      content: 'Are you sure you want to  remove this from the Revision List?',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: handleRemoveItem,
    );
  }

  handleRemoveItem() async {
    await bloc
        .deleteRevisionListItem(widget.revisionItem?.productContentCode ?? "");
  }

  Widget buildDetailsContainer() {
    return Container(
      width:150,
      child: Column(
        children: [
          Expanded(
            child: Text(
              widget.revisionItem?.revisionName ?? "",
              style: const PoppinsTextStyle.medium().size14(),
            ),
          ),
          Expanded(
            child: Text(
              "${widget.revisionItem?.dimension2}:${widget.revisionItem?.dimension2Value}${widget.revisionItem?.dimension2Unit} |${widget.revisionItem?.dimension3} :${widget.revisionItem?.dimension3Value} ${widget.revisionItem?.dimension3Unit}|${
                  sprintf("View: %1\$s", [
                    int.tryParse( widget.revisionItem?.contentAccessCount ?? "0")??0
                  ])
              }",
              style:
                  const PoppinsTextStyle.medium(color: Colors.black45).size12(),
            ),
          )
        ],
      ),
    );
  }
}
