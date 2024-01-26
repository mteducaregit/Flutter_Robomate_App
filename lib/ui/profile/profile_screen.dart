import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/models/product_model.dart';
import 'package:robomate/models/user_model.dart';
import 'package:robomate/utils/session_manager.dart';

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
              child: _profilePic(url: _userModel.profilePic ?? ''),
            ),
          ),
          hSpace(20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${_userModel.firstName} ${_userModel.lastName}',
                style: const PoppinsTextStyle.bold().size18(),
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
                  style: const PoppinsTextStyle.semiBold().size18(),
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
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: const Text("Change password"),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: ListView.builder(
                itemCount: _productListModel.length,
                itemBuilder: (context, index) {
                  int subscriptionType =
                      _productListModel[index].subscriptionType ?? 0;
                  String formattedDate = DateFormat('dd MMM yyyy')
                      .format(_productListModel[index].validityEndDate!);

                  return Card(
                    child: ListTile(
                      tileColor: subscriptionType == PREMIUM
                          ? const Color(0xFFfdf5a4)
                          : const Color(0xFFb8b8b7),
                      title: Text(_productListModel[index].productName ?? ''),
                      trailing: RotationTransition(
                        turns: const AlwaysStoppedAnimation(60 / 360),
                        child: Container(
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
