import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/signIn/signIn_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:robomate/bloc/signIn/signIn_bloc.dart';


class SignInScreen extends BasePage {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends BaseState<SignInScreen> {
  SignInBloc bloc = SignInBloc();
  WebViewController webViewController = WebViewController();

  @override
  void initState() {
    super.initState();
    bloc.createController();

    webViewController.enableZoom(false);
    if (pref.deviceCode == null) {
      Future.delayed(Duration(seconds: 2), () {
        showTermAndConditionDialog();
      });
    }
  }

  showTermAndConditionDialog() async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Padding(
              padding: EdgeInsets.all(2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.40,
                    child: WebViewWidget(
                      controller: webViewController
                        ..loadRequest(Uri.parse(
                            "https://roboestore.com/r_policypolicy.html")),
                    ),
                  ),
                  vSpace(MediaQuery.sizeOf(context).height * 0.02),
                  TextButton(
                      onPressed: () async {
                        await registerDevice();
                        await getAndSaveConfiguration();
                        Navigator.pop(context);
                      },
                      child: Text("I Agree, Conditions",
                          style: PoppinsTextStyle.semiBold().size14())),
                ],
              )),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.sizeOf(context).height;
    var width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SingleChildScrollView(

        child: BlocBuilder<SignInBloc, SignInStatus>(

            bloc: bloc,
            builder: (context, state) {
              // showTermAndConditionDialog();
              return Column(
                mainAxisSize: MainAxisSize.max,
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(vertical: 5.0, horizontal: 30.0),
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(
                            "assets/images/LoginScreen_background.png"),
                        fit: BoxFit.cover,
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: BlocBuilder<SignInBloc, SignInState>(
              bloc: bloc,
              builder: (context, state) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 15.h,
                    ),
                    vSpace(40),
                    const Text(
                      "User Login",
                      style: TextStyle(color: Colors.white),
                    ),
                    vSpace(20),
                    TextFormField(
                      controller: bloc.emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: 'Enter email',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 14.0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide:
                              const BorderSide(color: Colors.transparent),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide:
                              const BorderSide(color: Colors.transparent),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.0),
                          borderSide:
                              const BorderSide(color: Colors.transparent),
                        ),
>>>>>>> main
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        vSpace(height * 0.05),
                        Container(
                          height: height * 0.10,
                          child: Image.asset(
                              "assets/images/home_header_logo_mobile.webp"),
                        ),
                        vSpace(height * 0.05),
                        Text(
                          "User Login",
                          style: PoppinsTextStyle.semiBold(color: Colors.white)
                              .size18(),
                        ),
                        vSpace(height * 0.03),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                              border: Border(
                                  bottom:
                                      BorderSide(color: Colors.grey.shade200)),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20)),
                              color: Colors.white),
                          child: Row(
                            children: [
                              SizedBox(
                                  child: SvgPicture.asset(
                                "assets/icons/ic_username_prefix.svg",
                                height: 30,
                              )),
                              hSpace(5),
                              Expanded(
                                child: TextFormField(
                                  controller: bloc.emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    fillColor: Colors.white,
                                    filled: true,
                                    hintText: 'Enter Your Username/Email ID',
                                    hintStyle:
                                        PoppinsTextStyle.semiBold().size14(),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16.0, vertical: 14.0),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: const BorderSide(
                                          color: Colors.transparent),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: const BorderSide(
                                          color: Colors.transparent),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: const BorderSide(
                                          color: Colors.transparent),
                                    ),
                                  ),
                                  style: PoppinsTextStyle.semiBold().size14(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        vSpace(height * 0.02),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                              border: Border(
                                  bottom:
                                      BorderSide(color: Colors.grey.shade200)),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(20)),
                              color: Colors.white),
                          child: Row(
                            children: [
                              SizedBox(
                                  child: SvgPicture.asset(
                                "assets/icons/ic_password_prefix.svg",
                                height: 30,
                              )),
                              hSpace(5),
                              Expanded(
                                child: TextFormField(
                                  obscureText: true,
                                  controller: bloc.passwordController,
                                  keyboardType: TextInputType.text,
                                  decoration: InputDecoration(
                                    fillColor: Colors.white,
                                    filled: true,
                                    hintText: 'Enter Your  password',
                                    hintStyle:
                                        PoppinsTextStyle.semiBold().size14(),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16.0, vertical: 14.0),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: const BorderSide(
                                          color: Colors.transparent),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: const BorderSide(
                                          color: Colors.transparent),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12.0),
                                      borderSide: const BorderSide(
                                          color: Colors.transparent),
                                    ),
                                  ),
                                  style: PoppinsTextStyle.semiBold().size14(),
                                ),
                              ),
                            ],
                          ),
                        ),
                        vSpace(height * 0.025),
                        CheckboxListTile(
                            controlAffinity: ListTileControlAffinity.leading,
                            title: const Text(
                              "I agree to all the Terms and Conditions",
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5)),
                            value: bloc.isTermAndCondition,
                            onChanged: (bool? newValue) async {
                              await bloc.changeTermsAndCondition(newValue!);
                              if (newValue == true) {
                                Navigator.of(context).pushNamed(
                                    Routes.webViewScreen,
                                    arguments: {
                                      'url':
                                          'https://roboestore.com/PrivacyPolicy.html',
                                      'title': 'Privacy Policy'
                                    });
                              }
                            }),
                        vSpace(height * 0.025),
                        MaterialButton(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10, horizontal: 50),
                          onPressed: bloc.isTermAndCondition &&
                                  bloc.emailController.text.isNotEmpty &&
                                  bloc.passwordController.text.isNotEmpty
                              ? handleContinue
                              : null,
                          disabledColor: Colors.orange.shade200,
                          color: Colors.orange,
                          textColor: Colors.white,
                          child: Text(
                            "Login",
                            style:
                                PoppinsTextStyle.semiBold(color: Colors.white)
                                    .size16(),
                          ),
                        ),
                        vSpace(15),
                        InkWell(
                          onTap: () {
                            Navigator.of(context)
                                .pushNamed(Routes.forgotPasswordScreen);
                          },
                          child: Text(
                            "Forgot Password?",
                            style: PoppinsTextStyle.regular(color: Colors.black)
                                .size14(),
                          ),
                        ),
                        vSpace(height * 0.025),
                        MaterialButton(
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed(Routes.registerScreen);
                          },
                          color: Color(0xFFEF1F57),
                          textColor: Colors.white,
                          child: Text(
                            "I'm new here, create my account",
                            style:
                                PoppinsTextStyle.semiBold(color: Colors.white)
                                    .size14(),
                          ),
                        ),
                        vSpace(height * 0.15),
                        Column(
                          children: [
                            RichText(
                              text: TextSpan(
                                style: DefaultTextStyle.of(context).style,
                                children: [
                                  TextSpan(
                                    text: 'Powerd By ',
                                    style: PoppinsTextStyle.regular().size14(),
                                  ),
                                  TextSpan(
                                    text: ' MT Educare',
                                    style: PoppinsTextStyle.semiBold().size14(),
                                  ),
                                ],
                              ),
                            ),
                            vSpace(10),
                            Text("Version 1.0.0",
                                style: PoppinsTextStyle.regular().size14())
                          ],
                        ),
                      ],
                    ),
<<<<<<< HEAD
                  )
                ],
              );
            }),
=======
                    vSpace(20),
                    RoundRaisedButton(
                      onPressed:
                          state.status == SignInStatus.invalid ? null : handleContinue,
                      child: const Text("Login"),
                    )
                  ],
                );
              }),
        ),
>>>>>>> main
      ),
    );
  }

  Future<void> handleContinue() async {
    await signInRequest();
  }

  Future<void> registerDevice() async {
    showLoader(context);
    await bloc.requestDeviceRegistration().then((value) async {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
    });
  }

  getAndSaveConfiguration() async {
    showLoader(context);
    await bloc.getConfiguration().then((value) {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
    });
  }

  Future<void> signInRequest() async {
    showLoader(context);
    await bloc.onSignInRequest().then((value) async {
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
    await bloc.getUserDetails().then((value) async {
      hideLoader(context);
      Future.wait([
        bloc.getUserBatchDetails(),
        bloc.getUserProductDetails(),
      ]).then((results) => {
            if (results.first && results.last)
              {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil(Routes.homeScreen, (r) => false)
              }
          });
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }
}
