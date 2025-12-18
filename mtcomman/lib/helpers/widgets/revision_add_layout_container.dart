import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../helpers/db_helper/course_db_helper.dart';
import 'package:mtcomman/models/revision_model.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';

class RevisionAddLayoutContainer extends StatefulWidget {
  final bool isRemoveInRevision;
  final String initialText;
  final VoidCallback onCancel;
  final Future<void> Function(String note, bool isRemove) onAdd;

  const RevisionAddLayoutContainer({
    Key? key,
    required this.isRemoveInRevision,
    required this.initialText,
    required this.onCancel,
    required this.onAdd,
  }) : super(key: key);

  @override
  State<RevisionAddLayoutContainer> createState() =>
      _RevisionAddLayoutContainerState();
}

class _RevisionAddLayoutContainerState
    extends State<RevisionAddLayoutContainer> {
  late TextEditingController revisionNoteController;

  @override
  void initState() {
    super.initState();
    revisionNoteController =
        TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    revisionNoteController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final bool isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return Container(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 10.h,
            child: Row(
              children: [
                const Text("ż",
                    style: TextStyle(fontFamily: "Robo", fontSize: 30)),
                const SizedBox(width: 8),
                Text(
                  "Add to Revision List",
                  style: PoppinsTextStyle.medium().size18(),
                ),
              ],
            ),
          ),

          /// Text field
          isLandscape
              ? Expanded(child: _textField(expand: true))
              : SizedBox(height: 200, child: _textField()),

          /// Buttons
          SizedBox(
            height: 100,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _cancelButton(),
                _addButton(),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _textField({bool expand = false}) {
    return TextFormField(
      controller: revisionNoteController,
      maxLines: expand ? null : 1,
      expands: expand,
      keyboardType: TextInputType.multiline,
      decoration: const InputDecoration(
        border: InputBorder.none,
        contentPadding:
        EdgeInsets.only(left: 15, bottom: 11, top: 11, right: 15),
      ),
    );
  }

  Widget _cancelButton() {
    return OutlinedButton(
      onPressed: widget.onCancel,
      style: _buttonStyle(),
      child: const Text("Cancel", style: TextStyle(color: Colors.green)),
    );
  }

  Widget _addButton() {
    return OutlinedButton(
      onPressed: () async {
        await widget.onAdd(
          revisionNoteController.text,
          widget.isRemoveInRevision,
        );
        Navigator.pop(context);
      },
      style: _buttonStyle(bgColor: Colors.green),
      child: const Text("Add", style: TextStyle(color: Colors.white)),
    );
  }

  ButtonStyle _buttonStyle({Color? bgColor}) {
    return ButtonStyle(
      backgroundColor:
      bgColor != null ? MaterialStateProperty.all(bgColor) : null,
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }
}

