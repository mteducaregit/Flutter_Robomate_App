enum TestType {
  module(name: _module, contentType: _moduleType),
  lecture(name: _lecture, contentType: _lectureType),
  chapter(name: _chapter, contentType: _chapterType);

  final String name;
  final String contentType;

  const TestType({required this.name, required this.contentType});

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
const _moduleType = "02";
const _lectureType = "04";
const _chapterType = "'05','06'";
