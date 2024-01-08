import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/routes/routes.dart';
import '../bloc/signIn/signIn_bloc.dart';
import '../helpers/widgets/app_textfield.dart';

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
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<SignInBloc, SignInState>(
          bloc: bloc,
          builder: (context, state) {
            return Stack(
              children: [
                Column(
                  children: [
                    buildTopWidget(),
                    buildBottomWidget(),
                  ],
                ),
                buildLoginButton(),
              ],
            );
          }),
    );
  }

  Widget buildTopWidget() {
    return Container(
      height: 50.h,
      padding: const EdgeInsets.all(15),
      color: Colors.blue,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          vSpace(5.h),
          SizedBox(
            height: 7.h,
            child: Image.asset("assets/images/ic_logo.webp"),
          ),
          vSpace(3.h),
          Text(
            "User Login",
            style:
                const PoppinsTextStyle.semiBold(color: Colors.white).size18(),
          ),
          vSpace(3.h),
          SignInTextField(
            controller: bloc.emailController,
            keyboardType: TextInputType.emailAddress,
            labelText: 'Enter Your Username/Email ID',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_username_prefix.svg",
              height: 10,
            ),
          ),
          vSpace(10),
          SignInTextField(
            controller: bloc.passwordController,
            keyboardType: TextInputType.text,
            labelText: 'Enter Your  password',
            prefixIcon: SvgPicture.asset(
              "assets/icons/ic_password_prefix.svg",
              height: 10,
            ),
          ),
          CheckboxListTile(
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                "I agree to all the Terms and Conditions",
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              value: bloc.isTermAndCondition,
              onChanged: (bool? newValue) {
                bloc.changeTermsAndCondition(newValue!);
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
          MaterialButton(
            onPressed: () {
              Navigator.of(context).pushNamed(Routes.registerScreen);
            },
            color: const Color(0xFFEF1F57),
            textColor: Colors.white,
            child: Text(
              "I'm new here, create my account",
              style:
                  const PoppinsTextStyle.semiBold(color: Colors.white).size14(),
            ),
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
      vSpace(10),
    ];
  }

  Widget buildLoginButton() {
    return Positioned(
      child: Center(
        child: ElevatedButton(
          onPressed: () {
            handleLogin();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange, // Background color
            foregroundColor: Colors.white, // Text color
            padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 12),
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

  void goToTermsAndConditions() {
    Navigator.of(context).pushNamed(Routes.webViewScreen, arguments: {
      'url': 'https://roboestore.com/PrivacyPolicy.html',
      'title': 'Privacy Policy'
    });
  }
}
