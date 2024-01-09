import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../bloc/signIn/password_bloc.dart';
import '../helpers/app_common.dart';
import '../helpers/app_message.dart';

class ForgotPasswordScreen extends BasePage {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends BaseState<ForgotPasswordScreen> {
  PasswordBloc bloc = PasswordBloc();

  @override
  void initState() {
    bloc.createController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: BlocBuilder<PasswordBloc, PasswordState>(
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
                  buildLoginButton(state),
                ],
              );
            }));
  }

  Widget buildTopWidget() {
    return Container(
      height: 50.h,
      color: redDarkColor,
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        vSpace(2.h),
        SizedBox(
          height: 13.h,
          child: Image.asset("assets/icons/ic_lock.png"),
        ),
        vSpace(6.h),
        Text("Forgot Password",
            style:
                const PoppinsTextStyle.semiBold(color: Colors.white).size22()),
        vSpace(5.h),
        Container(
          height: 6.h,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
              borderRadius: const BorderRadius.all(Radius.circular(20)),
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
                    hintStyle: const PoppinsTextStyle.semiBold().size14(),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16.0, vertical: 14.0),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                  ),
                  style: const PoppinsTextStyle.semiBold().size14(),
                ),
              ),
            ],
          ),
        )
      ]),
    );
  }

  Widget buildBottomWidget() {
    return Container(
      height: 50.h,
      color: Colors.white,
    );
  }

  Widget buildLoginButton(PasswordState state) {
    return Positioned(
      child: Center(
        child: ElevatedButton(
          onPressed:
              state.status == PasswordStatus.valid ? handleContinue : null,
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
          child: const Text(
            "Reset Password",
          ),
        ),
      ),
    );

    return Positioned(
      child: Center(
        child: MaterialButton(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
          ),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 50),
          onPressed: state.status == PasswordStatus.valid ? handleReset : null,
          disabledColor: loginButtonDisableColor,
          color: loginButtonColor,
          textColor: Colors.white,
          child: Text(
            "Reset Password",
            style:
                const PoppinsTextStyle.semiBold(color: Colors.white).size16(),
          ),
        ),
      ),
    );
  }

  Future<void> handleReset() async {
    if (pref.deviceCode != null) {
      showLoader(context);
      await bloc.userAuthByDeviceId(pref.deviceCode).then((value) async {
        if (value) {
          bloc.forgotPassword().then((value) async {
            hideLoader(context);
          }, onError: (error) {
            hideLoader(context);
            AppMessage.errorMessage(error);
          });
        }
      }, onError: (error) {
        hideLoader(context);
        AppMessage.errorMessage(error);
      });
    }
  }
}
