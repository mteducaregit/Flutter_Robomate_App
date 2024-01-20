import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/book_bloc.dart';
import 'package:robomate/utils/session_manager.dart';

import '../../bloc/home_bloc.dart';
import '../../helpers/app_common.dart';

class BookListScreen extends BasePage {
  const BookListScreen({Key? key}) : super(key: key);

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends BaseState<BookListScreen> {
  BookBloc _bloc = BookBloc();
  @override
  void initState() {
    _bloc = context.read<BookBloc>();
    if (SessionManager.instance.userModel.userCode != null) {
      _bloc.getFreeCourseList(
          SessionManager.instance.userModel.userCode.toString());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.only(top: 30, right: 10, left: 10),
                decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage("assets/images/bg_bookList_header.png"),
                      fit: BoxFit.cover,
                    ),
                    color: Color(0xffC11E54)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          IconButton(
                              icon: const Icon(Icons.arrow_back_ios_new,
                                  color: Colors.white),
                              onPressed: () => Navigator.of(context).pop()),
                          hSpace(3),
                          Text(
                            "RoboBook",
                            style: PoppinsTextStyle.medium(color: Colors.white)
                                .size18(),
                          ),
                          Spacer(),
                          IconButton(
                              icon:
                                  const Icon(Icons.search, color: Colors.white),
                              onPressed: () {}),
                          IconButton(
                              icon: const Icon(Icons.add_alert,
                                  color: Colors.white),
                              onPressed: () {})
                        ]),
                    Container(
                      height: 6.4.h,
                      child: ListView.builder(
                          itemCount: 10,
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (context, index) {
                            return courseListItem();
                          }),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              flex: 4,
              child: Container(),
            )
          ],
        ),
      ),
    );
  }

  Widget courseListItem() {
    return Container(
      margin: const EdgeInsets.all(5),
      child: IntrinsicWidth(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Expanded(
              child: Text("English",
                  style: const PoppinsTextStyle.semiBold(color: Colors.white)
                      .size16()),
            ),
            const Expanded(
              child: Divider(
                color: Colors.white,
                thickness: 8,
              ),
            )
          ],
        ),
      ),
    );
  }
}
