import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/signIn_bloc.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';

class SignInScreen extends BasePage {
  const SignInScreen({Key? key}) : super(key: key);

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends BaseState<SignInScreen> {
  SignInBloc bloc = SignInBloc();

  @override
  void initState() {
    super.initState();
    bloc.createController();
    getAndSaveConfiguration();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: BlocBuilder<SignInBloc, SignInStatus>(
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
                      ),
                    ),
                    vSpace(20),
                    TextFormField(
                      controller: bloc.passwordController,
                      keyboardType: TextInputType.text,
                      decoration: InputDecoration(
                        fillColor: Colors.white,
                        filled: true,
                        hintText: 'Enter password',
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
                      ),
                    ),
                    vSpace(20),
                    RoundRaisedButton(
                      onPressed:
                          state == SignInStatus.invalid ? null : handleContinue,
                      child: const Text("Login"),
                    )
                  ],
                );
              }),
        ),
      ),
    );
  }

  Future<void> handleContinue() async {
    if (kDebugMode) {
      Navigator.of(context).pushReplacementNamed(Routes.homeScreen);
      return;
    }
    if (pref.deviceCode == null) {
      await registerDevice();
    } else {
      await signInRequest();
    }
  }

  Future<void> registerDevice() async {
    showLoader(context);
    await bloc.requestDeviceRegistration().then((value) async {
      hideLoader(context);
      await signInRequest();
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
