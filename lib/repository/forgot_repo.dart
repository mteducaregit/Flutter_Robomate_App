import 'package:dio/dio.dart';

import '../network/app_exceptions.dart';
import '../network/endpoints.dart';
import 'base_repo.dart';

class ForgotPasswordRepository extends BaseRepository {
  Future<Response> forgotPassword(
      {required String? emailId, String? mobileNo}) async {
    var url = "${Endpoints.forgotPassword}$emailId&mobileNo=$mobileNo";
    try {
      return await dio.post(url);
    } on DioException catch (error) {
      throw AppExceptions.fromDioError(error).errorMessage();
    } catch (e) {
      rethrow;
    }
  }
}
