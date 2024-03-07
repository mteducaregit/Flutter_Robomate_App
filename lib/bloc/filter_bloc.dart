import 'package:robomate/helpers/app_common.dart';

import '../models/demo_video_model.dart';
import '../utils/enums/dynamic_test_filter.dart';
import 'base_bloc.dart';

enum FilterStatus {
  invalid,
  valid,
}

// State
class FilterState {
  FilterStatus status;
  var labelText = "dd/MM/yyyy";
  bool? isAllChecked = true;
  bool? isAttemptedChecked = true;
  bool? isUnAttemptedChecked = true;
  bool? isObjectiveChecked = true;
  bool? isSubjectiveChecked = true;
  int? selectedButton;

  FilterState(
      {this.status = FilterStatus.invalid,
      this.isAllChecked = true,
      this.isAttemptedChecked = true,
      this.isUnAttemptedChecked = true,
      this.isObjectiveChecked = true,
      this.isSubjectiveChecked = true,
      this.selectedButton});

  FilterState copyWith(
      {FilterStatus? status,
      bool? isAllChecked,
      bool? isAttemptedChecked,
      bool? isUnAttemptedChecked,
      bool? isObjectiveChecked,
      bool? isSubjectiveChecked,
      int? selectedButton}) {
    return FilterState(
        status: status ?? this.status,
        isAllChecked: isAllChecked ?? this.isAllChecked,
        isAttemptedChecked: isAttemptedChecked ?? this.isAttemptedChecked,
        isUnAttemptedChecked: isUnAttemptedChecked ?? this.isUnAttemptedChecked,
        isObjectiveChecked: isObjectiveChecked ?? this.isObjectiveChecked,
        isSubjectiveChecked: isSubjectiveChecked ?? this.isSubjectiveChecked,
        selectedButton: selectedButton ?? this.selectedButton);
  }

  @override
  String toString() {
    return 'FilterState { status: $status }';
  }
}

class FilterBloc extends BaseCubit<FilterState> {
  FilterBloc() : super(initialValue: FilterState());
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();

  createController() {
    fromDateController = TextEditingController();
    toDateController = TextEditingController();
    commit(state.copyWith(status: FilterStatus.valid));
  }

  void changeCheckedBoxValue(DynamicTestFilter filter, bool newValue) {
    var newState = state.copyWith(status: FilterStatus.valid);

    switch (filter) {
      case DynamicTestFilter.ALL:
        newState = newState.copyWith(isAllChecked: newValue);
        break;
      case DynamicTestFilter.ATTEMPTED:
        newState = newState.copyWith(isAttemptedChecked: newValue);
        break;
      case DynamicTestFilter.UNATTEMPTED:
        newState = newState.copyWith(isUnAttemptedChecked: newValue);
        break;
      case DynamicTestFilter.OBJECTIVE:
        newState = newState.copyWith(isObjectiveChecked: newValue);
        break;
      case DynamicTestFilter.SUBJECTIVE:
        newState = newState.copyWith(isSubjectiveChecked: newValue);
        break;
      case DynamicTestFilter.LASTWEEK:
        newState = newState.copyWith(selectedButton: 1);
        break;
      case DynamicTestFilter.LASTMONTH:
        newState = newState.copyWith(selectedButton: 2);
        break;
      case DynamicTestFilter.CUSTOM:
        newState = newState.copyWith(isAllChecked: false, selectedButton: 3);
        break;
    }

    commit(newState);
  }
}
