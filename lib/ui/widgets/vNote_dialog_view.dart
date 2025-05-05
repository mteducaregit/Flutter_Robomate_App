import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/subject_details/video_play_bloc.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import 'package:mtcomman/models/VNoteModel.dart';

class VNoteDialogView extends StatefulWidget {
VNotesModel  vNote;
List<VNotesModel> vNoteList ;
final TextEditingController contentController ;
VNoteDialogView({
    super.key,
required this.vNote,
  required  this.vNoteList,
   required this.contentController
  });

  @override
  VNoteDialogViewPage createState() => VNoteDialogViewPage();
}

class VNoteDialogViewPage extends State<VNoteDialogView> {

   TextEditingController? contentController ;

  String vNoteCreationTime="00:00";

  late VideoPlayBloc _bloc;
  @override
  void initState() {
    vNoteCreationTime ='${(Duration(seconds:widget.vNote.seekBarProgress??0))}'.substring(2, 7);
    _bloc = context.read<VideoPlayBloc>();
     AppLogger.log("noteText : ${widget.vNote.noteText}");
    contentController=widget.contentController;
    contentController?.text=widget.vNote.noteText??"";
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return  Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 30,
          color: HexColor.fromHex(widget.vNote.isImportant==true ?"#de5c57" : "#f9f17d"),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Flexible(child:

              InkWell(
                onTap: (){
                  setImportantNote();
                },
                child: Text("ă",style:TextStyle(fontFamily: "Robo",fontSize: 18,color:HexColor.fromHex(widget.vNote.isImportant==true ?"#f9f17d" : "#de5c57") ),

                ),
              )),
              Text(widget.vNote.isImportant==true ?"Mark as Normal" : "Mark as Important",style:PoppinsTextStyle.medium(color: HexColor.fromHex(widget.vNote.isImportant==true ?"#f9f17d" : "#de5c57")).size14()),
              Flexible(child: Text(vNoteCreationTime,style:PoppinsTextStyle.medium(color: HexColor.fromHex(widget.vNote.isImportant==true ?"#f9f17d" : "#de5c57")).size14())),

              Flexible(child: widget.vNote.noteText?.isNotEmpty==true ?
              InkWell(
                onTap: (){
handleDeleteVNote();
                },
                child: Text("Ù",style:TextStyle(fontFamily: "Robo",fontSize: 18,color:HexColor.fromHex(widget.vNote.isImportant==true ?"#f9f17d" : "#de5c57") ),

                ),
              )
        : Text("Ù",style:TextStyle(fontFamily: "Robo",fontSize: 18,color:HexColor.fromHex(widget.vNote.isImportant==true ?"#f9f17d" : "#de5c57") )
    ))
            ],
          ),
        ),

        Container(
          height: 100,
          child: TextField(
              maxLines: null,
              decoration: InputDecoration.collapsed(
                  hintText: 'Enter your notes here',
                  hintStyle:PoppinsTextStyle.medium().size16()
              ),
              controller: contentController),
        ),

      ],
    ) ;
  }


  setImportantNote()
  {
setState(() {
  widget.vNote.isImportant= widget.vNote.isImportant==true ?false:true;
});
  }

   Future<void> handleDeleteVNote() async{
    for(var v in  widget.vNoteList)
      {
        if(v.position==widget.vNote.position)
          {
            showYesNOAlert(v);
          }
      }
  }

   showYesNOAlert(VNotesModel vNote)
   {
     AppMessage.showAlertDialog(
       context,
       title: "Remove",
       content: 'Are you sure to remove this Note??',
       positiveButtonText: 'YES',
       negativeButtonText: "NO",
       onPositivePressed: ()
       {
         Navigator.of(context).pop();
         handleRemoveItem(vNote);
       },
     );
   }
  handleRemoveItem(VNotesModel vNote) async {
    widget.vNoteList.remove(vNote);
    widget.vNote.mode="del";
    await _bloc.handleVNoteItem(widget.vNoteList,vNote,true ,"del");

  }


}
