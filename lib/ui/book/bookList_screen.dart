import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';
import '../../helpers/app_common.dart';
import '../../helpers/app_message.dart';
import '../../models/book_list_model.dart';
import '../../models/book_toc_model.dart';
import '../../models/product_model.dart';
import '../../models/toc_item_DB_model.dart';
import '../../routes/routes.dart';

class BookListScreen extends BasePage {
  const BookListScreen({Key? key}) : super(key: key);

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends BaseState<BookListScreen>
    with TickerProviderStateMixin {
  late BookBloc _bloc;
  bool rendered = false;
  bool canPop = false;
  @override
  void initState() {
    super.initState();
    _bloc = context.read<BookBloc>();
    _bloc.createController();
    init();
  }

  @override
  Widget build(BuildContext context) {
    Intro intro = Intro.of(context);
    bool isOpen = intro.status.isOpen;
    return BlocBuilder<BookBloc, BookState>(
      bloc: _bloc,
      builder: (context, state) {
        AppLogger.log(
            "bookCategorySubjects : ${state.bookCategorySubject?.length}");
        return PopScope(
            canPop: !isOpen || canPop,
            onPopInvoked: (didPop) {
              if (!didPop && isOpen) {
                intro.dispose();
                setState(() {
                  canPop = true;
                });
              }
            },
            child: state.bookCategorySubject?.length != null
                ? buildBookDetails(state)
                : buildEmptyBookCategory());
      },
    );
  }

  Widget buildBookDetails(BookState state) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          Container(
            decoration: const BoxDecoration(
              color: darkPinkColor,
              image: DecorationImage(
                image: AssetImage('assets/images/bg_bookList_header.png'),
                fit: BoxFit.cover,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.only(left: 10, right: 10, top: 50),
              child: Column(
                children: [
                  state.enableSearch
                      ? buildEnableSearchContainer(state)
                      : buildDisableSearchContainer(),
                  const SizedBox(
                    height: 10,
                  ),
                  IntroStepBuilder(
                    order: 3,
                    overlayBuilder: (params) {
                      return buildHelperOverlay(
                          params, _bloc.bookCategoryHelpText);
                    },
                    builder: (context, key) => SizedBox(
                      key: key,
                      height: 5.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: state.bookCategorySubject?.length,
                        itemBuilder: (context, index) {
                          final cate = state.bookCategorySubject![index].name;
                          return subjectListItem(state, cate!, index);
                        },
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
          Expanded(
            child:
                (state.bookItems?.length != null && state.bookItems!.isNotEmpty)
                    ? ListView.separated(
                        itemCount: state.bookItems?.length ?? 0,
                        itemBuilder: (context, index) {
                          final book = state.bookItems?[index];
                          return bookContainerItems(book!);
                        },
                        separatorBuilder: (BuildContext context, int index) {
                          return const Divider(
                            thickness: 1.5,
                            color: Colors.black54,
                          );
                        })
                    : const Center(child: Text("No eBooks  available")),
          )
        ],
      ),
      floatingActionButton: buildBuyNow(),
    );
    //  );
  }

  Widget buildEnableSearchContainer(BookState state) {
    return Row(
      children: [
        Expanded(child: buildSearchForm(state)),
        IconButton(
          icon: const Icon(Icons.help_outline, color: Colors.white),
          onPressed: () {
            Intro.of(context).start();
          },
        )
      ],
    );
  }

  Widget buildSearchForm(BookState state) {
    return IntroStepBuilder(
      order: 4,
      overlayBuilder: (params) {
        return buildHelperOverlay(params, _bloc.searchHelpText);
      },
      builder: (context, key) => TextFormField(
        key: key,
        controller: _bloc.searchController,
        keyboardType: TextInputType.text,
        decoration: InputDecoration(
          fillColor: Colors.transparent,
          filled: true,
          enabledBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey),
          ),
          suffixIcon: IconButton(
              onPressed: () async {
                await _bloc.enableSearch(false);
                await getBookItemsFromDB(
                    state.bookCategorySubject
                        ?.elementAt(state.selectedSubject!)
                        .id,
                    state.selectedSubject!);
              },
              icon: const Icon(Icons.cancel_outlined)),
        ),
        style: const PoppinsTextStyle.semiBold(color: Colors.white).size14(),
      ),
    );
  }

  Widget buildDisableSearchContainer() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        Text(
          'RoboBook',
          style: const PoppinsTextStyle.medium(color: Colors.white).size18(),
        ),
        const Spacer(),
        Row(
          children: [
            IntroStepBuilder(
              order: 1,
              overlayBuilder: (params) {
                return buildHelperOverlay(params, _bloc.searchHelpText);
              },
              builder: (context, key) => IconButton(
                key: key,
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () {
                  _bloc.enableSearch(true);
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.help_outline, color: Colors.white),
              onPressed: () {
                Intro.of(context).start();
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget buildEmptyBookCategory() {
    return Scaffold(
        appBar: buildEmptyAppbar(),
        body: const Center(
          child: Text("No eBooks  available"),
        ));
  }

  Widget bookContainerItems(Books books) {
    var thumNailUrl = "${books.baseurl}${books.thumbnail}";
    AppLogger.log("thumNailUrl : $thumNailUrl");
    return InkWell(
      onTap: () {
        saveBookToc(books);
      },
      child: Container(
        margin: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              flex: 2,
              child: Hero(
                tag: books.name.toString(),
                child: FadeInImage(
                  height: 150,
                  width: 150,
                  image: CachedNetworkImageProvider(thumNailUrl),
                  placeholder: AssetImage("assets/images/book_placeholder.png"),
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/book_placeholder.png',
                      height: 150,
                      width: 150,
                    );
                  },
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(
              width: 10,
            ),
            Flexible(
              flex: 4,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    books.name.toString(),
                    style: const PoppinsTextStyle.bold(color: Colors.black)
                        .size18(),
                  ),
                  vSpace(2.h),
                  SizedBox(
                    width: 40.w,
                    child: Row(
                      children: [
                        Expanded(
                          child: LinearProgressIndicator(
                            value: 0,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                Colors.pink),
                            color: Colors.pink,
                            backgroundColor: Colors.pinkAccent.shade100,
                            semanticsLabel: 'Linear progress indicator',
                          ),
                        ),
                        hSpace(2.w),
                        Text(
                          "0.0%",
                          style:
                              const PoppinsTextStyle.medium(color: Colors.grey)
                                  .size14(),
                        )
                      ],
                    ),
                  ),
                  vSpace(2.h),
                  Text(
                    "00:00:00  (hh:mm:ss)",
                    style: const PoppinsTextStyle.medium().size14(),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget buildEmptyAppbar() {
    return AppBar(
      title: Text(
        'RoboBook',
        style: const PoppinsTextStyle.medium(color: Colors.white).size16(),
      ),
      flexibleSpace: const Image(
        image: AssetImage('assets/images/bg_bookList_header.png'),
        fit: BoxFit.cover,
      ),
      backgroundColor: const Color(0xffC11E54),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.help_outline, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget subjectListItem(BookState state, String categoryName, int index) {
    return Container(
      margin: const EdgeInsets.all(10),
      child: GestureDetector(
        onTap: () {
          getBookItemsFromDB(
              state.bookCategorySubject?.elementAt(index).id, index);
        },
        child: Text(categoryName.toString(),
            style: PoppinsTextStyle.semiBold(
              color:
                  state.selectedSubject == index ? Colors.white : Colors.grey,
            ).size16()),
      ),
    );
  }

  Widget buildBuyNow() {
    return Container(
      height: 75.0,
      width: 75.0,
      color: Colors.transparent,
      child: IntroStepBuilder(
        order: 2,
        overlayBuilder: (params) {
          return buildHelperOverlay(params, _bloc.buyNowHelpText);
        },
        builder: (context, key) => FloatingActionButton(
            key: key,
            onPressed: buyNowTapHandle,
            backgroundColor: redDarkColor,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
            child: Text(
              "BuyNow",
              style:
                  const PoppinsTextStyle.medium(color: Colors.white).size14(),
            )),
      ),
    );
  }

  Widget buildHelperOverlay(StepWidgetParams params, String searchHelpText) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.transparent,
      child: Column(
        children: [
          Text(
            searchHelpText,
            style: const PoppinsTextStyle.medium(color: Colors.white).size14(),
          ),
          Padding(
            padding: const EdgeInsets.only(
              top: 16,
            ),
            child: Row(
              children: [
                IntroButton(
                  onPressed: params.onNext,
                  text: 'Next',
                ),
                const SizedBox(width: 4),
                IntroButton(
                  onPressed: params.onFinish,
                  text: 'Finish',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> init() async {
    await _bloc.init();
  }

  Future<void> getDataFromDB() async {
    try {
      return await _bloc.getCategoryFromDB();
    } catch (error) {
      AppMessage.errorMessage(error.toString());
    }
  }

  Future<void> getBookItemsFromDB(int? categoryId, int index) async {
    try {
      await _bloc.getBookItemFromDB(categoryId, index);
    } catch (error) {
      AppMessage.errorMessage(error.toString());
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

  saveBookToc(Books books) async {
    showLoader(context);
    _bloc.saveBookToc(books.bookid!, books.id!).then((value) async {
      hideLoader(context);
      if (value) {
        await _bloc.getBookToc(books.id!).then((value) async {
          goToBookOverViewPage(value, books);
        });
      }
    });
  }

  buyNowTapHandle() {
    if (pref.subscribeButtonText?.trim().equalsIgnoreCase("BUY") ?? true) {
      checkAndOpenStorePage(SessionManager.instance.selectedProduct);
    } else {
      renew(SessionManager.instance.selectedProduct);
    }
  }

  void goToStorePage(String? url) {
    Navigator.of(context)
        .pushNamed(Routes.appStoreScreen, arguments: {'url': url});
  }

  void goToBookOverViewPage(List<Tocitem> bookTocList, Books bookItem) {
    Navigator.of(context).pushNamed(Routes.bookOverViewScreen,
        arguments: {'bookTocList': bookTocList, 'bookItem': bookItem});
  }
}
