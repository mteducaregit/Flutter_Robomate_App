import 'dart:io';
import 'dart:ui';

import 'package:blur/blur.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import '../../bloc/book_bloc.dart';
import '../../helpers/app_common.dart';
import '../../models/book_list_model.dart';
import '../../models/book_toc_model.dart';
import '../../routes/routes.dart';
import '../../utils/utils.dart';
import '../widgets/custome_silver_delegate.dart';

class BookOverViewScreen extends BasePage {
  Books? bookItem;
  List<Tocitem>? bookTocList;
  BookOverViewScreen({super.key, this.bookItem, this.bookTocList});

  @override
  State<BookOverViewScreen> createState() => _BookOverViewState();
}

class _BookOverViewState extends BaseState<BookOverViewScreen> {
  late BookBloc _bloc;
  Books? bookItem;
  List<Tocitem>? bookTocList;
  late ScrollController _scrollController;
  late ValueNotifier<double> valueNotifier;

  @override
  void initState() {
    _bloc = context.read<BookBloc>();
    _scrollController = ScrollController();
    valueNotifier = ValueNotifier(0.0);
    Future.delayed(const Duration(milliseconds: 10)).then((value) {
      final arg = context.arguments as Map?;
      bookItem = arg?['bookItem'] ?? widget.bookItem;
      bookTocList = arg?['bookTocList'] ?? widget.bookTocList;
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map?;
    bookItem = arg?['bookItem'] ?? widget.bookItem;
    bookTocList = arg?['bookTocList'] ?? widget.bookTocList;
    getDownloadBookFromFile(bookItem?.bookid, bookItem?.dburl);
    return BlocBuilder<BookBloc, BookState>(
        bloc: _bloc,
        builder: (context, state) {
          valueNotifier.value = state.bookDownloadValue!;
          return PopScope(
            canPop: false,
            onPopInvoked: (didPop) async {
              if (didPop) {
                return;
              }
              bool value = state.isDownloading;
              if (!value) {
                Navigator.of(context).pop();
              }
            },
            child: Scaffold(
              appBar: context.deviceType() == ScreenType.mobile
                  ? appBar(state)
                  : null,
              body: NestedScrollView(
                controller: _scrollController,
                headerSliverBuilder:
                    (BuildContext context, bool innerBoxIsScrolled) {
                  return <Widget>[
                    // User information section
                    SliverToBoxAdapter(child: buildHeader(state)),
                    // Tap bar
                    SliverPersistentHeader(
                      delegate:
                          CustomSliverDelegate(), // Your CustomSliverDelegate
                      pinned: true,
                      floating: true,
                    ),
                  ];
                },
                body: ListView.builder(
                  primary: false,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: bookTocList?.length,
                  itemBuilder: (context, index) {
                    return buildTocItem(
                        bookTocList?.elementAt(index), index, state);
                  },
                ),
              ),
            ),
          );
        });
  }

  Widget floatingButton(BookState state) {
    return state.isDownloading || !(state.isFileAvailable ?? false)
        ? downloadButton(state)
        : previewButton();
  }

  Widget downloadButton(BookState state) {
    return InkWell(
      onTap: () async {
        if (state.isDownloading == true) {
          await stopDownloading();
        } else {
          downloadStart(bookItem?.baseurl, bookItem?.dburl, bookItem?.bookid);
        }
      },
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.deepOrange,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 8,
          ),
        ),
        alignment: Alignment.center,
        child: const Text(
          "D", // "D" for download
          style: TextStyle(
            fontFamily: "Robo",
            fontSize: 30,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget previewButton() {
    return InkWell(
      onTap: () {
        goToPdfReaderScreen(bookItem, context, bookTocList?.elementAt(0));
      },
      child: Container(
        width: 70,
        height: 70,
        decoration: BoxDecoration(
          color: Colors.deepOrange,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white,
            width: 8,
          ),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.arrow_forward_ios_outlined, // Book icon for preview
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  appBar(BookState state) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60.0),
      child: Container(
        decoration: BoxDecoration(
          color: darkPinkColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.7),
              spreadRadius: 2,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: AppBar(
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.pink[800],
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () {
              bool value = state.isDownloading;
              if (!value) {
                Navigator.pop(context);
              }
            },
          ),
          title: Text("OverView",
              style: const PoppinsTextStyle.semiBold(color: Colors.white)
                  .size16()),
        ),
      ),
    );
  }
  /*appBar(BookState state) {
    return AppBar(
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.pink[800],
      ),
      shadowColor: darkPinkColor,
      elevation: 5.1,
      backgroundColor: darkPinkColor,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () {
          bool value = state.isDownloading;
          if (!value) {
            Navigator.pop(context);
          }
        },
      ),
      title: Text(
        "OverView",
        style: const PoppinsTextStyle.semiBold(color: Colors.white).size16(),
      ),
    );
  }*/

  Widget buildHeader(BookState state) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Blur(
          blur: 7,
          colorOpacity: 0.2,
          blurColor: Colors.transparent,
          child: Container(
            height: context.deviceType() == ScreenType.mobile ? 20.h : 30.h,
            decoration: BoxDecoration(
              image: DecorationImage(
                image:
                    NetworkImage("${bookItem?.baseurl}${bookItem?.thumbnail}"),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                flightShuttleBuilder: (
                  flightContext,
                  animation,
                  flightDirection,
                  fromHeroContext,
                  toHeroContext,
                ) {
                  switch (flightDirection) {
                    case HeroFlightDirection.push:
                      return Material(
                        color: Colors.transparent,
                        child: ScaleTransition(
                          scale: animation.drive(
                            Tween<double>(
                              begin: 0.0,
                              end: 1.0,
                            ).chain(
                              CurveTween(
                                curve: Curves.fastOutSlowIn,
                              ),
                            ),
                          ),
                          child: toHeroContext.widget,
                        ),
                      );
                    case HeroFlightDirection.pop:
                      return Material(
                        color: Colors.transparent,
                        child: fromHeroContext.widget,
                      );
                  }
                },
                tag: bookItem?.name.toString() ?? "n/a",
                transitionOnUserGestures: true,
                child: state.isDownloading || !(state.isFileAvailable ?? false)
                    ? buildDisableDownload(state)
                    : buildEnableDownload(),
              ),
              hSpace(2.h),
              buildBookDetails(),
            ],
          ),
        ),
        if (context.deviceType() == ScreenType.tablet)
          Padding(
            padding: const EdgeInsets.only(
                left: 650.0, right: 0.0, top: 220.0, bottom: 10.0),
            child: floatingButton(state),
          ),
      ],
    );
  }

  Widget buildDisableDownload(BookState state) {
    bool isTablet = MediaQuery.of(context).size.width >= 600;

    return Material(
      elevation: 0,
      child: Stack(
        children: [
          Blur(
            blur: 0.5,
            blurColor: Colors.transparent,
            child: FadeInImage(
              width: isTablet ? 15.w : 25.w,
              height: isTablet ? 27.h : 17.h,
              fit: BoxFit.fill,
              image: CachedNetworkImageProvider(
                  "${bookItem?.baseurl}${bookItem?.thumbnail}"),
              placeholder:
                  const AssetImage("assets/images/book_placeholder.png"),
              imageErrorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/book_placeholder.png',
                  width: isTablet ? 20.w : 25.w,
                  height: isTablet ? 27.h : 17.h,
                  fit: BoxFit.fill,
                );
              },
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: InkWell(
                  onTap: () async {
                    if (state.isDownloading == true) {
                      await stopDownloading();
                    } else {
                      downloadStart(
                          bookItem?.baseurl, bookItem?.dburl, bookItem?.bookid);
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      if (isTablet)
                        SizedBox(
                          width: 100,
                          height: 150,
                          child: SimpleCircularProgressBar(
                            valueNotifier: valueNotifier,
                            progressStrokeWidth: 6,
                            backStrokeWidth: 6,
                            mergeMode: true,
                            onGetText: (value) {
                              return state.status == BookStatus.valid &&
                                      (state.bookDownloadValue ?? 0) > 0
                                  ? buildDownloadStart(value)
                                  : buildDownloadStop();
                            },
                            progressColors: [Colors.green.shade700],
                            backColor: Colors.black.withOpacity(0.2),
                          ),
                        )
                      else
                        const Spacer(),
                      if (!isTablet)
                        Center(
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width * 0.20,
                            height: MediaQuery.of(context).size.width * 0.20,
                            child: SimpleCircularProgressBar(
                              valueNotifier: valueNotifier,
                              progressStrokeWidth: 6,
                              backStrokeWidth: 6,
                              mergeMode: true,
                              onGetText: (value) {
                                return state.status == BookStatus.valid &&
                                        (state.bookDownloadValue ?? 0) > 0
                                    ? buildDownloadStart(value)
                                    : buildDownloadStop();
                              },
                              progressColors: [Colors.green.shade700],
                              backColor: Colors.black.withOpacity(0.3),
                            ),
                          ),
                        ),
                      if (state.status == BookStatus.valid &&
                          (state.bookDownloadValue ?? 0) > 0)
                        Expanded(
                          child: Text(
                            "Downloading...",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                const PoppinsTextStyle.bold(color: Colors.white)
                                    .size12(),
                          ),
                        )
                      else
                        const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /* Widget buildDisableDownload(BookState state) {
    bool isTablet = MediaQuery.of(context).size.width >= 600;
    return Material(
      elevation: 0,
      child: Stack(
        children: [
          Blur(
            blur: 0.5,
            blurColor: Colors.transparent,
            child: FadeInImage(
              width: isTablet ? 20.w : 25.w,
              height: isTablet ? 27.h : 17.h,
              fit: BoxFit.fill,
              image: CachedNetworkImageProvider(
                  "${bookItem?.baseurl}${bookItem?.thumbnail}"),
              placeholder: AssetImage("assets/images/book_placeholder.png"),
              imageErrorBuilder: (context, error, stackTrace) {
                return Image.asset(
                  'assets/images/book_placeholder.png',
                  width: 25.w,
                  height: 17.h,
                  fit: BoxFit.fill,
                );
              },
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(3),
                child: InkWell(
                  onTap: () async {
                    if (state.isDownloading == true) {
                      await stopDownloading();
                    } else {
                      downloadStart(
                          bookItem?.baseurl, bookItem?.dburl, bookItem?.bookid);
                    }
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      if (context.deviceType() == ScreenType.tablet)
                        SizedBox(
                          width: 100,
                          height: 150,
                          child: SimpleCircularProgressBar(
                            valueNotifier: valueNotifier,
                            progressStrokeWidth: 6,
                            backStrokeWidth: 6,
                            mergeMode: true,
                            onGetText: (value) {
                              return state.status == BookStatus.valid &&
                                      (state.bookDownloadValue ?? 0) > 0
                                  ? buildDownloadStart(value)
                                  : buildDownloadStop();
                            },
                            progressColors: [Colors.green.shade700],
                            backColor: Colors.black.withOpacity(0.2),
                          ),
                        )
                      else
                        Spacer(),
                      Center(
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.25,
                          height: MediaQuery.of(context).size.width * 0.25,
                          child: SimpleCircularProgressBar(
                            valueNotifier: valueNotifier,
                            progressStrokeWidth: 6,
                            backStrokeWidth: 6,
                            mergeMode: true,
                            onGetText: (value) {
                              return state.status == BookStatus.valid &&
                                      (state.bookDownloadValue ?? 0) > 0
                                  ? buildDownloadStart(value)
                                  : buildDownloadStop();
                            },
                            progressColors: [Colors.green.shade700],
                            backColor: Colors.black.withOpacity(0.3),
                          ),
                        ),
                      ),
                      if (state.status == BookStatus.valid &&
                          (state.bookDownloadValue ?? 0) > 0)
                        Flexible(
                          child: Text(
                            "Is Downloading",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const PoppinsTextStyle.bold(
                                    color: Colors.black54)
                                .size12(),
                          ),
                        )
                      else
                        const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }*/

  Widget buildEnableDownload() {
    bool isTablet = MediaQuery.of(context).size.width >= 600;
    return Material(
      elevation: 2,
      child: InkWell(
          onTap: () {
            goToPdfReaderScreen(bookItem, context, bookTocList?.elementAt(0));
          },
          child: FadeInImage(
            width: isTablet ? 15.w : 25.w,
            height: isTablet ? 27.h : 17.h,
            fit: BoxFit.fill,
            image: CachedNetworkImageProvider(
                "${bookItem?.baseurl}${bookItem?.thumbnail}"),
            placeholder: const AssetImage("assets/images/book_placeholder.png"),
            imageErrorBuilder: (context, error, stackTrace) {
              return Image.asset(
                'assets/images/book_placeholder.png',
                width: 25.w,
                height: 17.h,
                fit: BoxFit.fill,
              );
            },
          )),
    );
  }

  Text buildDownloadStop() {
    return const Text(
      "D",
      style: TextStyle(
          fontFamily: "Robo",
          fontSize: 40,
          color: Colors.white,
          fontWeight: FontWeight.bold),
    );
  }

  Text buildDownloadStart(double value) {
    print("-----");
    return Text(
      "${value.toInt().toString()}%",
      //  value.toInt().toString(),
      style:
          const PoppinsTextStyle.bold().size16().copyWith(color: Colors.white),
    );
  }

  Future<void> requestPermissions() async {
    // Request storage permission
    if (await Permission.storage.request().isGranted) {
      print("Storage permission granted");
    } else {
      print("Storage permission denied");
    }
  }

  Widget buildTocItem(Tocitem? tocItem, int index, BookState state) {
    return InkWell(
      onTap: () {
        if (state.isFileAvailable == true) {
          goToPdfReaderScreen(bookItem, context, tocItem);
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 10),
        child: Row(children: [
          Expanded(
            flex: 6,
            child: Text("$index  ${tocItem?.title.toString()}",
                style: TextStyle(
                  fontFamily: "OpenSans",
                  color: Colors.grey.shade900,
                ).size15() /*PoppinsTextStyle.medium(
                color: Colors.grey.shade900,
              ).size14(),*/
                ),
          ),
          Expanded(
              flex: 1,
              child: Text("${tocItem?.completeStatus}%",
                  style: const PoppinsTextStyle.medium().size14())),
          Expanded(
            flex: 1,
            child: Text(
              formattedTime(timeInSecond: tocItem?.totalTimeSpent ?? 0),
              style: const PoppinsTextStyle.medium().size14(),
            ),
          )
        ]),
      ),
    );
  }

  Widget buildBookDetails() {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 60.w,
            child: Text(
              bookItem?.name.toString() ?? "n/a",
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: const PoppinsTextStyle.bold(color: Colors.white).size16(),
            ),
          ),
          vSpace(1.h),
          SizedBox(
            width: context.deviceType() == ScreenType.mobile ? 40.w : 20.w,
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: 0,
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.pink),
                    color: Colors.pink,
                    backgroundColor: Colors.pinkAccent.shade100,
                    semanticsLabel: 'Linear progress indicator',
                  ),
                ),
                hSpace(2.w),
                Text(
                  "${bookItem?.bookCompleteStatus ?? 0}%",
                  style: const PoppinsTextStyle.medium(color: Colors.grey)
                      .size14(),
                )
              ],
            ),
          ),
          vSpace(1.h),
          Text(
            "${formattedTime(timeInSecond: bookItem?.totalTimeSpent ?? 0)}  (hh:mm:ss)",
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          ),
          vSpace(1.h),
          Text(
            "Pages ${bookItem?.totalpages.toString()}",
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          )
        ],
      ),
    );
  }

  String formattedTime({required int timeInSecond}) {
    int sec = timeInSecond % 60;
    int min = (timeInSecond / 60).floor();
    String minute = min.toString().length <= 1 ? "0$min" : "$min";
    String second = sec.toString().length <= 1 ? "0$sec" : "$sec";
    return "$minute : $second";
  }

  Future<void> downloadStart(
      String? baseUrl, String? bookWebid, String? fileName) async {
    var url = "$baseUrl$bookWebid";
    PermissionStatus status;
    if (Platform.isIOS) {
      status = await Permission.storage.status;
      if (!status.isGranted) {
        status = await Permission.storage.request();
      }
    } else {
      status = await Permission.mediaLibrary.request();
    }

    if (status.isGranted) {
      _bloc.downloading(url, fileName, bookWebid!);
    } else if (status.isDenied) {
      AppMessage.errorMessage(
          "Storage permission is required to download the file.");
    } else if (status.isPermanentlyDenied) {
      AppMessage.errorMessage(
          "Permission permanently denied. Please enable it from Settings.");
      Future.delayed(const Duration(milliseconds: 2000), () {
        openAppSettings();
      });
    }
  }

  Future<bool> stopDownloading() async {
    return await _bloc.stopDownloading();
  }

  getDownloadBookFromFile(String? fileName, String? zipFileName) {
    _bloc.getDownloadBookFromFile(fileName, zipFileName);
  }

  goToPdfReaderScreen(
      Books? bookItem, BuildContext context1, Tocitem? tocItem) async {
    String? pdfPath =
        await _bloc.getPdfFileFromBook(bookItem?.bookid, bookItem?.name);
    String? strPasswordFirstPart = bookItem?.name?.replaceAll(" ", "");
    String? passwordFirstPartFinal = strPasswordFirstPart!.length < 6
        ? strPasswordFirstPart
        : strPasswordFirstPart.substring(0, 5);

    String? strPasswordSecondPart = bookItem?.isbn?.replaceAll(" ", "");

    String? passwordSecondPartFinal = strPasswordSecondPart!.length < 6
        ? strPasswordSecondPart
        : strPasswordSecondPart.substring(0, 5);
    String? pdfPassword =
        passwordFirstPartFinal + passwordSecondPartFinal.trim();

    goToPdfScreen(pdfPath, pdfPassword, bookItem, tocItem);
  }

  goToPdfScreen(
      String? pdfPath, String pdfPassword, Books? bookItem, Tocitem? tocItem) {
    var emailId = pref.userEmail;

    Map<String, dynamic> p2eventValue = {
      "af_customer_user_id": pref.userModel?.userCode,
      "user_email": "xxxx${emailId?.substring(4)}",
      "book_name_selected": bookItem?.displayname,
    };
    Utils.FALogEvent("book_selected", p2eventValue);
    Utils.AFLogEvent("book_selected", p2eventValue);

    Navigator.pushNamed(context, Routes.pdfReaderScreen, arguments: {
      "pdfPath": pdfPath,
      "pdfPassword": pdfPassword,
      "bookItem": bookItem,
      "tocId": tocItem?.tocId,
      "currentPosition": tocItem?.startPageNo ?? "0"
    });
  }
}
