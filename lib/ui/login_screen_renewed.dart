import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:robomate/cubits/login/login_cubit.dart';
import 'package:robomate/cubits/user_details_cubit/user_details_cubit_cubit.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/widgets/progress_indicator.dart';
import 'package:robomate/utils/mt_constants.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../helpers/widgets/app_textfield.dart';
import '../utils/utils.dart';

class LoginScreen extends BasePage {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends BaseState<LoginScreen> {
  String? appName;
  bool termsAndCondtions = false;
  late LoginCubit _loginCubit;
  final WebViewController _webViewController = WebViewController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  late ProgressDialog _progressDialog;
  bool loaderInProgress = false;

  @override
  void initState() {
    super.initState();
    _progressDialog = ProgressDialog(context);
    setupWebController();

    Future.delayed(const Duration(milliseconds: 100)).then((value) async {
      appName = await Utils.initPackageInfo();
    });
    if (pref.deviceCode == null) {
      showTermsDialog();
    }

    if (pref.isFirstOpen == true) {
      Map<String, dynamic> eventValue = {"first_open": "first_open"};
      Utils.AFLogEvent("first_open", eventValue);
      Utils.FALogEvent("first_open", eventValue);
      Utils.FLlogEvent("first_open", eventValue);

      pref.isFirstOpen = false;
    } else {
      setState(() {
        _email.text = pref.userEmail ?? "";
        _password.text = pref.userPassword ?? "";
      });
    }
    _loginCubit = LoginCubit();
    _loginCubit.updateCheck();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _loginCubit.close();
    _webViewController.clearCache();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocListener<LoginCubit, LoginState>(
        bloc: _loginCubit,
        listener: (context, state) async {
          // App update related states
          if (state is AppUpdateCheckFailedState) {
            AppMessage.errorMessage(state.errorMessage);
          }
          if (state is AppUpdateCheckDeniedState) {
            AppMessage.errorMessage("Update Failed");
          }
          if (state is AppUpdateCheckSuccessState) {
            AppMessage.successMessage("App updated successfully!");
          }
          if (state is NoUpdateAvailableState) {
            AppMessage.successMessage("No Update Available");
          }

          // login states
          if (state is LoginInitState) {
            _progressDialog.showAlertDialog();
          }
          if (state is LoginResponeState) {
            await _loginCubit.getUserDetails();

            context.read<UserDetailsCubit>().getUserProductDetails();
            context.read<UserDetailsCubit>().getUserBatchDetails();

            _progressDialog.dimissDialog();
            showSDCardAlert();
            // context.read<LoginCubit>().postLogin();
          }

          if (state is LoginResponeFailedState) {
            _progressDialog.dimissDialog();
            AppMessage.errorMessage(state.errorMessage);
          }
          // if (state is PostLoginStarted) {
          //   _progressDialog.showAlertDialog();
          // }
          // if (state is PostLoginCompleted) {
          //   _progressDialog.dimissDialog();
          // }
        },
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  buildTopWidget(),
                  buildBottomWidget(),
                ],
              ),
            ),
            buildLoginButton(),
          ],
        ),
      ),
    );
  }

  Widget buildTopWidget() {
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
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            labelText: 'Enter Your Username/Email ID',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_username_prefix.svg",
              height: 10,
            ),
          ),
          vSpace(1.h),
          SignInTextField(
            controller: _password,
            keyboardType: TextInputType.text,
            obscureText: true,
            labelText: 'Enter Your  password',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_password_prefix.svg",
              height: 10,
            ),
          ),
          vSpace(1.h),
          CheckboxListTile(
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              "I agree to all the Terms and Conditions",
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            value: termsAndCondtions,
            onChanged: (bool? newValue) {
              setState(() {
                termsAndCondtions = (newValue == true) ? true : false;
              });
              if (newValue == true) {
                goToTermsAndConditions();
              }
            },
          ),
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
              backgroundColor: createAccountButtonColor,
              // Background color
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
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

  Widget buildLoginButton() {
    return Positioned(
      child: Center(
        child: ElevatedButton(
          onPressed: () {
            if (_email.text.isNotEmpty &&
                _password.text.isNotEmpty &&
                termsAndCondtions == true) {
              _loginCubit.login(
                email: _email.text,
                password: _password.text,
              );
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: loginButtonColor,
            foregroundColor: Colors.white,
            disabledBackgroundColor: loginButtonDisableColor,
            disabledForegroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
          child: const Text("Login"),
        ),
      ),
    );
  }

  void setupWebController() {
    _webViewController
      ..enableZoom(false)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => showLoader(context),
          onProgress: (_) => showLoader(context),
          onPageFinished: (_) => hideLoader(context),
          onWebResourceError: (_) => hideLoader(context),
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
          _loginCubit.registerDevice();
          // await getAndSaveConfiguration();
        },
      );
    });
  }

  void goToTermsAndConditions() {
    Navigator.of(context).pushNamed(Routes.webViewScreen, arguments: {
      'url': 'https://roboestore.com/PrivacyPolicy.html',
      'title': 'Privacy Policy'
    });
  }

  void showSDCardAlert() {
    AppMessage.showSDCardAlertWithOutCancel(
      context,
      appName ?? "RobomatePlus",
      () {
        handleOnlineVia();
        // Navigator.pop(context);
      },
      () async {
        await _openSDFilePicker();
        Navigator.pop(context);
      },
    );
  }

  void handleOnlineVia() {
    _progressDialog.showAlertDialog();
    if (isConnectionAvailable) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        Routes.homeScreen2,
        (r) => false,
      );
    } else {
      _progressDialog.dimissDialog();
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
}
