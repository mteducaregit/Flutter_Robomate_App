enum TestType {
  module(_module),
  lecture(_lecture),
  chapter(_chapter);

  final String value;

  const TestType(this.value);

  factory TestType.fromValue(String value) {
    switch (value) {
      case _module:
        return TestType.module;
      case _lecture:
        return TestType.lecture;
      case _chapter:
        return TestType.chapter;
      default:
        throw ArgumentError('Invalid value for MemberRoleType');
    }
  }
}

const _module = "Module Tests";
const _lecture = "Lecture Tests";
const _chapter = "Chapter Tests";
