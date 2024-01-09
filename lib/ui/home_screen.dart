import 'package:cached_network_image/cached_network_image.dart';
import 'package:robomate/helpers/app_common.dart';

class HomeScreen extends BasePage {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends BaseState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      drawer: drawer(),
      body: Container(),
    );
  }

  PreferredSizeWidget appBar() {
    return AppBar(
      backgroundColor: primaryColor,
      title: Image.asset(
        'assets/images/main_logo_retina.png',
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.cloud_sync,
            color: Colors.white,
          ),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget drawer() {
    return Drawer(
      child: Column(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            color: primaryColor,
            child: Column(
              children: [
                vSpace(
                  MediaQuery.of(context).size.height * .05,
                ),
                _profilePic(
                  url:
                      'https://c.ndtvimg.com/2021-10/nn6emufo_ms-dhoni-ipl_650x400_07_October_21.jpg?im=FeatureCrop,algorithm=dnn,width=806,height=605',
                ),
                vSpace(
                  MediaQuery.of(context).size.height * .01,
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
                  MediaQuery.of(context).size.height * .02,
                ),
              ],
            ),
          ),
          const ListTile(
            leading: Icon(
              Icons.person_outline,
            ),
            title: Text('My Profile'),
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
          const ListTile(
            leading: Icon(
              Icons.menu_book_sharp,
            ),
            title: Text('Books'),
          ),
          const ListTile(
            leading: Icon(
              Icons.cloud_sync,
            ),
            title: Text('Sync Course Data'),
          ),
          const ListTile(
            leading: Icon(
              Icons.share,
            ),
            title: Text('Share This App'),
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
                  .size12()
                  .colorBlue()
                  .fw500(),
              textAlign: TextAlign.center,
            ),
          ),
          const ListTile(
            title: Text('Logout'),
          ),
          vSpace(
            MediaQuery.of(context).size.height * .02,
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
}
