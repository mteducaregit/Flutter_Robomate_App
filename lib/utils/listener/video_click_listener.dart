import 'package:mtcomman/models/VNoteModel.dart';

abstract class VideoClickListener {
  void revisionAddClick( bool isAddedInRevision);

  void revisionRemoveClick(bool isRemoveInRevision);

  void addVNoteClick(VNotesModel vNote,List<VNotesModel> vNoteList);

  void fullScreen (bool setFullScreen);

}
