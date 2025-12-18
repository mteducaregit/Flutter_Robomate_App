import 'package:mtcomman/helpers/app_message.dart';
import '../../repository/home_repo.dart';
import 'package:mtcomman/bloc/base_bloc.dart';

enum LMSCategoryStatus {
  invalid,
  valid,
}

// State
class LMSCategoryState {
  LMSCategoryStatus status;

  LMSCategoryState({
    this.status = LMSCategoryStatus.invalid,
  });

  LMSCategoryState copyWith({
    LMSCategoryStatus? status,
  }) {
    return LMSCategoryState(
      status: status ?? this.status,
    );
  }

  @override
  String toString() {
    return 'LMSCategoryState { status: $status }';
  }
}

class LMSCategoryBloc extends BaseCubit<LMSCategoryState> {
  LMSCategoryBloc() : super(initialValue: LMSCategoryState());

  final HomeRepository _homeRepository = HomeRepository();

  Future<bool> logout() async {
    try {
      return await _homeRepository.logout().then((response) async {
        pref.isLoggedIn = false;
        pref.userModel = null;
        pref.clear();
        return true;
      });
    } catch (e) {
      AppMessage.errorMessage(e.toString());
      rethrow;
    }
  }
}
