import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mtcomman/utils/session_manager.dart';

import '../bloc/auth/register_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_helper.dart';
import 'package:mtcomman/helpers/widgets/app_textfield.dart';
import 'package:mtcomman/helpers/widgets/time_counter/timer_controller.dart';
import 'package:mtcomman/helpers/widgets/time_counter/timer_count_down.dart';
import '../location/LocationService.dart';
import '../routes/routes.dart';
import 'package:mtcomman/utils/utils.dart';

class RegisterScreen extends BasePage {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends BaseState<RegisterScreen> {
  RegisterBloc bloc = RegisterBloc();
  int counter = 0;
  StreamController<int>? events;
  CountdownController countdownController =
      CountdownController(autoStart: true);
  Timer? timer;

  @override
  void initState() {
    bloc.createController();
    super.initState();
  }

  void startTimer() {
    events = StreamController<int>();
    events?.add(10);
    counter = 10;
    if (timer != null) {
      timer!.cancel();
    }
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      (counter > 0) ? counter-- : timer.cancel();
      events?.add(counter);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<RegisterBloc, RegisterState>(
          bloc: bloc,
          builder: (context, state) {
            return Container(
                padding: const EdgeInsets.only(
                    top: 30, left: 25, right: 25, bottom: 20),
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/register_bg.webp"),
                    fit: BoxFit.fill,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    vSpace(5.h),
                    SizedBox(
                      height: 10.h,
                      child: Image.asset("assets/icons/ic_logo.webp"),
                    ),
                    vSpace(3.h),
                    buildCardWidget(state),
                    const Spacer(),
                    buildVersionNumber()
                  ],
                ));
          }),
    );
  }

  Column buildVersionNumber() {
    return Column(children: [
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
    ]);
  }

  Widget buildCardWidget(RegisterState state) {
    return Card(
      elevation: 3,
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("You are one step away to access Robomate+",
                style: const PoppinsTextStyle.medium().size14()),
            vSpace(1.h),
            RegisterTextField(
              controller: bloc.userNameController,
              keyboardType: TextInputType.text,
              hintText: 'Full Name',
            ),
            vSpace(1.h),
            RegisterTextField(
              controller: bloc.emailController,
              keyboardType: TextInputType.emailAddress,
              hintText: 'Email ID(Username)',
            ),
            vSpace(1.h),
            RegisterTextField(
              controller: bloc.passwordController,
              keyboardType: TextInputType.text,
              obscureText: true,
              hintText: 'Password',
            ),
            vSpace(1.h),
            RegisterTextField(
              controller: bloc.mobileNumberController,
              keyboardType: TextInputType.number,
              hintText: 'Mobile number',
              isPrefix: true,
            ),
            vSpace(1.h),
            buildPromoCode(),
            vSpace(1.h),
            buildRegisterButton(state),
            vSpace(1.h),
            buildTermsAndConditionWidget(),
            vSpace(2.h),
            InkWell(
              onTap: () {
                Navigator.pop(context);
              },
              child: Text("Already registered? Login .",
                  style: PoppinsTextStyle.regular(color: Colors.red.shade700)),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildPromoCode() {
    return bloc.promoCodeEnable
        ? RegisterTextField(
            controller: bloc.promoCodeController,
            keyboardType: TextInputType.text,
            hintText: 'Promo Code',
          )
        : InkWell(
            onTap: () {
              bloc.enablePromoCode();
            },
            child: Text("Tap to Enter Promo Code(optional)",
                style: const PoppinsTextStyle.regular().size14()));
  }

  Widget buildRegisterButton(RegisterState state) {
    return OutlinedButton(
      onPressed:
          state.status == RegisterStatus.valid ? handleVerifyAndRegister : null,
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5.0),
        ),
        side: const BorderSide(width: 1, color: createAccountButtonColor),
      ),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 10),
        child: Text(
          "Verify & Register",
          style: TextStyle(
              fontWeight: FontWeight.bold, color: createAccountButtonColor),
        ),
      ),
    );
  }

  Widget buildTermsAndConditionWidget() {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
              text: 'By clicking on \'Verify & Register\', You agree with the ',
              style:
                  const PoppinsTextStyle.regular(color: Colors.black).size14()),
          TextSpan(
            text: 'Privacy Policy Terms and Conditions.',
            style: const PoppinsTextStyle.regular(color: Colors.green),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                Navigator.of(context).pushNamed(Routes.prpoWebViewScreen,
                    arguments: {
                      'url': 'https://roboestore.com/PrivacyPolicy.html',
                      'title': 'Privacy Policy'
                    });
              },
          ),
        ],
      ),
    );
  }

  showOTPDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return BlocBuilder<RegisterBloc, RegisterState>(
            bloc: bloc,
            builder: (context, state) {
              return AlertDialog(
                  content: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text("One Time Password(OTP)",
                          style: const PoppinsTextStyle.regular(
                                  color: Colors.black)
                              .size14()),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.cancel_outlined),
                        iconSize: 3.5.h,
                      )
                    ],
                  ),
                  Text("Sit back and Relax! while we verify your mobile No.",
                      style: const PoppinsTextStyle.regular(color: Colors.black)
                          .size14()),
                  vSpace(2.h),
                  buildOTPTimerWidget(),
                  vSpace(2.h),
                  Text(
                      "Enter the OTP below,if we fail to detect the SMS automatically. Your OTP is valid for 2 hours.",
                      style: const PoppinsTextStyle.regular(color: Colors.black)
                          .size14()),
                  vSpace(2.h),
                  buildOTPVerifyRow(state),
                  vSpace(2.h),
                  Text(
                      "If you don't receive OTP on SMS then tap on 'Resend OTP'.",
                      style:
                          const PoppinsTextStyle.regular(color: Colors.black54)
                              .size14()),
                  vSpace(2.h),
                  buildResendButtonWidget(),
                ],
              ));
            });
        //    );
      },
    ).then((value) {
      bloc.disableResendOTPButton();
    });
  }

  Widget buildResendButtonWidget() {
    return ElevatedButton(
      onPressed: bloc.resendOTPEnable ? handleResendOTP : null,
      style: ElevatedButton.styleFrom(
        textStyle:
            const PoppinsTextStyle.semiBold(color: Colors.white).size14(),
        backgroundColor: resendButtonColor,
        disabledBackgroundColor: resendButtonDisableColor,
        foregroundColor: Colors.white,
        disabledForegroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
      ),
      child: const Text("Resend OTP"),
    );
  }

  Row buildOTPVerifyRow(RegisterState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: RegisterTextField(
              controller: bloc.otpController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              hintText: "Enter OTP"),
        ),
        MaterialButton(
          onPressed:
              state.status == RegisterStatus.valid ? handleVerifyOTP : null,
          color: Colors.blueAccent,
          disabledColor: Colors.blueAccent.shade200,
          disabledTextColor: Colors.white,
          textColor: Colors.white,
          height: 3.5.h,
          child: const Text("Verify"),
        )
      ],
    );
  }

  Widget buildOTPTimerWidget() {
    return Countdown(
      seconds: bloc.timerCount,
      build: (BuildContext context, double time) => RichText(
        text: TextSpan(
          children: [
            TextSpan(
                text: "00:${time.toInt()} ",
                style:
                    const PoppinsTextStyle.bold(color: Colors.green).size22()),
            TextSpan(
                text: "Secs",
                style: const PoppinsTextStyle.semiBold(color: Colors.green)
                    .size20()),
          ],
        ),
      ),
      interval: const Duration(seconds: 1),
      onFinished: () {
        bloc.enableResendButton();
        countdownController.onPause!();
      },
      controller: countdownController,
    );
  }

  Future<void> handleVerifyAndRegister() async {
     var fullName=bloc.userNameController?.text??"";
      var emailId=bloc.emailController?.text;
    Map<String,dynamic> afEventValue = {"FullName" :"xx${fullName.substring(2)}","Email_id":"xxxx${emailId?.substring(4)}"};
    Utils.AFLogEvent("Signup_Mobile_Initiated", afEventValue);
    Utils.FALogEvent("Signup_Mobile_Initiated", afEventValue);
    showLoader(context);
    await registerDevice();
    await userAuthByDeviceId();
    await bloc.generateOTP().then((value) async {
      hideLoader(context);

      Map<String,dynamic> otpEventValue = {"user_email":"xxxx${emailId?.substring(4)}"};
      Utils.AFLogEvent("otp_generated", otpEventValue);
      Utils.FALogEvent("otp_generated", otpEventValue);

      if (value) {
        showOTPDialog();
      }
    }, onError: (error) {
      hideLoader(context);
    });
  }

  Future<void> registerDevice() async {
    await bloc.requestDeviceRegistration().then((value) async {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
    });
  }

  Future<void> userAuthByDeviceId() async {
    return await bloc.userAuthByDeviceId(pref.deviceCode).then((value) async {
      hideLoader(context);
    }, onError: (error) {
      hideLoader(context);
    });
  }

  handleResendOTP() async {
    await bloc.resendOTP();
    countdownController.onRestart!();
  }

  handleVerifyOTP() async {
    showLoader(context);
    Map<String,dynamic> eventValue = {"af_customer_user_id" :pref.userModel?.userCode??""};
    Utils.AFLogEvent("af_login", eventValue);
    Utils.FALogEvent("login", eventValue);


    await bloc.verifyOTP().then((value) {
      hideLoader(context);
      bloc.registerUser().then((value) async {
        var singInSuccess = await bloc.onSignInRequest();
        if (singInSuccess) {
           try {
             DateTime currentDate = DateTime.now();
             int currentTimeMillis = currentDate.millisecondsSinceEpoch;
          var mobileNumber=bloc.mobileNumberController.text;
          var emailId=bloc.emailController.text;
          var fullName=bloc.userNameController.text;
             String currentTimeString = currentDate.toString();
             LocationService lService = LocationService();
             final List<Locale> systemLocales = WidgetsBinding.instance.window.locales;
             String? countryCode = systemLocales.first.countryCode;
             var cityName = lService.getLocation();

             Map<String, dynamic> afEventValue = {
               "User_login_time": currentTimeString,
             "FullName" :"xx${fullName.substring(2)}",
             "Email_id":"xxxx${emailId?.substring(4)}",
               "Country_Code":countryCode,
               "Mobile_no":"xxxx${mobileNumber.substring(4)}",
               "Promo_code":bloc.promoCodeController.text,
               "OTP_verified": isEmpty(bloc.otpController.text)?"No":"Yes",
               "User_login_time":currentTimeString,
               "af_registration_method": "Mobile Number",
               "af_city":cityName,
               "af_customer_user_id":SessionManager.instance.userModel.userCode
             };

             Map<String, dynamic> eventValue = {
               "User_login_time": currentTimeString,
               "FullName" :"xx${fullName.substring(2)}",
               "Email_id":"xxxx${emailId?.substring(4)}",
               "Country_Code":countryCode,
               "Mobile_no":"xxxx${mobileNumber.substring(4)}",
               "OTP_verified": isEmpty(bloc.otpController.text)?"No":"Yes",
               "User_login_time":currentTimeString,
               "registration_method": "Mobile Number",
               "customer_user_id":SessionManager.instance.userModel.userCode

        };

             Utils.AFLogEvent("af_complete_registration", afEventValue);
             Utils.FALogEvent("complete_registration", eventValue);
             Utils.FLlogEvent("complete_registration", eventValue);

           }catch(e)
        {

        }
          Future.wait([bloc.getUserDetails(), bloc.getAllLMSCourseList()])
              .then((results) => {
                    if (results.first && results.last)
                      {
                        Navigator.pop(context),
                        Navigator.of(context).pushNamedAndRemoveUntil(
                            Routes.lmsCategoryScreen, (r) => false)
                      }
                  });
        }
      });
    }, onError: (error) {
      hideLoader(context);
    });
  }
}
