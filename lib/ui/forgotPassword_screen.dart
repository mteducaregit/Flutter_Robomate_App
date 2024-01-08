import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

import '../bloc/signIn/password_bloc.dart';
import '../helpers/app_common.dart';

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
    var height = MediaQuery.sizeOf(context).height;
    var width = MediaQuery.sizeOf(context).width;
    return Scaffold(
        resizeToAvoidBottomInset: false,
        body: BlocBuilder<PasswordBloc, FGPasswordInStatus>(
            bloc: bloc,
            builder: (context, state) {
              return Container(
                height: height,
                width: width,
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(
                        "assets/images/forgot_password_bg.png"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  children: [
                    vSpace(height * 0.05),
                    SizedBox(
                      height: height * 0.15,
                      child:
                          Image.asset("assets/images/ic_lock.png"),
                    ),
                    vSpace(height * 0.06),
                    Text("Forgot Password",
                        style: const PoppinsTextStyle.semiBold(color: Colors.white)
                            .size24()),
                    vSpace(height * 0.05),
                    Container(
                      height: height * 0.06,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                          border: Border(
                              bottom: BorderSide(color: Colors.grey.shade200)),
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
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.0),
                                  borderSide: const BorderSide(
                                      color: Colors.transparent),
                                ),
                              ),
                              style: const PoppinsTextStyle.semiBold().size14(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    vSpace(height * 0.075),
                    MaterialButton(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      padding:
                          const EdgeInsets.symmetric(vertical: 10, horizontal: 50),
                      onPressed: state == FGPasswordInStatus.valid
                          ? handleContinue
                          : null,
                      disabledColor: Colors.orange.shade200,
                      color: Colors.orange,
                      textColor: Colors.white,
                      child: Text(
                        "Reset Password",
                        style: PoppinsTextStyle.semiBold(color: Colors.white)
                            .size16(),
                      ),
                    ),
                  ],
                ),
              );
            }));
  }

  Future<void> handleContinue() async {}
}
