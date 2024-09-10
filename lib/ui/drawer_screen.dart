import 'dart:convert';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/ui/widgets/ProfilePic.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:share_plus/share_plus.dart';
import '../helpers/app_common.dart';
import '../helpers/app_message.dart';
import '../routes/routes.dart';
import 'package:dio/src/response.dart';
import 'package:flutter/services.dart';
import '../utils/encryption_manager.dart';
import '../utils/utils.dart';

class AppDrawer extends BasePage {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends BaseState<AppDrawer> {
  late HomeBloc homeBloc;
  late BookBloc bookBloc;
  late UserModel _userModel;

  @override
  void initState() {
    homeBloc = context.read<HomeBloc>();
    bookBloc = context.read<BookBloc>();
    _userModel = SessionManager.instance.userModel;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: 100.h,
            color: primaryColor,
            child: Column(
              children: [
                vSpace(
                  5.h,
                ),
                _profilePic(url: _userModel.profilePic ?? ''),
                vSpace(
                  1.h,
                ),
                Text(
                  "${_userModel.firstName ?? ""} ${_userModel.lastName ?? ""} ",
                  style:
                      const PoppinsTextStyle.semiBold().size16().colorWhite(),
                ),
                Text(
                  'CLASS',
                  style: const PoppinsTextStyle.light().size12().colorWhite(),
                ),
                vSpace(
                  2.h,
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.person_outline,
            ),
            title: const Text('My Profile'),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed(Routes.profileScreen);
            },
          ),
          const ListTile(
            leading: Icon(
              Icons.list,
            ),
            title: Text('Courses'),
          ),
          const ListTile(
            leading: Icon(
              Icons.my_library_books_outlined,
            ),
            title: Text('Test'),
          ),
          InkWell(
            onTap: () {
              getBooks(homeBloc.state);
            },
            child: const ListTile(
              leading: Icon(
                Icons.menu_book_sharp,
              ),
              title: Text('Books'),
            ),
          ),
          InkWell(
            onTap: () {
              handleSynchronize();
              goToSynchronizePage();
            },
            child: const ListTile(
              leading: Icon(
                Icons.cloud_sync,
              ),
              title: Text('Sync Course Data'),
            ),
          ),
          ListTile(
            leading: const Icon(
              Icons.share,
            ),
            title: const Text('Share This App'),
            onTap: () {
              Navigator.pop(context);
              Share.share(
                  'Hey! My personal study coach, Robomate+ free study app, has helped me to improve my scores instantly. I think you should try too. Download the app using my referral code now. \n  http://m.onelink.me/db86e4b9',
                  subject: "Share Robomate+");
            },
          ),
          const ListTile(
            leading: Icon(
              Icons.settings_outlined,
            ),
            title: Text('Content Settings'),
          ),
          const ListTile(
            leading: Icon(
              Icons.read_more,
            ),
            title: Text('About Robomate+'),
          ),
          const Spacer(),
          ListTile(
            title: Text(
              'Privacy Policy',
              style: const PoppinsTextStyle.semiBold()
                  .size14()
                  .colorBlue()
                  .fw500(),
              textAlign: TextAlign.center,
            ),
            onTap: () {
              Navigator.pop(context);
              goToTermsAndConditions();
            },
          ),
          Container(
            width: 70.w,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: ElevatedButton(
              onPressed: () {
                showLogoutAlert();
              },
              style: ElevatedButton.styleFrom(
                textStyle: const PoppinsTextStyle.semiBold(color: Colors.white)
                    .size16(),
                backgroundColor: createAccountButtonColor,
                // Background color
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text("Logout"),
            ),
          ),
          vSpace(10),
        ],
      ),
    );
  }

 Widget _profilePic({required String url}) {
 return ProfilePic(url: url);
  }

  showLogoutAlert() {
    AppMessage.showAlertDialog(
      context,
      title: "Logout",
      content: 'Are you sure you want to logout?',
      positiveButtonText: 'YES',
      negativeButtonText: "NO",
      onPositivePressed: handleLogout,
    );
  }

  handleLogout() async {
    showLoader(context);
    await homeBloc.logout().then((value) {
      hideLoader(context);
      if (value) {
        Map<String,dynamic> eventValue = {};
        Utils.AFLogEvent("logout", eventValue);
        Utils.FALogEvent("logout", eventValue);
        Utils.FLlogEvent("logout", eventValue);

        Navigator.pushNamedAndRemoveUntil(
            context, Routes.loginScreen, (r) => false);
      }
    }, onError: (error) {
      hideLoader(context);
      AppMessage.errorMessage(error);
    });
  }

  Future<void> getBooks(HomeState state) async {
    if (SessionManager.instance.userModel.userCode != null) {
      try {
        showLoader(context);
        await homeBloc.onSignInRequest().then((value) {
          if (value) {
            homeBloc
                .getFreeCourseList(
                    SessionManager.instance.userModel.userCode.toString())
                .then((value) {
              if (value) {
                homeBloc.getBookList().then((value) {
                  if (value) {
                    hideLoader(context);
                    goToBookListPage(pref.selectedCourseCode);
                  }
                });
              }
            });
          }
          hideLoader(context);
        });
      } catch (error) {
        hideLoader(context);
        AppMessage.errorMessage(error.toString());
      }
    }
  }

  void goToBookListPage(String? courseCode) {
    bookBloc.init().then((value) {
      if (context.deviceType() == ScreenType.mobile) {
        Navigator.of(context).pushNamed(Routes.bookListScreen);
      }else
      {
        Navigator.of(context).pushNamed(Routes.bookListTabletScreen);
      }
    });
  }

  void goToSynchronizePage() {
    Navigator.of(context).pushNamed(Routes.synchronizeScreen);
  }

  void goToTermsAndConditions() {
    Navigator.of(context).pushNamed(Routes.webViewScreen, arguments: {
      'url': 'https://roboestore.com/PrivacyPolicy.html',
      'title': 'Privacy Policy'
    });
  }

  void handleSynchronize() async {
    if (SessionManager.instance.selectedProduct.productCode?.isNotEmpty ==
        true) {
      if (isConnectionAvailable == true) {
        showLoader(context);
        await homeBloc.handleSyncDrawer().then((value) {
          if (value) {
            hideLoader(context);
          }
        });
      } else if (SessionManager.instance.selectedProduct.isOnline == true) {
        goToSynchronizePage();
      } else {
        AppMessage.errorMessage("Internet connection unavailable.");
      }
    }
  }


}
