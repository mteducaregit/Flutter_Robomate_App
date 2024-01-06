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
        child: SingleChildScrollView(
      child: Column(
        children: [
          vSpace(
            MediaQuery.of(context).size.height * .05,
          ),
          _profilePic(
            url:
                'https://c.ndtvimg.com/2021-10/nn6emufo_ms-dhoni-ipl_650x400_07_October_21.jpg?im=FeatureCrop,algorithm=dnn,width=806,height=605',
          ),
          const Text(
            'NAME_ROBOMATE',
            style: PoppinsTextStyle.semiBold(),
          ),
          const Text(
            'CLASS',
            style: PoppinsTextStyle.light(),
          )
        ],
      ),
    ));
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
