import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/ui/signIn_screen.dart';

import '../bloc/signIn_bloc.dart';
import '../helpers/app_common.dart';
import '../routes/routes.dart';

class RegisterScreen extends BasePage {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends BaseState<RegisterScreen> {
  SignInBloc bloc = SignInBloc();
  bool promoCodeEnable = false;
  @override
  void initState() {
    bloc.createController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var height = MediaQuery.sizeOf(context).height;
    var width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: BlocBuilder<SignInBloc, SignInStatus>(
          bloc: bloc,
          builder: (context, state) {
            return Container(
                height: height,
                width: width,
                padding: EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage("assets/images/mobile_registerbg.webp"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      height: height * 0.05,
                      child: Image.asset(
                          "assets/images/home_header_logo_mobile.webp"),
                    ),
                    Card(
                      elevation: 3,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("You are one step away to access Robomate+",
                                style: PoppinsTextStyle.medium().size14()),
                            vSpace(height * 0.01),
                            TextFormField(
                              keyboardType: TextInputType.text,
                              decoration: InputDecoration(
                                hintText: 'Full Name',
                                hintStyle: PoppinsTextStyle.medium().size14(),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade700),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade900),
                                ),
                              ),
                              style: PoppinsTextStyle.medium().size14(),
                            ),
                            vSpace(height * 0.01),
                            TextFormField(
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                hintText: 'Email ID(Username)',
                                hintStyle: PoppinsTextStyle.medium().size14(),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade700),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade900),
                                ),
                              ),
                              style: PoppinsTextStyle.medium().size14(),
                            ),
                            vSpace(height * 0.01),
                            TextFormField(
                              keyboardType: TextInputType.text,
                              obscureText: true,
                              decoration: InputDecoration(
                                hintText: 'Password',
                                hintStyle: PoppinsTextStyle.medium().size14(),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade700),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade900),
                                ),
                              ),
                              style: PoppinsTextStyle.medium().size14(),
                            ),
                            vSpace(height * 0.01),
                            TextFormField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'Mobile',
                                hintStyle: PoppinsTextStyle.medium().size14(),
                                enabledBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade700),
                                ),
                                focusedBorder: UnderlineInputBorder(
                                  borderSide:
                                      BorderSide(color: Colors.yellow.shade900),
                                ),
                                prefix: Text("+91",
                                    style: PoppinsTextStyle.medium().size10()),
                              ),
                              style: PoppinsTextStyle.medium().size14(),
                            ),
                            vSpace(height * 0.01),
                            promoCodeEnable
                                ? TextFormField(
                                    decoration: InputDecoration(
                                      hintText: 'Promo Code',
                                      hintStyle:
                                          PoppinsTextStyle.medium().size14(),
                                      enabledBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.yellow.shade700),
                                      ),
                                      focusedBorder: UnderlineInputBorder(
                                        borderSide: BorderSide(
                                            color: Colors.yellow.shade900),
                                      ),
                                    ),
                                    style: PoppinsTextStyle.medium().size14(),
                                  )
                                : InkWell(
                                    onTap: () {
                                      setState(() {
                                        promoCodeEnable = true;
                                      });
                                    },
                                    child: Text(
                                        "Tap to Enter Promo Code(optional)",
                                        style: PoppinsTextStyle.regular()
                                            .size14())),
                            vSpace(height * 0.01),
                            OutlinedButton(
                              onPressed: () {},
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 30, vertical: 10),
                                child: Text(
                                  "Verify & Register",
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.pink.shade700),
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5.0),
                                ),
                                side: BorderSide(
                                    width: 1, color: Colors.pink.shade700),
                              ),
                            ),
                            vSpace(height * 0.01),
                            /*     Text(
                              'By clicking on \'Verify & Register\', You agree with the',
                              textAlign: TextAlign.center,
                            ),*/
                            RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                      text:
                                          'By clicking on \'Verify & Register\', You agree with the ',
                                      style: PoppinsTextStyle.regular(
                                              color: Colors.black)
                                          .size14()),
                                  TextSpan(
                                    text:
                                        'Privacy Policy Terms and Conditions.',
                                    style: PoppinsTextStyle.regular(
                                        color: Colors.green),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        Navigator.of(context).pushNamed(
                                            Routes.webViewScreen,
                                            arguments: {
                                              'url':
                                                  'https://roboestore.com/PrivacyPolicy.html',
                                              'title': 'Privacy Policy'
                                            });
                                      },
                                  ),
                                ],
                              ),
                            ),
                            vSpace(height * 0.02),
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: Text("Already registed? Login .",
                                  style: PoppinsTextStyle.regular(
                                      color: Colors.red.shade700)),
                            ),

                            /*     TextFormField(
                              controller: bloc.emailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: InputDecoration(
                                fillColor: Colors.transparent,
                                filled: true,
                                hintText: 'Full Name',
                                hintStyle: PoppinsTextStyle.semiBold().size14(),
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

                              ),
                              style: PoppinsTextStyle.semiBold().size14(),
                            ),*/
                          ],
                        ),
                      ),
                    ),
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
                    )
                  ],
                ));
          }),
    );
  }
}
