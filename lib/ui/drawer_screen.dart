import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';

import '../helpers/app_common.dart';
import '../helpers/app_message.dart';
import '../routes/routes.dart';
import '../utils/session_manager.dart';

class AppDrawer extends BasePage {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends BaseState<AppDrawer> {
  late HomeBloc homeBloc;

  @override
  void initState() {
    homeBloc = context.read<HomeBloc>();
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
                _profilePic(
                  url:
                      'https://c.ndtvimg.com/2021-10/nn6emufo_ms-dhoni-ipl_650x400_07_October_21.jpg?im=FeatureCrop,algorithm=dnn,width=806,height=605',
                ),
                vSpace(
                  1.h,
                ),
                Text(
                  'NAME_ROBOMATE',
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
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.person_outline,
              ),
              title: Text('My Profile'),
            ),
          ),
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.list,
              ),
              title: Text('Courses'),
            ),
          ),
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.my_library_books_outlined,
              ),
              title: Text('Test'),
            ),
          ),
          Flexible(
            child: InkWell(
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
          ),
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.cloud_sync,
              ),
              title: Text('Sync Course Data'),
            ),
          ),
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.share,
              ),
              title: Text('Share This App'),
            ),
          ),
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.settings_outlined,
              ),
              title: Text('Content Settings'),
            ),
          ),
          const Flexible(
            child: ListTile(
              leading: Icon(
                Icons.read_more,
              ),
              title: Text('About Robomate+'),
            ),
          ),
          const Spacer(),
          Flexible(
            child: ListTile(
              title: Text(
                'Privacy Policy',
                style: const PoppinsTextStyle.semiBold()
                    .size12()
                    .colorBlue()
                    .fw500(),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Flexible(
            child: ListTile(
              title:
                  InkWell(onTap: showLogoutAlert, child: const Text('Logout')),
            ),
          ),
          vSpace(
            2.h,
          ),
        ],
      ),
    );
  }

  Widget _profilePic({required String url}) {
    return CircleAvatar(
      radius: 50,
      backgroundImage: CachedNetworkImageProvider(
        url,
      ),
    );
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
                    goToBookListPage(state.selectedProduct?.courseCode);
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
    Navigator.of(context).pushNamed(Routes.bookListScreen,
        arguments: {'courseCode': courseCode});
  }
}
