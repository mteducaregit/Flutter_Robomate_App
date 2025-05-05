import 'package:hive/hive.dart';
import 'package:mtcomman/models/VNoteModel.dart';

class VNotesModelAdapter extends TypeAdapter<VNotesModel> {
  @override
  final int typeId = 4;

  @override
  VNotesModel read(BinaryReader reader) {
    final id = reader.readString();
    final noteText = reader.readString();
    final createdDate = reader.readString();
    final isImportant = reader.readBool();
    final position = reader.readDouble();
    final productContentCode = reader.readString();
    final seekBarProgress = reader.readInt();
    final totalDuration = reader.readInt();
    final mode = reader.readString();
    final isDeleted = reader.readBool(); // Ensure isDeleted is read correctly
    final isSynced = reader.readBool();

    return VNotesModel(
      id: id,
      noteText: noteText,
      createdDate: createdDate,
      isImportant: isImportant,
      position: position,
      productContentCode: productContentCode,
      seekBarProgress: seekBarProgress,
      totalDuration: totalDuration,
      mode: mode,
    //  isDeleted: isDeleted, // Include isDeleted here
      isSynced: isSynced,
    );
  }

  @override
  void write(BinaryWriter writer, VNotesModel obj) {
    writer.writeString(obj.id ?? "");
    writer.writeString(obj.noteText ?? "");
    writer.writeString(obj.createdDate ?? "");
    writer.writeBool(obj.isImportant ?? false);
    writer.writeDouble(obj.position ?? 0.0);
    writer.writeString(obj.productContentCode ?? "");
    writer.writeInt(obj.seekBarProgress ?? 0);
    writer.writeInt(obj.totalDuration ?? 0);
    writer.writeString(obj.mode ?? "");
    writer.writeBool(obj.isDeleted ?? false); // Ensure isDeleted is written correctly
    writer.writeBool(obj.isSynced ?? false);
  }
}
