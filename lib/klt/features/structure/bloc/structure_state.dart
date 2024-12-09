part of 'structure_bloc.dart';

class KTStructureState {
  final String moduleCode;
  final String productContentCode;
  final StructureUiState state;
  final String color;
  final RateIconSelection rateSelection;

  const KTStructureState({
    required this.moduleCode,
    required this.state,
    required this.color,
    required this.rateSelection,
    required this.productContentCode,
  });

  factory KTStructureState.initial() => KTStructureState(
      moduleCode: '',
      state: StructureLoading(),
      color: '',
      rateSelection: RateIconSelection.notSelected,
      productContentCode: '');

  KTStructureState copyWith({
    String? moduleCode,
    String? color,
    StructureUiState? state,
    RateIconSelection? rateIconSelection,
    String? productContentCode,
  }) =>
      KTStructureState(
          moduleCode: moduleCode ?? this.moduleCode,
          color: color ?? this.color,
          state: state ?? this.state,
          rateSelection: rateIconSelection ?? rateSelection,
          productContentCode: productContentCode ?? this.productContentCode);

  KTStructureState setCode({
    required String code,
  }) =>
      copyWith(
          moduleCode: code, rateIconSelection: RateIconSelection.notSelected);

  KTStructureState setColor({required String color}) => copyWith(color: color);

  KTStructureState setRate({required RateIconSelection rate}) =>
      copyWith(rateIconSelection: rate);

  KTStructureState setUiState({required StructureUiState state}) =>
      copyWith(state: state);
}

sealed class StructureUiState {}

final class StructureLoading extends StructureUiState {}

final class StructureHasData extends StructureUiState {
  final String moduleName, size, duration, limit;
  final int viewCount;
  final List<ProductContentDetailModel> products;
  final bool enabled,
      hasUnlocked,
      isValidCourse,
      isSubjectivePaperUploadEnabled;

  StructureHasData({
    required this.moduleName,
    required this.size,
    required this.limit,
    required this.duration,
    required this.viewCount,
    required this.products,
    required this.enabled,
    required this.hasUnlocked,
    required this.isValidCourse,
    required this.isSubjectivePaperUploadEnabled,
  });
}

final class StructureEmpty extends StructureUiState {}

final class StructureLock extends StructureUiState {
  final String title, description;

  StructureLock({required this.title, required this.description});
}
