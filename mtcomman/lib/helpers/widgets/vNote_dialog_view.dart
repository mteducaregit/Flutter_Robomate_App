import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import 'package:mtcomman/models/VNoteModel.dart';

class VNoteDialogView extends StatefulWidget {
  final VNotesModel vNote;
  final List<VNotesModel> vNoteList;
  final TextEditingController contentController;
  final Future<void> Function(
      List<VNotesModel>,
      VNotesModel,
      bool,
      String,
      ) onDelete;

  const VNoteDialogView({
    super.key,
    required this.vNote,
    required this.vNoteList,
    required this.contentController,
    required this.onDelete,
  });

  @override
  State<VNoteDialogView> createState() => _VNoteDialogViewPage();
}


class _VNoteDialogViewPage extends State<VNoteDialogView> {
  String vNoteCreationTime = "00:00";

  @override
  void initState() {
    super.initState();

    vNoteCreationTime =
        '${Duration(seconds: widget.vNote.seekBarProgress ?? 0)}'
            .substring(2, 7);

    widget.contentController.text =
        widget.vNote.noteText ?? "";
  }
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _header(),
        _noteField(),
      ],
    );
  }

  Widget _header() {
    final isImportant = widget.vNote.isImportant == true;

    return Container(
      height: 30,
      color: HexColor.fromHex(isImportant ? "#de5c57" : "#f9f17d"),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          InkWell(
            onTap: _toggleImportant,
            child: Text(
              "ă",
              style: TextStyle(
                fontFamily: "Robo",
                fontSize: 18,
                color: HexColor.fromHex(
                    isImportant ? "#f9f17d" : "#de5c57"),
              ),
            ),
          ),
          Text(
            isImportant ? "Mark as Normal" : "Mark as Important",
            style: PoppinsTextStyle.medium(
              color: HexColor.fromHex(
                  isImportant ? "#f9f17d" : "#de5c57"),
            ).size14(),
          ),
          Text(
            vNoteCreationTime,
            style: PoppinsTextStyle.medium(
              color: HexColor.fromHex(
                  isImportant ? "#f9f17d" : "#de5c57"),
            ).size14(),
          ),
          InkWell(
            onTap:
            widget.vNote.noteText?.isNotEmpty == true
                ? _confirmDelete
                : null,
            child: Text(
              "Ù",
              style: TextStyle(
                fontFamily: "Robo",
                fontSize: 18,
                color: HexColor.fromHex(
                    isImportant ? "#f9f17d" : "#de5c57"),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _noteField() {
    return SizedBox(
      height: 100,
      child: TextField(
        controller: widget.contentController,
        maxLines: null,
        decoration: InputDecoration.collapsed(
          hintText: 'Enter your notes here',
          hintStyle: PoppinsTextStyle.medium().size16(),
        ),
      ),
    );
  }
  void _toggleImportant() {
    setState(() {
      widget.vNote.isImportant =
      !(widget.vNote.isImportant ?? false);
    });
  }

  void _confirmDelete() {
    AppMessage.showAlertDialog(
      context,
      title: "Remove",
      content: 'Are you sure to remove this Note??',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: () async {
        Navigator.of(context).pop();
        widget.vNoteList.remove(widget.vNote);
        widget.vNote.mode = "del";
        await widget.onDelete(
          widget.vNoteList,
          widget.vNote,
          true,
          "del",
        );
      },
    );
  }
}

