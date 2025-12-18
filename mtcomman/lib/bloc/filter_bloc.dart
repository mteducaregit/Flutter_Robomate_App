import 'package:mtcomman/helpers/app_common.dart';

import 'package:mtcomman/utils/enums/dynamic_test_filter.dart';
import 'package:mtcomman/utils/enums/performance_test_filter.dart';
import '../../bloc/base_bloc.dart';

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
  String? applicableFilter;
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
      this.selectedButton,
      this.applicableFilter});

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
      int? selectedButton,
      String? applicableFilter}) {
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
        selectedButton: selectedButton ?? this.selectedButton,
        applicableFilter: applicableFilter ?? this.applicableFilter);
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

  setToDateControllerText(String text){
    toDateController.text=text;commit(state.copyWith(status: FilterStatus.valid));
  }

  setFromDateControllerText(String text) {
    fromDateController.text = text;
    commit(state.copyWith(status: FilterStatus.valid));
  }

  clearSelectedButton() {
    commit(state.copyWith(selectedButton: 0));
  }

  void changeCheckedBoxValue(DynamicTestFilter filter, bool newValue) {
    var newState = state.copyWith(status: FilterStatus.valid);
    String applicableFilter = DynamicTestFilter.ALL.getString ?? "1";

    if (state.applicableFilter == null ||
        state.applicableFilter?.isEmpty == true) {
      applicableFilter = DynamicTestFilter.ALL.getString ?? '1';
    }

    if (applicableFilter.equalsIgnoreCase(DynamicTestFilter.ALL.getString)) {
      applicableFilter += (DynamicTestFilter.ATTEMPTED.getString +
          DynamicTestFilter.UNATTEMPTED.getString +
          DynamicTestFilter.OBJECTIVE.getString +
          DynamicTestFilter.SUBJECTIVE.getString);
    }

    switch (filter) {
      case DynamicTestFilter.ALL:
        if (newValue) {
          newState = newState.copyWith(
            isAllChecked: true,
            isCustomChecked: false,
            applicableFilter: DynamicTestFilter.ALL.getString,
          );
        } else {
          newState = newState.copyWith(isAllChecked: false);
        }
        break;

      case DynamicTestFilter.CUSTOM:
        if (newValue) {
          newState = newState.copyWith(
            selectedButton: 3,
            isAllChecked: false,
            isCustomChecked: true,
            applicableFilter: DynamicTestFilter.CUSTOM.getString,
          );
        } else {
          newState = newState.copyWith(isCustomChecked: false);
        }
        break;

      case DynamicTestFilter.ATTEMPTED:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.ATTEMPTED.getString)) {
            applicableFilter = DynamicTestFilter.ATTEMPTED.getString;
          }
        }
        newState = newState.copyWith(
            isAttemptedChecked: newValue, applicableFilter: applicableFilter);
        break;

      case DynamicTestFilter.UNATTEMPTED:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.UNATTEMPTED.getString)) {
            applicableFilter = DynamicTestFilter.UNATTEMPTED.getString;
          }
        }
        newState = newState.copyWith(
            isUnAttemptedChecked: newValue, applicableFilter: applicableFilter);
        break;

      case DynamicTestFilter.OBJECTIVE:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.OBJECTIVE.getString)) {
            applicableFilter = DynamicTestFilter.OBJECTIVE.getString;
          }
        }
        newState = newState.copyWith(
            isObjectiveChecked: newValue, applicableFilter: applicableFilter);
        break;

      case DynamicTestFilter.SUBJECTIVE:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.SUBJECTIVE.getString)) {
            applicableFilter = DynamicTestFilter.SUBJECTIVE.getString;
          }
        }
        newState = newState.copyWith(
            isSubjectiveChecked: newValue, applicableFilter: applicableFilter);
        break;

      case DynamicTestFilter.LASTWEEK:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.LASTWEEK.getString)) {
            applicableFilter = DynamicTestFilter.LASTWEEK.getString;
          }
        }
        newState = newState.copyWith(
            selectedButton: 1, applicableFilter: applicableFilter);
        break;

      case DynamicTestFilter.LASTMONTH:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.LASTMONTH.getString)) {
            applicableFilter = DynamicTestFilter.LASTMONTH.getString;
          }
        }
        newState = newState.copyWith(
            selectedButton: 2, applicableFilter: applicableFilter);
        break;
    }
    commit(newState);
  }

  /* void changeCheckedBoxValue(DynamicTestFilter filter, bool newValue) {
    var newState = state.copyWith(status: FilterStatus.valid);
    String applicableFilter = DynamicTestFilter.ALL.getString ?? "1";
    if (state.applicableFilter == null ||
        state.applicableFilter?.isEmpty == true) {
      applicableFilter = DynamicTestFilter.ALL.getString ?? '1';
    }

    if (applicableFilter.equalsIgnoreCase(DynamicTestFilter.ALL.getString)) {
      applicableFilter += (DynamicTestFilter.ATTEMPTED.getString +
          DynamicTestFilter.UNATTEMPTED.getString +
          DynamicTestFilter.OBJECTIVE.getString +
          DynamicTestFilter.SUBJECTIVE.getString);
    }

    switch (filter) {
      case DynamicTestFilter.ALL:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.ALL.getString)) {
            applicableFilter = DynamicTestFilter.ALL.getString;
          }
        }
        newState = newState.copyWith(
            isAllChecked: newValue, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.ATTEMPTED:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.ATTEMPTED.getString)) {
            applicableFilter = DynamicTestFilter.ATTEMPTED.getString;
          }
        }
        newState = newState.copyWith(
            isAttemptedChecked: newValue, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.UNATTEMPTED:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.UNATTEMPTED.getString)) {
            applicableFilter = DynamicTestFilter.UNATTEMPTED.getString;
          }
        }
        newState = newState.copyWith(
            isUnAttemptedChecked: newValue, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.OBJECTIVE:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.OBJECTIVE.getString)) {
            applicableFilter = DynamicTestFilter.OBJECTIVE.getString;
          }
        }
        newState = newState.copyWith(
            isObjectiveChecked: newValue, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.SUBJECTIVE:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.SUBJECTIVE.getString)) {
            applicableFilter = DynamicTestFilter.SUBJECTIVE.getString;
          }
        }
        newState = newState.copyWith(
            isSubjectiveChecked: newValue, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.LASTWEEK:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.LASTWEEK.getString)) {
            applicableFilter = DynamicTestFilter.LASTWEEK.getString;
          }
        }
        newState = newState.copyWith(
            selectedButton: 1, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.LASTMONTH:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.LASTMONTH.getString)) {
            applicableFilter = DynamicTestFilter.LASTMONTH.getString;
          }
        }
        newState = newState.copyWith(
            selectedButton: 2, applicableFilter: applicableFilter);
        break;
      case DynamicTestFilter.CUSTOM:
        if (newValue) {
          if (!applicableFilter
              .equalsIgnoreCase(DynamicTestFilter.CUSTOM.getString)) {
            applicableFilter = DynamicTestFilter.CUSTOM.getString;
          }
        }
        newState = newState.copyWith(
            isAllChecked: false,
            isCustomChecked: true,
            selectedButton: 3,
            applicableFilter: applicableFilter);
        break;
    }
    commit(newState);
  }*/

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
