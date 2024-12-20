import 'package:robomate/helpers/app_common.dart';

import '../utils/enums/dynamic_test_filter.dart';
import '../utils/enums/performance_test_filter.dart';
import 'base_bloc.dart';

enum FilterStatus {
  invalid,
  valid,
}

// State
class FilterState {
  FilterStatus status;
  var labelText = "DD/MM/YYYY";
  bool? isAllChecked = true;
  bool? isAttemptedChecked = true;
  bool? isUnAttemptedChecked = true;
  bool? isObjectiveChecked = true;
  bool? isSubjectiveChecked = true;

  bool? isTillDateChecked = true;
  bool? isTodayChecked = true;
  bool? isLast7DaysChecked = true;
  bool? isLast30DaysChecked = true;
  bool? isCustomChecked = true;
  String? filterType = "Till Date";
  int? selectedButton;

  FilterState(
      {this.status = FilterStatus.invalid,
      this.isAllChecked = true,
      this.isAttemptedChecked = true,
      this.isUnAttemptedChecked = true,
      this.isObjectiveChecked = true,
      this.isSubjectiveChecked = true,
      this.isTillDateChecked,
      this.isTodayChecked,
      this.isLast7DaysChecked,
      this.isLast30DaysChecked,
      this.isCustomChecked,
      this.filterType,
      this.selectedButton});

  FilterState copyWith(
      {FilterStatus? status,
      bool? isAllChecked,
      bool? isAttemptedChecked,
      bool? isUnAttemptedChecked,
      bool? isObjectiveChecked,
      bool? isSubjectiveChecked,
      bool? isTillDateChecked,
      bool? isTodayChecked,
      bool? isLast7DaysChecked,
      bool? isLast30DaysChecked,
      bool? isCustomChecked,
      String? filterType,
      int? selectedButton}) {
    return FilterState(
        status: status ?? this.status,
        isAllChecked: isAllChecked ?? this.isAllChecked,
        isAttemptedChecked: isAttemptedChecked ?? this.isAttemptedChecked,
        isUnAttemptedChecked: isUnAttemptedChecked ?? this.isUnAttemptedChecked,
        isObjectiveChecked: isObjectiveChecked ?? this.isObjectiveChecked,
        isSubjectiveChecked: isSubjectiveChecked ?? this.isSubjectiveChecked,
        isTillDateChecked: isTillDateChecked ?? this.isTillDateChecked,
        isTodayChecked: isTodayChecked ?? this.isTodayChecked,
        isLast7DaysChecked: isLast7DaysChecked ?? this.isLast7DaysChecked,
        isLast30DaysChecked: isLast30DaysChecked ?? this.isLast30DaysChecked,
        isCustomChecked: isCustomChecked ?? this.isCustomChecked,
        filterType: filterType ?? this.filterType,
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

  void clearDateControllers() {
    fromDateController.clear();
    toDateController.clear();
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
        newState = newState.copyWith(
            isAllChecked: false, isCustomChecked: true, selectedButton: 3);
        break;
    }
    commit(newState);
  }

  void changeTestCheckedBoxValue(PerformanceTestFilter filter, bool newValue) {
    var newState = state.copyWith(status: FilterStatus.valid);

    switch (filter) {
      case PerformanceTestFilter.TILLDATE:
        newState = newState.copyWith(
            isTillDateChecked: newValue,
            selectedButton: 1,
            filterType: PerformanceTestFilter.TILLDATE.getName);
        break;
      case PerformanceTestFilter.TODAY:
        newState = newState.copyWith(
            isTodayChecked: newValue,
            selectedButton: 2,
            filterType: PerformanceTestFilter.TODAY.getName);
        break;
      case PerformanceTestFilter.LAST7DAYS:
        newState = newState.copyWith(
            isLast7DaysChecked: newValue,
            selectedButton: 3,
            filterType: PerformanceTestFilter.LAST7DAYS.getName);
        break;
      case PerformanceTestFilter.LAST30DAYS:
        newState = newState.copyWith(
            isLast30DaysChecked: newValue,
            selectedButton: 4,
            filterType: PerformanceTestFilter.LAST30DAYS.getName);
        break;
      case PerformanceTestFilter.CUSTOMDATES:
        newState = newState.copyWith(
            isCustomChecked: newValue,
            selectedButton: 5,
            filterType: PerformanceTestFilter.CUSTOMDATES.getName);
        break;
    }

    commit(newState);
  }
}
