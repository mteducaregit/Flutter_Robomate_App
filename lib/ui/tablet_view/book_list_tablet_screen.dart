import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_intro/flutter_intro.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'package:sprintf/sprintf.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:mtcomman/models/book_category_model.dart';
import 'package:mtcomman/models/book_list_model.dart';
import 'package:mtcomman/models/book_toc_model.dart';
import 'package:mtcomman/models/product_model.dart';
import '../../routes/routes.dart';
import '../book/book_overview_screen.dart';

class BookListTabletScreen extends BasePage {
  const BookListTabletScreen({Key? key}) : super(key: key);

  @override
  State<BookListTabletScreen> createState() => _BookListTabletScreenState();
}

class _BookListTabletScreenState extends BaseState<BookListTabletScreen>
    with TickerProviderStateMixin {
  late BookBloc _bloc;
  bool rendered = false;
  bool canPop = false;

  TabController? _tabController;

  List<Tab> _tabs = [];
  List<BookCategoryModel> _listBookCategory = [];

  int _selectedIndex = 0;
  Books? _lastSavedBook;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<BookBloc>();
    _bloc.createController();
    _listBookCategory = _bloc.state.bookCategorySubject ?? [];
    _tabs = _listBookCategory.map((bookCategory) {
      return Tab(
        child: Text(
          bookCategory.name?.trim() ?? "",
        ),
      );
    }).toList();
    _tabController =
        TabController(length: _tabs.length, vsync: this, initialIndex: 0);
    _tabController?.addListener(_handleTabSelection);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final firstBook = _bloc.state.bookItems?.first;
      if (firstBook != null) {
        saveBookToc(firstBook);
        setState(() {
          _selectedIndex = 0;
        });
      }
    });
  }

  void _handleTabSelection() {
    getBookItemsFromDB(
        _bloc.state.bookCategorySubject
            ?.elementAt(_tabController?.index ?? 0)
            .id,
        _tabController?.index ?? 0);
    setState(() {});
    final firstBook = _bloc.state.bookItems?.first;
    if (firstBook != null) {
      saveBookToc(firstBook);
      setState(() {
        _selectedIndex = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    Intro intro = Intro.of(context);
    bool isOpen = intro.status.isOpen;
    return BlocBuilder<BookBloc, BookState>(
      bloc: _bloc,
      builder: (context, state) {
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
      appBar:
          state.enableSearch ? searchEnableAppBar(state) : disableAppBar(state),
      body: (state.bookItems?.length != null && state.bookItems!.isNotEmpty)
          ? Row(
              children: [
                Expanded(
                  flex: 2,
                  child: ListView.separated(
                      itemCount: state.bookItems?.length ?? 0,
                      itemBuilder: (context, index) {
                        final book = state.bookItems?[index];
                        return bookContainerItems(book!, index);
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const Divider(
                          thickness: 1.5,
                          color: Colors.black54,
                        );
                      }),
                ),
                Expanded(
                    flex: 3,
                    child: BookOverViewScreen(
                        bookItem: state.selectedBookItem,
                        bookTocList: state.bookTocItem))
              ],
            )
          : const Center(child: Text("No eBooks  available")),
      // floatingActionButton: buildBuyNow(),
    );
    //  );
  }

  AppBar searchEnableAppBar(BookState state) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: buildSearchForm(state),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          color: darkPinkColor,
          image: DecorationImage(
            image: AssetImage('assets/images/bg_bookList_header.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(50), // Adjust the height as needed
        child: IntroStepBuilder(
          order: 3,
          overlayBuilder: (params) {
            return buildHelperOverlay(params, _bloc.bookCategoryHelpText);
          },
          builder: (context, key) => _tabBarView(key),
        ),
      ),
      actions: [buildEnableSearchContainer(state)],
    );
  }

  AppBar disableAppBar(BookState state) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        'RoboBooks',
        style: const PoppinsTextStyle.medium(color: Colors.white).size18(),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          color: darkPinkColor,
          image: DecorationImage(
            image: AssetImage('assets/images/bg_bookList_header.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(50), // Adjust the height as needed
        child: IntroStepBuilder(
          order: 3,
          overlayBuilder: (params) {
            return buildHelperOverlay(params, _bloc.bookCategoryHelpText);
          },
          builder: (context, key) => _tabBarView(key),
        ),
      ),
      actions: [buildDisableSearchContainer()],
    );
  }

  PreferredSizeWidget _tabBarView(key) {
    return TabBar(
      key: key,
      unselectedLabelStyle: const TextStyle(fontFamily: "OpenSans")
          .size17()
          .copyWith(color: Colors.white70),
      labelStyle: const PoppinsTextStyle.regular()
          .size17()
          .copyWith(color: Colors.white),
      padding: const EdgeInsets.all(0),
      labelPadding: const EdgeInsets.symmetric(horizontal: 10.0),
      isScrollable: true,
      indicatorColor: Colors.white,
      tabs: _tabs,
      controller: _tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicatorWeight: 5,
    );
  }

  Widget buildEnableSearchContainer(BookState state) {
    return Row(
      children: [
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
        style: const PoppinsTextStyle.semiBold(color: Colors.white).size16(),
      ),
    );
  }

  Widget buildDisableSearchContainer() {
    return Row(
      children: [
        IntroStepBuilder(
          order: 1,
          overlayBuilder: (params) {
            return buildHelperOverlay(params, _bloc.searchHelpText);
          },
          builder: (context, key) => IconButton(
            key: key,
            icon: const Icon(
              Icons.search,
              color: Colors.white,
              size: 25,
            ),
            onPressed: () {
              _bloc.enableSearch(true);
            },
          ),
        ),
        IconButton(
          icon: const Text(
            "ũ",
            style: TextStyle(
                fontFamily: "RoBo", color: Colors.white, fontSize: 25),
          ), //const Icon(Icons.help_outline, color: Colors.white),
          onPressed: () {
            Intro.of(context).start();
          },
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

  Widget bookContainerItems(Books books, int index) {
    var thumNailUrl = "${books.baseurl}${books.thumbnail}";
    bool isSelected = _selectedIndex == index;
    bool isTablet = MediaQuery.of(context).size.width > 600;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedIndex = index;
        });
        saveBookToc(books);
      },
      child: Container(
        color: isTablet && isSelected ? Colors.blue[100] : Colors.transparent,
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
                  fit: BoxFit.fill,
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
                        .size16(),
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
                          "${books.bookCompleteStatus ?? 0}%",
                          style:
                              const PoppinsTextStyle.medium(color: Colors.grey)
                                  .size14(),
                        )
                      ],
                    ),
                  ),
                  vSpace(2.h),
                  Text(
                    "${formatTime(books.totalTimeSpent ?? 0)}  (hh:mm:ss)",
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
          icon: const Text(
            "ũ",
            style: TextStyle(
                fontFamily: "RoBo", color: Colors.white, fontSize: 25),
          ), //const Icon(Icons.help_outline, color: Colors.white),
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
      height: 80.0,
      width: 80.0,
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

  String formatTime(int seconds) {
    return '${(Duration(seconds: seconds))}'.split('.')[0].padLeft(8, '0');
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
  }

  saveBookToc(Books books) async {
    showLoader(context);
    _bloc.saveBookToc(books.bookid!, books.id!).then((value) async {
      hideLoader(context);
      if (value) {
        await _bloc.getBookToc(books).then((value) async {
          if (context.deviceType() == ScreenType.mobile) {
            goToBookOverViewPage(value, books);
          }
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
    AppLogger.log(" goToBookOverViewPage  : ${bookTocList.length}");
    Navigator.of(context).pushNamed(Routes.bookOverViewScreen,
        arguments: {'bookTocList': bookTocList, 'bookItem': bookItem});
  }
}
