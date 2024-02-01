import 'package:blur/blur.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:simple_circular_progress_bar/simple_circular_progress_bar.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../bloc/book_bloc.dart';
import '../../helpers/app_common.dart';
import '../../models/book_list_DB_model.dart';
import '../../models/toc_item_DB_model.dart';
import '../widgets/custome_silver_delegate.dart';

class BookOverViewScreen extends BasePage {
  const BookOverViewScreen({super.key});

  @override
  State<BookOverViewScreen> createState() => _BookOverViewState();
}

class _BookOverViewState extends BaseState<BookOverViewScreen> {
  late BookBloc _bloc;
  BooksModel? bookItem;
  late List<TocItemDBModel> bookTocList;
  late ScrollController _scrollController;
  late ValueNotifier<double> valueNotifier;

  @override
  void initState() {
    _bloc = context.read<BookBloc>();
    _scrollController = ScrollController();
    valueNotifier = ValueNotifier(0.0);
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final arg = context.arguments as Map;
    bookItem = arg['bookItem'];
    bookTocList = arg['bookTocList'];
    AppLogger.log("bookTocList  : ${bookTocList?.length}");
    getDownloadBookFromFile(bookItem?.bookWebid, bookItem?.dburl);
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
              appBar: AppBar(
                shadowColor: darkPinkColor,
                elevation: 0,
                backgroundColor: darkPinkColor,
                leading: IconButton(
                  icon:
                      const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                  onPressed: () {
                    bool value = state.isDownloading;
                    if (!value) {
                      Navigator.pop(context);
                    }
                  },
                ),
                title: Text(
                  "OverView",
                  style: const PoppinsTextStyle.semiBold(color: Colors.white)
                      .size16(),
                ),
              ),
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
                  itemCount: bookTocList?.length,
                  itemBuilder: (context, index) {
                    return buildTocItem(bookTocList!.elementAt(index), index);
                  },
                ),
              ),
            ),
          );
        });
  }

  Widget buildHeader(BookState state) {
    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        Blur(
          blur: 7,
          blurColor: Colors.grey.shade500,
          child: Container(
            height: 20.h,
            decoration: BoxDecoration(
                image: DecorationImage(
              image: NetworkImage("${bookItem?.baseurl}${bookItem?.thumbnail}"),
              fit: BoxFit.fill,
            )),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              state.isDownloading || !state.isFileAvailable!
                  ? buildDisableDownload(state)
                  : buildEnableDownload(),
              hSpace(2.h),
              buildBookDetails()
            ],
          ),
        )
      ],
    );
  }

  Widget buildDisableDownload(BookState state) {
    return Material(
      elevation: 2,
      child: Stack(
        children: [
          Blur(
            blur: 0.5,
            blurColor: Colors.white54,
            child: Image.network(
              "${bookItem?.baseurl}${bookItem?.thumbnail}",
              width: 25.w,
              height: 17.h,
              fit: BoxFit.fill,
            ),
          ),
          Positioned.fill(
            child: Center(
              child: InkWell(
                onTap: () {
                  downloadStart(
                      bookItem?.baseurl, bookItem?.dburl, bookItem?.bookWebid);
                },
                child: Container(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      SimpleCircularProgressBar(
                        valueNotifier: valueNotifier,
                        progressStrokeWidth: 6,
                        backStrokeWidth: 6,
                        mergeMode: true,
                        onGetText: (value) {
                          return state.status == BookStatus.valid &&
                                  state.bookDownloadValue! > 0
                              ? buildDownloadStart(value)
                              : buildDownloadStop();
                        },
                        progressColors: [Colors.green.shade700],
                        backColor: Colors.black.withOpacity(0.2),
                      ),
                      state.status == BookStatus.valid &&
                              state.bookDownloadValue! > 0
                          ? Text(
                              "Is Downloading",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const PoppinsTextStyle.bold(
                                      color: Colors.black54)
                                  .size12(),
                            )
                          : Spacer()
                    ],
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget buildEnableDownload() {
    return Material(
      elevation: 2,
      child: InkWell(
        onTap: () {},
        child: Image.network(
          "${bookItem?.baseurl}${bookItem?.thumbnail}",
          width: 25.w,
          height: 17.h,
          fit: BoxFit.fill,
        ),
      ),
    );
  }

  Text buildDownloadStop() {
    return const Text(
      "D",
      style: TextStyle(
          fontFamily: "Robo",
          fontSize: 40,
          color: Colors.black54,
          fontWeight: FontWeight.bold),
    );
  }

  Text buildDownloadStart(double value) {
    return Text(
      value.toInt().toString(),
      style: const PoppinsTextStyle.bold().size16(),
    );
  }

  Widget buildTocItem(TocItemDBModel tocItem, int index) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      child: Row(children: [
        Expanded(
          flex: 6,
          child: Text(
            "${index}  ${tocItem.title.toString()}",
            style: PoppinsTextStyle.medium(
              color: Colors.grey.shade900,
            ).size14(),
          ),
        ),
        Expanded(flex: 1, child: Text("0%")),
        Expanded(flex: 1, child: Text("0:00"))
      ]),
    );
  }

  Widget buildBookDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 60.w,
          child: Text(
            bookItem!.name.toString(),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
            style: PoppinsTextStyle.bold(color: Colors.white).size16(),
          ),
        ),
        vSpace(1.h),
        SizedBox(
          width: 40.w,
          child: Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: 0,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.pink),
                  color: Colors.pink,
                  backgroundColor: Colors.pinkAccent.shade100,
                  semanticsLabel: 'Linear progress indicator',
                ),
              ),
              hSpace(2.w),
              Text(
                "0.0%",
                style: PoppinsTextStyle.medium(color: Colors.grey).size14(),
              )
            ],
          ),
        ),
        vSpace(1.h),
        Text(
          "00:00:00  (hh:mm:ss)",
          style: PoppinsTextStyle.medium(color: Colors.white).size14(),
        ),
        vSpace(1.h),
        Text(
          "Pages ${bookItem?.totalpages.toString()}",
          style: PoppinsTextStyle.medium(color: Colors.white).size14(),
        )
      ],
    );
  }

  downloadStart(String? baseUrl, String? bookWebid, String? fileName) async {
    var url = "$baseUrl$bookWebid";
    AppLogger.log("downloadStart url :${url}");
    AppLogger.log("downloadStart fileName :${fileName}");
    var status = await Permission.mediaLibrary.request();

    if (status.isGranted) {
      _bloc.downloading(url, fileName, bookWebid!);
    } else {
      AppMessage.errorMessage("Please enable the Permission");
    }
  }

  getDownloadBookFromFile(String? fileName, String? zipFileName) {
    _bloc.getDownloadBookFromFile(fileName, zipFileName);
  }
}
