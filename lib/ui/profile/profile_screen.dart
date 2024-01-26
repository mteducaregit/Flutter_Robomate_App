import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/utils/session_manager.dart';
import 'package:super_banners/super_banners.dart';

class ProfileScreen extends BasePage {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends BaseState<ProfileScreen>
    with SingleTickerProviderStateMixin {
  TabController? tabController;
  late UserModel _userModel;
  late SessionManager _sessionManager;
  late List<ProductModel> _productListModel;
  static const int PREMIUM = 2;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);
    _sessionManager = SessionManager.instance;
    _userModel = _sessionManager.userModel;
    _productListModel = _sessionManager.listProductModel;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _profileAppBar(),
      body: SafeArea(child: _body()),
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
    return Container(
      height: MediaQuery.of(context).size.height * .25,
      padding: const EdgeInsets.all(10.0),
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: Alignment.center,
              child: _profilePic(url: _userModel.profilePic ?? ''),
            ),
          ),
          hSpace(20),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_userModel.firstName} ${_userModel.lastName}',
                  style: const PoppinsTextStyle.medium().size17(),
                ),
                vSpace(10),
                const Text(
                  'Product Name',
                ),
                Text(
                  'XII-NEET AND AIIMS(2122)',
                  style: const PoppinsTextStyle.medium().size17(),
                ),
                vSpace(10),
                const Text(
                  'Batch ID',
                ),
                Text(
                  'XII-NEET2122',
                  style: const PoppinsTextStyle.medium().size17(),
                ),
              ],
            ),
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
      title: const Text(
        'Profile Settings',
        style: TextStyle(color: Colors.white),
      ),
      centerTitle: false,
    );
  }

  Widget _tabBarView() {
    return TabBar(
      unselectedLabelColor: Colors.grey,
      labelColor: primaryColor,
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
    final userIdController =
        TextEditingController(text: _userModel.studentCode);
    final emailController = TextEditingController(text: _userModel.emailId);
    final mobileController = TextEditingController(text: _userModel.contactNo1);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TabBarView(
          controller: tabController,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _userModel.studentCode == null ||
                        _userModel.studentCode!.isEmpty
                    ? const SizedBox()
                    : TextField(
                        readOnly: true,
                        decoration: const InputDecoration(labelText: 'User ID'),
                        controller: userIdController,
                      ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Email ID'),
                  controller: emailController,
                  readOnly: true,
                ),
                TextField(
                  decoration: const InputDecoration(labelText: 'Mobile Number'),
                  controller: mobileController,
                  readOnly: true,
                ),
                vSpace(15),
                const Text('Primary Center'),
                Text(
                  _sessionManager.listBatchModel[0].centerName ?? '',
                  style: const PoppinsTextStyle().size17(),
                ),
                const Spacer(),
                Center(
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: loginButtonColor,
                      // Background color
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: loginButtonDisableColor,
                      disabledForegroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 90, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                    ),
                    child: const Text("Change password"),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 0),
              child: ListView.builder(
                itemCount: _productListModel.length,
                itemBuilder: (context, index) {
                  int subscriptionType =
                      _productListModel[index].subscriptionType ?? 0;
                  String formattedDate = DateFormat('dd MMM yyyy')
                      .format(_productListModel[index].validityEndDate!);

                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.only(left: 10),
                      // tileColor: subscriptionType == PREMIUM
                      //     ? const Color(0xFFfdf5a4)
                      //     : const Color(0xFFb8b8b7),
                      title: Text(_productListModel[index].productName ?? ''),
                      trailing: RotationTransition(
                        turns: const AlwaysStoppedAnimation(45 / 360),
                        child: Container(
                          height: 20,
                          width: 80,
                          color: Colors.red,
                          child: const Text(
                            'Premium +',
                            style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                                color: Colors.white),
                          ),
                        ),
                      ),
                      subtitle: Text(
                        'Validity $formattedDate',
                        style: const TextStyle(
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
