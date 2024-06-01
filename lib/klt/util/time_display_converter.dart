String formatTime({required int seconds}) {
  // Calculate minutes and remaining seconds
  int minutes = seconds ~/ 60;
  int remainingSeconds = seconds % 60;

  // Format minutes and seconds with leading zeros if necessary
  String formattedMinutes = minutes.toString().padLeft(2, '0');
  String formattedSeconds = remainingSeconds.toString().padLeft(2, '0');

  // Return the formatted string
  return '$formattedMinutes:$formattedSeconds';
}