import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/home_bloc.dart';
import 'package:robomate/cubits/home_screen_cubit/home_screen_cubit.dart';
import 'package:robomate/cubits/user_details_cubit/user_details_cubit_cubit.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/routes/routes.dart';
import 'package:robomate/ui/drawer_screen.dart';
import 'package:robomate/ui/widgets/banner_view.dart';
import 'package:robomate/ui/widgets/live_status_screen.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:sprintf/sprintf.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen2 extends BasePage {
  const HomeScreen2({Key? key}) : super(key: key);

  @override
  State<HomeScreen2> createState() => _HomeScreen2State();
}

class _HomeScreen2State extends BaseState<HomeScreen2>
    with WidgetsBindingObserver {
  HomeBloc _bloc = HomeBloc();
  late HomeScreenCubit _homeScreenCubit;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<HomeBloc>();
    _homeScreenCubit = HomeScreenCubit();
    WidgetsBinding.instance.addObserver(this);
    context.read<UserDetailsCubit>().getUserDetails();
    _homeScreenCubit.getProductBanner();
    _homeScreenCubit.callSyncSettingService();
    _homeScreenCubit.getContentRatingAndTestRanking(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<UserDetailsCubit>().getUserDetails();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar(context),
      drawer: AppDrawer(mContext: context),
      body: SingleChildScrollView(
        child: Column(
          children: [
            BlocBuilder<HomeScreenCubit, HomeScreenState>(
              bloc: _homeScreenCubit,
              builder: (context, state) {
                return buildCourseContainer(state);
              },
            ),
            BlocBuilder(
              bloc: _homeScreenCubit,
              buildWhen: (prev, current) => prev is BannerPicsInitState,
              builder: (context, state) {
                print(state);
                if (state is BannerPicsState) {
                  return BannerView(banners: state.response.banner!);
                } else {
                  return Skeletonizer(
                    enabled: true,
                    child: Container(
                      height: AppHelper.instance.isTablet(context) ? 33.h : 200,
                      margin: const EdgeInsets.symmetric(horizontal: 0.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(0.0),
                        image: DecorationImage(
                          fit: AppHelper.instance.isTablet(context)
                              ? BoxFit.contain
                              : BoxFit.cover,
                          image:
                              const AssetImage("assets/images/ic_banner_1.jpeg")
                                  as ImageProvider,
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widgets
  PreferredSizeWidget appBar(BuildContext context) {
    return AppBar(
      backgroundColor: primaryColor,
      title: GestureDetector(
        onTap: () {
          showDialog(
            context: context,
            builder: (context) {
              return const LiveStatusScreen();
            },
          );
        },
        child: Container(
          margin: const EdgeInsets.all(10),
          child: Stack(
            children: [
              Image.asset(
                'assets/icons/ic_logo.webp',
              ),
              Positioned(
                top: 0,
                right: 15,
                child: Image.asset(
                  "assets/images/gif/live_status.gif",
                  key: UniqueKey(),
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      ),
      centerTitle: true,
      actions: [
        Stack(
          children: [
            IconButton(
              onPressed: () => handleSyncActionBar(),
              icon: const Icon(
                Icons.cloud_sync,
                color: Colors.white,
              ),
            ),
            BlocBuilder<HomeScreenCubit, HomeScreenState>(
              bloc: _homeScreenCubit,
              builder: (context, state) {
                if (state is SyncDataState) {
                  return Positioned(
                    top: 0,
                    right: 15,
                    child: Container(
                      // color: Colors.green,
                      width: 13,
                      height: 13,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        border: Border.all(
                          color: Colors.green,
                        ),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(20),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          state.syncCount,
                          style:
                              const PoppinsTextStyle.medium(color: Colors.white)
                                  .size12(),
                        ),
                      ),
                    ),
                  );
                } else {
                  return const SizedBox.shrink();
                }
              },
            )
          ],
        ),
      ],
    );
  }

  Widget buildCourseContainer(HomeScreenState state) {
    final currentCourse = SessionManager.instance.selectedProduct;
    return BlocBuilder<HomeScreenCubit, HomeScreenState>(
      bloc: _homeScreenCubit,
      buildWhen: (prev, current) => prev is SubscriptionDetailsInitState,
      builder: (context, state) {
        print(state);
        return InkWell(
          onTap: () async {
            final result = await Navigator.pushNamed(
                context, Routes.subscribedCourseScreen);
            // AppLogger.log("back navigation :$result");
            if (result != null && result == true) {
              setState(() {
                // _bloc.getContentRatingAndTestRanking(context);
                // productDownload();
                // checkDatabaseVersion();
              });
            }
          },
          child: Container(
            color: lightYellow,
            child: Row(
              children: [
                Expanded(
                  flex: 6,
                  child: ListTile(
                      dense: true,
                      leading: Text(
                        "Ɣ",
                        style: TextStyle(
                          fontFamily: 'Robo',
                          fontSize: 22.sp,
                          color: brownColor,
                        ),
                      ),
                      title: Text(
                        currentCourse.productName ?? "",
                        style:
                            const PoppinsTextStyle.medium().size15().copyWith(
                                  color: brownColor,
                                ),
                      ),
                      subtitle: Text(
                        // "state.subscriptionRemaining" ?? "",
                        "2 days" ?? "",
                        style: const PoppinsTextStyle.light()
                            .size14()
                            .copyWith(color: brownColor),
                      )),
                ),
                Expanded(
                  flex: 2,
                  // child: state.subscribeButton
                  child: true
                      ? Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: OutlinedButton(
                            onPressed: buyButtonHandled,
                            child: Text(
                              // "state.subscribeButtonText" ?? "N/A",
                              "Buy" ?? "N/A",
                              style: const PoppinsTextStyle.light()
                                  .size14()
                                  .copyWith(color: brownColor),
                            ),
                          ),
                        )
                      : const SizedBox(),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  // Methods
  void checkDatabaseVersion() {}

  productDownload() {
    /*_bloc.checkProductDBExist().then((value) {
      if (value) {
        _bloc.getCoursePath();
      } else {*/
    _bloc.getSubjectList(
        SessionManager.instance.selectedProduct.productCode ?? "");
    // }
    //  });
  }

  void handleSyncActionBar() {
    if (isConnectionAvailable) {
      showLoader(context);
      _bloc.handleSyncActionBar().then((value) {
        hideLoader(context);
        if (value) {
          Navigator.of(context).pushNamed(Routes.synchronizeScreen);
        }
      });
    } else {
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  void makeCall() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: "1800 2100 009",
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }
  }

  void buyButtonHandled() {
    if (_bloc.state.subscribeButtonText?.contains("BUY") ?? true) {
      checkAndOpenStorePage(SessionManager.instance.selectedProduct);
    } else {
      renew(SessionManager.instance.selectedProduct);
    }
  }

  checkAndOpenStorePage(ProductModel? selectedProduct) {
    final appConfi = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfi?.config?.storeUrl?.isNotEmpty == true) {
      url = sprintf(appConfi!.config!.storeUrl.toString(),
          [token, selectedProduct?.courseCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$s",
          [token, selectedProduct?.courseCode]);
    }
    goToStorePage(url);
    AppLogger.log("checkAndOpenStorePage url  : $url");
  }

  renew(ProductModel? selectedProduct) {
    final appConfig = pref.appConfiguration;
    String? token = pref.token;
    String? url = '';
    if (appConfig?.config?.storeUrlRenew?.isNotEmpty == true) {
      url = sprintf(appConfig!.config!.storeUrlRenew.toString(),
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    } else {
      url = sprintf(
          "http://roboestore.robomateplus.com/default.aspx?Token=%1\$s&CI=%2\$sPC=%3\$s",
          [token, selectedProduct?.courseCode, selectedProduct?.productCode]);
    }
    goToStorePage(url);
    AppLogger.log("renew url  : $url");
  }

  void goToStorePage(String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }
}
