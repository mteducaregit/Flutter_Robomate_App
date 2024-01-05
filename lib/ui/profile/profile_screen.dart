import 'package:cached_network_image/cached_network_image.dart';
import 'package:robomate/helpers/app_common.dart';

class ProfileScreen extends BasePage {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends BaseState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _profileAppBar(),
      body: _body(),
    );
  }

  Widget _body() {
    return Column(
      children: [
        _header(),
        const Divider(),
        _tabBarView(),
        _tabBody(),
      ],
    );
  }

  Widget _header() {
    return SizedBox(
      height: MediaQuery.of(context).size.height * .2,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.center,
              child: _profilePic(
                url:
                    'https://c.ndtvimg.com/2021-10/nn6emufo_ms-dhoni-ipl_650x400_07_October_21.jpg?im=FeatureCrop,algorithm=dnn,width=806,height=605',
              ),
            ),
          ),
          hSpace(20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Name_ROBOMATE',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 22,
                ),
              ),
              vSpace(10),
              const Text(
                'Product Name',
              ),
              const Text(
                'XII std high',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 22,
                ),
              ),
              vSpace(10),
              const Text(
                'Batch ID',
              ),
              const Text(
                'NEET 2002323',
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 22,
                ),
              ),
            ],
          )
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

  PreferredSizeWidget _profileAppBar() {
    return AppBar(
      backgroundColor: primaryColor,
      title: const Text('Profile'),
      centerTitle: false,
    );
  }

  Widget _tabBarView() {
    return TabBar(
      unselectedLabelColor: primaryColor,
      labelColor: Colors.grey,
      indicatorColor: primaryColor,
      indicatorWeight: 5,
      tabs: const [
        Tab(
          text: 'User Profile',
        ),
        Tab(
          text: 'Product Validity',
        ),
      ],
      controller: tabController,
      indicatorSize: TabBarIndicatorSize.tab,
    );
  }

  Widget _tabBody() {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TabBarView(
          controller: tabController,
          children: [
            SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const TextField(
                    decoration: InputDecoration(labelText: 'User ID'),
                  ),
                  const TextField(
                    decoration: InputDecoration(labelText: 'Email ID'),
                  ),
                  const TextField(
                    decoration: InputDecoration(labelText: 'Mobile Number'),
                  ),
                  vSpace(15),
                  const Text('Primary Center'),
                  const Text(
                    'Cloud Campus',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: ListView.builder(
                itemCount: 15,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      title: const Text('Class VII Eng'),
                      trailing: RotationTransition(
                        turns: const AlwaysStoppedAnimation(300 / 360),
                        child: Container(
                          height: 200,
                          width: 20,
                          color: Colors.red,
                          child: const Text(
                            'Premium +',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                            ),
                          ),
                        ),
                      ),
                      subtitle: const Text(
                        'Validity Apr 30 2023',
                        style: TextStyle(
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
