part of 'structure_bloc.dart';

class KTStructureState {
  final String moduleCode;
  final StructureUiState state;

  const KTStructureState({required this.moduleCode,required this.state});

  factory KTStructureState.initial() =>  KTStructureState(moduleCode: '', state: StructureLoading());

  KTStructureState copyWith({
    String? moduleCode,
    StructureUiState? state,
  }) =>
      KTStructureState(moduleCode: moduleCode ?? this.moduleCode, state: state ?? this.state);

  KTStructureState setCode({required String code}) =>
      copyWith(moduleCode: code);
  KTStructureState setUiState({required StructureUiState state}) =>
      copyWith(state: state);
}

sealed class StructureUiState {}

final class StructureLoading extends StructureUiState {}

final class StructureHasData extends StructureUiState {
  final String moduleName, size, duration;
  final int viewCount;
  final List<ProductContentDetailModel> products;

  StructureHasData(
      {required this.moduleName,
      required this.size,
      required this.duration,
      required this.viewCount,
      required this.products});
}

final class StructureEmpty extends StructureUiState {}

final class StructureLock extends StructureUiState {
  final String title, description;

  StructureLock({required this.title, required this.description});
}
