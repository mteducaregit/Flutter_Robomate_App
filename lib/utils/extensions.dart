extension MapExtension on Map<String, dynamic> {
  Map<String, dynamic> encodeMap() {
    return Map<String, dynamic>.from(this)
      ..forEach((key, value) {
        if (value is bool) {
          this[key] = value ? 1 : 0;
        }
      });
  }
}

extension BoolExtensions on bool {
  int toInt() {
    return this ? 1 : 0;
  }
}

extension IntExtensions on int {
  bool toBool() {
    return this == 1 ? true : false;
  }
}

extension ListDynamicToMapExtension on List<dynamic> {
  List<Map> convertToMapList() {
    return map((element) {
      if (element is Map<String, dynamic>) {
        return element;
      } else {
        // Handle the case where the element is not a Map
        // In this example, we return an empty Map, but you can adjust it based on your requirements.
        return {};
      }
    }).toList();
  }
}

extension StrExt on String {
  bool isStringURL() {
    // Regular expression for a basic URL pattern
    RegExp urlRegExp = RegExp(
      r'^(http|https)?://([\w-]+\.)+[\w-]+(/[\w- ;,./?%&=]*)?$',
      caseSensitive: false,
    );

    return urlRegExp.hasMatch(this);
  }
}
