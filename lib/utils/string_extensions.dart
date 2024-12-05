extension StringExtensions on String? {
  bool get isEmptyString {
    return this == null || this!.isEmpty;
  }
}
