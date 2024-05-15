import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../bloc/auth/signIn_bloc.dart';
import '../bloc/home_bloc.dart';
import '../helpers/widgets/app_textfield.dart';
import '../utils/session_manager.dart';

class SignInScreen extends BasePage {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends BaseState<SignInScreen> {
  final SignInBloc _bloc = SignInBloc();
  final HomeBloc _homeBloc = HomeBloc();
  final WebViewController _webViewController = WebViewController();

  @override
  void initState() {
    super.initState();
    _bloc.createController();
    setupWebController();
    //
    if (pref.deviceCode == null) {
      //todo : delete later
      //  registerDevice();
      //  getAndSaveConfiguration();
      showTermsDialog();
    }
    //getAndSaveConfiguration();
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
                Column(
                  children: [
                    buildTopWidget(state),
                    buildBottomWidget(),
                  ],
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
      padding: const EdgeInsets.all(15),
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
              height: 10,
            ),
          ),
          vSpace(10),
          SignInTextField(
            controller: _bloc.passwordController,
            keyboardType: TextInputType.text,
            obscureText: true,
            labelText: 'Enter Your  password',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_password_prefix.svg",
              height: 10,
            ),
          ),
          vSpace(10),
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

  Future<void> handleLogin() async {
    await signInRequest();
  }

  Future<void> registerDevice() async {
    showLoader(context);
    await _bloc.requestDeviceRegistration().then((value) async {
      AppLogger.d(tag: "kbz.req.device.id" , data: context);
      hideLoader(context);
      //   await signInRequest();
    }, onError: (error) {
      hideLoader(context);
    });
  }

  getAndSaveConfiguration() async {
    showLoader(context);
    await _bloc.getConfiguration().then((value) {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
    });
  }

  Future<void> signInRequest() async {
    showLoader(context);
    await _bloc.onSignInRequest().then((value) async {
      hideLoader(context);
      if (value) {
        await getUserDetails();
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  Future getUserDetails() async {
    showLoader(context);
    await _bloc.getUserDetails();
    try {

      await _bloc.getUserDetails().then((value) async {
      Future.wait([
        _bloc.getUserBatchDetails(),
        _bloc.getUserProductDetails(),
        _bloc.getAllLMSCourseList(),
        _bloc.demoYoutubeVideo(),
      ]).then((results) {
        // if (results.first && results.last) {
          pref.userEmail = _bloc.emailController.text.trim();
          pref.userPassword = _bloc.passwordController.text.trim();

          if (pref.selectedProduct?.productCode?.isNotEmpty == true) {
            pref.isLoggedIn = true;
            _homeBloc.checkProductDBExist().then((value) async {
              AppLogger.log("checkProductDBExist value :$value");
              hideLoader(context);
              if (!value) {
                await _homeBloc.getCoursePath().then((value) {
                  if (value) {
                    _homeBloc.insertColumnInCourseDB();
                    Navigator.of(context).pushNamedAndRemoveUntil(
                        Routes.homeScreen, (r) => false);
                  }
                });
              } else {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(Routes.homeScreen, (r) => false);
              }
            });
          } else {
            hideLoader(context);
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
      // Handle the error here
    }
  }

  void goToTermsAndConditions() {
    Navigator.of(context).pushNamed(Routes.webViewScreen, arguments: {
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
}
