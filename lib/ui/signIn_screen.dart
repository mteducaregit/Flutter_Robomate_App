import 'dart:io';
import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:robomate/cubits/home_screen_cubit/home_screen_cubit.dart';
import 'package:robomate/cubits/user_details_cubit/user_details_cubit_cubit.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_helper.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';
import 'package:mtcomman/utils/mt_constants.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../bloc/auth/signIn_bloc.dart';
import '../bloc/home_bloc.dart';
import 'package:mtcomman/helpers/widgets/app_textfield.dart';
import 'package:mtcomman/models/user_model.dart';
import '../utils/data_base_copy.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:mtcomman/utils/utils.dart';

class SignInScreen extends BasePage {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends BaseState<SignInScreen> {
  final SignInBloc _bloc = SignInBloc();
  final HomeBloc _homeBloc = HomeBloc();
  final WebViewController _webViewController = WebViewController();
  String? appName;
  @override
  void initState() {
    super.initState();
    _bloc.createController();
    setupWebController();
    //
    Future.delayed(const Duration(milliseconds: 100)).then((value) async {
      appName = await Utils.initPackageInfo();
    });
    if (pref.deviceCode == null) {
      //todo : delete later
      //  registerDevice();
      //  getAndSaveConfiguration();
      showTermsDialog();
    }

    if (pref.isFirstOpen == true) {
      Map<String, dynamic> eventValue = {"first_open": "first_open"};
      Utils.AFLogEvent("first_open", eventValue);
      Utils.FALogEvent("first_open", eventValue);
      Utils.FLlogEvent("first_open", eventValue);

      pref.isFirstOpen = false;
    }
    //getAndSaveConfiguration();
    updateCheck();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<SignInBloc, SignInState>(
          bloc: _bloc,
          builder: (context, state) {
            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      buildTopWidget(state),
                      buildBottomWidget(),
                    ],
                  ),
                ),
                buildLoginButton(state),
              ],
            );
          }),
    );
  }

  Widget buildTopWidget(SignInState state) {
    return Container(
      height: 50.h,
      padding: const EdgeInsets.all(10),
      color: logInTopColor,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          vSpace(5.h),
          SizedBox(
            height: 7.h,
            child: Image.asset("assets/icons/ic_logo.webp"),
          ),
          vSpace(3.h),
          Text(
            "User Login",
            style:
                const PoppinsTextStyle.semiBold(color: Colors.white).size18(),
          ),
          vSpace(3.h),
          SignInTextField(
            controller: _bloc.emailController,
            keyboardType: TextInputType.emailAddress,
            labelText: 'Enter Your Username/Email ID',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_username_prefix.svg",
              height: 25,
            ),
          ),
          vSpace(1.h),
          SignInTextField(
            controller: _bloc.passwordController,
            keyboardType: TextInputType.text,
            obscureText: true,
            labelText: 'Enter Your  Password',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_password_prefix.svg",
              height: 25,
            ),
          ),
          vSpace(1.h),
          CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                "I agree to all the Terms and Conditions",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              value: _bloc.isTermAndCondition,
              onChanged: (bool? newValue) {
                _bloc.changeTermsAndCondition(newValue!);
                if (newValue == true) {
                  goToTermsAndConditions();
                }
              }),
        ],
      ),
    );
  }

  Widget buildBottomWidget() {
    return Container(
      height: 50.h,
      width: 100.w,
      color: Colors.white,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          vSpace(5.h),
          InkWell(
            onTap: () {
              Navigator.of(context).pushNamed(Routes.forgotPasswordScreen);
            },
            child: Text(
              "Forgot Password?",
              style:
                  const PoppinsTextStyle.regular(color: Colors.black).size14(),
            ),
          ),
          vSpace(5.h),
          ElevatedButton(
            onPressed: () {
              Map<String, dynamic> eventValue = {};
              Utils.AFLogEvent("registration_screen_open", eventValue);
              Utils.FALogEvent("registration_screen_open", eventValue);
              Utils.FLlogEvent("registration_screen_open", eventValue);

              Navigator.of(context).pushNamed(Routes.registerScreen);
            },
            style: ElevatedButton.styleFrom(
              textStyle:
                  const PoppinsTextStyle.semiBold(color: Colors.white).size14(),
              backgroundColor: darkPinkColor,
              // Background color
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
            ),
            child: const Text("I'm new here, create my account"),
          ),
          const Spacer(),
          ...buildVersionNumber(),
        ],
      ),
    );
  }

  List<Widget> buildVersionNumber() {
    return [
      RichText(
        text: TextSpan(
          style: DefaultTextStyle.of(context).style,
          children: [
            TextSpan(
              text: 'Powered By ',
              style: const PoppinsTextStyle.regular().size14(),
            ),
            TextSpan(
              text: 'MT Educare',
              style: const PoppinsTextStyle.semiBold().size14(),
            ),
          ],
        ),
      ),
      Text("Version ${AppHelper.instance.getVersionNumber()}",
          style: const PoppinsTextStyle.regular().size14()),
      vSpace(20),
    ];
  }

  Widget buildLoginButton(SignInState state) {
    return Positioned(
      child: Center(
        child: ElevatedButton(
          onPressed: _bloc.emailController.text.isNotEmpty &&
                  _bloc.passwordController.text.isNotEmpty &&
                  _bloc.isTermAndCondition &&
                  state.status == SignInStatus.valid
              ? handleLogin
              : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: loginButtonColor,
            // Background color
            foregroundColor: Colors.white,
            disabledBackgroundColor: loginButtonDisableColor,
            disabledForegroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 90, vertical: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          child: const Text(
            "Login",
            style: TextStyle(fontSize: 15),
          ),
        ),
      ),
    );
  }

  Future<void> handleLogin() async {
    await signInRequest();
  }

  Future<void> registerDevice() async {
    showLoader(context);
    await _bloc.requestDeviceRegistration().then((value) async {
      hideLoader(context);
      //   await signInRequest();
    }, onError: (error) {
      hideLoader(context);
    });
  }

  getAndSaveConfiguration() async {
    showLoader(context);
    try {
      await _bloc.getConfiguration().then((value) {
        hideLoader(context);
      }, onError: (error) {
        hideLoader(context);
      });
    } catch (e) {
      hideLoader(context);
    }
  }

  Future<void> signInRequest() async {
    showLoader(context);
    await _bloc.onSignInRequest().then((value) async {
      hideLoader(context);
      if (value) {
        pref.isLoggedIn = true;
        pref.userEmail = _bloc.emailController.text.trim();
        pref.userPassword = _bloc.passwordController.text.trim();
        context.read<UserDetailsCubit>();
        context.read<HomeScreenCubit>().getUserProductDetailsEvent();
        await showSDCardAlert();
        // _bloc.getUserProductDetails();
        // Navigator.of(context).pushNamedAndRemoveUntil(
        //   Routes.homeScreen2,
        //   (r) => false,
        // );
        // await getUserDetails();
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  Future doTask() async {
    var productDatabaseName =
        SessionManager.instance.selectedProduct.productCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var userCode = SessionManager.instance.userModel.userCode;

    var result = '';
    if (!isEmpty(productCode)) {
      File dbFile =
          File(await _bloc.getDatabasePath(productDatabaseName ?? ""));
      DataBaseCopy dbCopy = DataBaseCopy();
      String? strFolderLocation = pref.sdcardLocation;
      String encryptedPath = path.join(
        strFolderLocation ?? "",
        SessionManager.instance.selectedProduct.productCode,
        SessionManager.instance.selectedProduct.courseName,
      );

      bool isDbFileCopied = pref.productDBCopySuccessFull;

      if (!isDbFileCopied) {
        if (await dbFile.exists()) {
          await dbFile.delete();
        }
        if (encryptedPath.isNotEmpty && Directory(encryptedPath).existsSync()) {
          String dbPath = path.dirname(dbFile.path);
          bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
              encryptedPath, dbPath, MtConstants.databasePassword);
          if (isSuccess) {
            pref.productDBCopySuccessFull = true;
            result = path.join(encryptedPath, dbFile.path);
          } else {
            result = '';
          }
        }
      } else {
        if (!await dbFile.exists()) {
          if (encryptedPath.isNotEmpty &&
              Directory(encryptedPath).existsSync()) {
            String dbPath = path.dirname(dbFile.path);
            bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
                encryptedPath, dbPath, MtConstants.databasePassword);
            if (isSuccess) {
              pref.productDBCopySuccessFull = true;
              result = path.join(encryptedPath, dbFile.path);
            } else {
              result = 'success';
            }
          }
        }
      }
    }

    if (!isEmpty(result)) {
      File file = File(result);
      if (await file.exists()) {
        DateTime lastModified = await file.lastModified();
        String formattedDate =
            DateFormat('yyyy-MM-dd HH:mm:ss').format(lastModified);

        if (formattedDate.isNotEmpty) {
          pref.contentStructureLastDownloadDate = formattedDate;
          pref.testLastDownloadDate = formattedDate;
        }
      }
    }

    await _homeBloc
        .checkProductDBExist(
            SessionManager.instance.selectedProduct.productCode)
        .then((value) async {
      hideLoader(context);
      if ((value == true)) {
        await _homeBloc.getCoursePath().then((value) async {
          if (value) {
            _homeBloc.insertColumnInCourseDB();
            await getAndSaveConfiguration();
            Map<String, dynamic> afEventValue = {
              "af_customer_user_id": pref.userModel?.userCode ?? ""
            };
            Map<String, dynamic> eventValue = {
              "customer_user_id": pref.userModel?.userCode ?? ""
            };

            Utils.AFLogEvent("af_login", afEventValue);
            Utils.FALogEvent("login", eventValue);
            Utils.FLlogEvent("login", eventValue);

            pref.isLoggedIn = true;
            Navigator.of(context)
                .pushNamedAndRemoveUntil(Routes.homeScreen, (r) => false);
          }
        });
      } else {
        if (pref.sdCartLocation) {
          await handleOnlineVia();
          Map<String, dynamic> afEventValue = {
            "af_customer_user_id": pref.userModel?.userCode ?? ""
          };
          Map<String, dynamic> eventValue = {
            "customer_user_id": pref.userModel?.userCode ?? ""
          };

          Utils.AFLogEvent("af_login", afEventValue);
          Utils.FALogEvent("login", eventValue);
          Utils.FLlogEvent("login", eventValue);

          pref.isLoggedIn = true;
          Navigator.of(context)
              .pushNamedAndRemoveUntil(Routes.homeScreen, (r) => false);
        } else {
          await showSDCardAlert();
        }
      }
    });
  }

  Future getUserDetails() async {
    showLoader(context);
    try {
      await _bloc.getUserDetails().then((value) async {
        //  var userModel=   UserModel.fromJson(value);
/*      var vo= await _bloc.getUserDetailsFromDB(_bloc.emailController.text.trim(),_bloc.passwordController.text.trim());
if(vo!=null)
  {
    SessionManager.instance.userModel=vo;
    pref.isUATProduct=vo.isUAT;
  }*/
        Directory? externalDir = await getExternalStorageDirectory();
        Directory testDir = Directory('${externalDir?.path}/Test');
        Utils.deleteDir(testDir);

        await Future.wait([
          _bloc.getUserBatchDetails(),
          _bloc.getUserProductDetails(),
          _bloc.getAllLMSCourseList(),
          _bloc.demoYoutubeVideo(),
        ]).then((results) async {
          // if (results.first && results.last) {
          pref.userEmail = _bloc.emailController.text.trim();
          pref.userPassword = _bloc.passwordController.text.trim();

          if (!isEmpty(pref.selectedProduct?.productCode)) {
            await doTask();
          } else {
            hideLoader(context);
            Map<String, dynamic> afEventValue = {
              "af_customer_user_id": pref.userModel?.userCode ?? ""
            };
            Map<String, dynamic> eventValue = {
              "customer_user_id": pref.userModel?.userCode ?? ""
            };

            Utils.AFLogEvent("af_login", afEventValue);
            Utils.FALogEvent("login", eventValue);
            Utils.FLlogEvent("login", eventValue);

            Navigator.of(context).pushNamedAndRemoveUntil(
                Routes.lmsCategoryScreen, (r) => false);
          }
          // }
        });
      }, onError: (error) {
        hideLoader(context);
        AppMessage.errorMessage(error);
      });
    } catch (error) {
      hideLoader(context);
      print('Error occurred: $error');
      AppMessage.errorMessage(error.toString());
    }
  }

  showSDCardAlert() async {
    AppMessage.showSDCardAlertWithOutCancel(context, appName ?? "RobomatePlus",
        () async {
      handleOnlineVia();
      Navigator.pop(context);
    }, () async {
      await _openSDFilePicker();
      Navigator.pop(context);
    });
  }

  void goToTermsAndConditions() {
    Navigator.of(context).pushNamed(Routes.prpoWebViewScreen, arguments: {
      'url': 'https://roboestore.com/PrivacyPolicy.html',
      'title': 'Privacy Policy'
    });
  }

  setupWebController() {
    _webViewController.enableZoom(false);
    _webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
    _webViewController.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (String url) {
          showLoader(context);
        },
        onProgress: (int progress) {
          showLoader(context);
        },
        onPageFinished: (String url) {
          hideLoader(context);
        },
        onWebResourceError: (WebResourceError error) {
          hideLoader(context);
        },
      ),
    );
  }

  showTermsDialog() {
    Future.delayed(const Duration(seconds: 2), () {
      AppMessage.webViewDialog(
          context: context,
          url: "https://robomateplus.com/terms_and_conditions/robomate_plus/",
          webViewController: _webViewController,
          buttonName: "I Agree, Conditions",
          barrierDismissible: false,
          onPressedCallback: () async {
            await registerDevice();
            await getAndSaveConfiguration();
          });
    });
  }

  Future<void> handleOnlineVia() async {
    showLoader(context);
    if (isConnectionAvailable) {
      await _homeBloc.getCoursePath().then((value) async {
        if (value) {
          await hideLoader(context);
          _homeBloc.insertColumnInCourseDB();
          await getAndSaveConfiguration();
          Map<String, dynamic> afEventValue = {
            "af_customer_user_id": pref.userModel?.userCode ?? ""
          };
          Map<String, dynamic> eventValue = {
            "af_customer_user_id": pref.userModel?.userCode ?? ""
          };

          Utils.AFLogEvent("af_login", afEventValue);
          Utils.FALogEvent("login", eventValue);
          Utils.FLlogEvent("login", eventValue);

          pref.isLoggedIn = true;
          Navigator.of(context)
              .pushNamedAndRemoveUntil(Routes.homeScreen, (r) => false);
        }
      });
    } else {
      hideLoader(context);
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  Future<void> _openSDFilePicker() async {
    String filePath = '';
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    if (result != null) {
      filePath = result.files.single.path!;

      if (filePath.contains(MtConstants.externalSDCardLocName)) {
        String sdcardPath =
            '${filePath.substring(0, filePath.lastIndexOf('/'))}/${MtConstants.rootFolderName}';

        pref.sdcardLocation = sdcardPath;
        pref.sdCartLocation = true;
        AppMessage.successMessage(
            "Your SD card path has been successfully updated.");
      } else {
        AppMessage.errorMessage("Unable to find sdcard location.");
      }
    } else {
      AppMessage.errorMessage("Unable to find sdcard location.");
    }
  }

  Future<void> updateCheck() async {
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable) {
        if (info.immediateUpdateAllowed) {
          await InAppUpdate.performImmediateUpdate().then((result) {
            if (result == AppUpdateResult.userDeniedUpdate) {
              _showUpdateDeniedDialog(context);
            } else if (result == AppUpdateResult.inAppUpdateFailed) {
              _showUpdateDeniedDialog(context);
            }
          }).catchError((e) {
            //     _showUpdateDeniedDialog(context);
          });
        }
      }
    } catch (e) {
      print("Failed to check for updates: ${e.toString()}");
      //    _showUpdateDeniedDialog(context);
    }
  }

  void _showUpdateDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Update Available'),
          content: const Text(
              'To continue to use the Robomate+ app, you must update your app to the latest version'),
          actions: [
            TextButton(
              child: const Text('Update'),
              onPressed: () {
                updateCheck();
              },
            ),
          ],
        );
      },
    );
  }
}
