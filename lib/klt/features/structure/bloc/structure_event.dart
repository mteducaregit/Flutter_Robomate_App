part of 'structure_bloc.dart';

sealed class KTStructureEvent {}

final class StructureLoadCodeEvent extends KTStructureEvent {
  final String color;
  final StructureOneTimeBloc oneTimeBloc;

  StructureLoadCodeEvent({
    required this.color,
    required this.oneTimeBloc,
  });
}

final class StructureRateEvent extends KTStructureEvent {
  final RateIconSelection rate;

  StructureRateEvent({required this.rate});
}

final class StructureClickSaveEvent extends KTStructureEvent {
  final StructureOneTimeBloc oneTimeBloc;

  StructureClickSaveEvent({required this.oneTimeBloc});
}

final class StructureClickRateEvent extends KTStructureEvent {
  final StructureOneTimeBloc oneTimeBloc;

  StructureClickRateEvent({required this.oneTimeBloc});
}

final class StructureFetchProductContentEvent extends KTStructureEvent {
  final StructureOneTimeBloc oneTimeBloc;

  StructureFetchProductContentEvent({required this.oneTimeBloc});
}

final class StructureClickAttemptEvent extends KTStructureEvent {
  final StructureOneTimeBloc oneTimeBloc;
  final ProductContentDetailModel data;

  StructureClickAttemptEvent({required this.oneTimeBloc, required this.data});
}

final class StructureClickSolutionEvent extends KTStructureEvent {
  final StructureOneTimeBloc oneTimeBloc;
  final ProductContentDetailModel data;

  StructureClickSolutionEvent({required this.oneTimeBloc, required this.data});
}
