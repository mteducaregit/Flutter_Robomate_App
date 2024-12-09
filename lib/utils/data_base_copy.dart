import 'dart:io';

class DataBaseCopy {
  Future<bool> decryptDB(String dbName, String sPath, String dPath, String password) async {
    bool isSuccess = false;

    try {
      // Open the source file
      final File sourceFile = File('$sPath${Platform.pathSeparator}$dbName');
      final FileInputStream = await sourceFile.openRead();

      // Create the destination directory if it doesn't exist
      final Directory dir = Directory(dPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }

      // Define the output file
      final File outFile = File('$dPath${Platform.pathSeparator}$dbName');

      // Delete the output file if it already exists
      if (await outFile.exists()) {
        await outFile.delete();
      }

      // Create a new output file
      await outFile.create();

      // Open the output file for writing
      final FileOutputStream = await outFile.openWrite();

      // Define the block size for reading the source file
      final int blockSize = 1000;
      final List<int> block = List.filled(blockSize, 0);
      await for (final List<int> bytes in FileInputStream) {
        FileOutputStream.add(bytes);
      }

      // Close the output file stream
      await FileOutputStream.close();

      isSuccess = true;
    } catch (e) {
      print('Error during file decryption: $e');
    }

    return isSuccess;
  }

}