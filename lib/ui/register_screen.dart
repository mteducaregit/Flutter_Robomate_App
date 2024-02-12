import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth/register_bloc.dart';
import '../helpers/app_common.dart';
import '../helpers/app_helper.dart';
import '../helpers/widgets/app_textfield.dart';
import '../routes/routes.dart';

class RegisterScreen extends BasePage {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends BaseState<RegisterScreen> {
  RegisterBloc bloc = RegisterBloc();

  @override
  void initState() {
    bloc.createController();
    super.initState();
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
      onPressed: state.status == RegisterStatus.valid
          ? handleVerifyAndRegister()
          : null,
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
                Navigator.of(context).pushNamed(Routes.webViewScreen,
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

  handleVerifyAndRegister() async {}
}
