import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:robomate/bloc/profile_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/product_model.dart';
import 'package:mtcomman/models/user_model.dart';
import 'package:robomate/ui/widgets/ProfilePic.dart';
import 'package:mtcomman/utils/session_manager.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';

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

  final ProfileBloc _bloc = ProfileBloc();

  File? fileProfilePic;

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
      width: 100.w,
      height: MediaQuery.of(context).size.height * .25,
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: InkWell(
              onTap: () {
                _changePicDialog();
              },
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Align(
                  alignment: Alignment.center,
                  child: _profilePic(url: _userModel.profilePic ?? ''),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${_userModel.firstName} ${_userModel.lastName}',
                  style: const PoppinsTextStyle.semiBold().size16(),
                ),
                vSpace(10),
                const Text(
                  'Product Name',
                ),
                Text(
                  'XII-NEET AND AIIMS(2122) ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const PoppinsTextStyle.semiBold().size16(),
                ),
                vSpace(10),
                const Text(
                  'Batch ID',
                ),
                Text(
                  'XII-NEET2122',
                  style: const PoppinsTextStyle.semiBold().size16(),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _profilePic({required String url}) {
    return fileProfilePic == null
        ? ProfilePic(url: url)
        : CircleAvatar(
            radius: 48,
            child: ClipOval(
                child: Image.file(
              fileProfilePic!,
              fit: BoxFit.cover,
              width: 100,
              height: 100,
            )),
          );
  }

  PreferredSizeWidget _profileAppBar() {
    return AppBar(
      backgroundColor: primaryColor,
      title: Text(
        'Profile',
        style: const PoppinsTextStyle.regular().colorWhite(),
      ),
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
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _userModel.studentCode == null ||
                                _userModel.studentCode!.isEmpty
                            ? const SizedBox()
                            : TextField(
                                readOnly: true,
                                decoration:
                                    const InputDecoration(labelText: 'User ID'),
                                controller: userIdController,
                              ),
                        TextField(
                          decoration:
                              const InputDecoration(labelText: 'Email ID'),
                          controller: emailController,
                          readOnly: true,
                        ),
                        TextField(
                          decoration:
                              const InputDecoration(labelText: 'Mobile Number'),
                          controller: mobileController,
                          readOnly: true,
                        ),
                        vSpace(15),
                        const Text('Primary Center'),
                        if (_sessionManager.listBatchModel.isNotEmpty)
                          Text(
                            _sessionManager.listBatchModel[0].centerName ?? '',
                            style: const PoppinsTextStyle.semiBold().size18(),
                          ),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: ElevatedButton(
                    onPressed: () {
                      _displayChangePasswordDialog();
                    },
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

  Future<void> _displayChangePasswordDialog() async {
    final newPwdController = TextEditingController();
    final cNewPwdController = TextEditingController();
    final oldPwdController = TextEditingController();
    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              'Change Password',
              style: const PoppinsTextStyle.bold().copyWith(
                color: Colors.grey,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  obscureText: true,
                  controller: oldPwdController,
                  decoration: const InputDecoration(hintText: "Old password"),
                ),
                TextField(
                  obscureText: true,
                  controller: newPwdController,
                  decoration: const InputDecoration(hintText: "Old password"),
                ),
                TextField(
                  obscureText: true,
                  controller: cNewPwdController,
                  decoration: const InputDecoration(hintText: "Old password"),
                ),
              ],
            ),
            actions: <Widget>[
              MaterialButton(
                textColor: Colors.black,
                child: const Text('Cancel'),
                onPressed: () {
                  setState(() {
                    Navigator.pop(context);
                  });
                },
              ),
              MaterialButton(
                color: loginButtonColor,
                textColor: Colors.white,
                child: const Text('Change'),
                onPressed: () {
                  final oldPwd = oldPwdController.text.trim();
                  final newPwd = newPwdController.text.trim();
                  final cNewPwd = cNewPwdController.text.trim();

                  if (oldPwd.isEmpty || newPwd.isEmpty || cNewPwd.isEmpty) {
                    AppMessage.errorMessage('Please Enter Mandatory Fields.');
                    return;
                  }

                  if (oldPwd == newPwd) {
                    AppMessage.errorMessage(
                        'New Password and Old Password do not Same.');
                    return;
                  }

                  if (newPwd != cNewPwd) {
                    AppMessage.errorMessage(
                        'Password and Confirm Password do not match.');
                  }
                  _bloc.changePassword(oldPwd, newPwd);
                  setState(() {
                    Navigator.pop(context);
                  });
                },
              ),
            ],
          );
        });
  }

  Future<void> _changePicDialog() async {
    final ImagePicker picker = ImagePicker();

    return showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            /* title: Text(
              'Change Profile Picture',
              style: const PoppinsTextStyle.semiBold().copyWith(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),*/
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  onTap: () async {
                    Navigator.pop(context);
                    final XFile? image =
                        await picker.pickImage(source: ImageSource.gallery);
                    if (image != null) {
                      fileProfilePic = File.fromUri(Uri.parse(image.path));
                      final base64 = await compressAndUploadProfilePic(
                          fileProfilePic!.path);
                      _userModel.profilePic = base64;
                      _sessionManager.userModel.profilePic = base64;
                      pref.userModel = _sessionManager.userModel;
                      setState(() {});
                    }
                  },
                  title: const Text(
                    'Choose from Gallery',
                  ),
                ),
                ListTile(
                  onTap: () async {
                    Navigator.pop(context);
                    final XFile? photo =
                        await picker.pickImage(source: ImageSource.camera);
                    if (photo != null) {
                      fileProfilePic = File.fromUri(Uri.parse(photo.path));
                      var base64 = await compressAndUploadProfilePic(
                          fileProfilePic!.path);
                      _userModel.profilePic = base64;
                      _sessionManager.userModel.profilePic = base64;
                      pref.userModel = _sessionManager.userModel;
                      setState(() {});
                    }
                  },
                  title: const Text('Take Picture'),
                ),
                ListTile(
                  onTap: () {
                    Navigator.pop(context);
                    fileProfilePic = null;
                    _userModel.profilePic = null;
                    _sessionManager.userModel.profilePic = null;
                    pref.userModel = _sessionManager.userModel;
                    setState(() {});
                  },
                  title: const Text('Clear Profile Picture'),
                ),
              ],
            ),
          );
        });
  }

  Future<String?> compressAndUploadProfilePic(String filePath) async {
    try {
      // Get the temporary directory
      final tempDir = await getTemporaryDirectory();
      final targetPath =
          '${tempDir.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Compress the image
      XFile? result = await FlutterImageCompress.compressAndGetFile(
        filePath,
        targetPath,
        quality: 100,
      );
      if (result != null) {
        final compressedBytes = await result.readAsBytes();
        final base64Data = base64Encode(compressedBytes);

        await _bloc.uploadProfilePic(base64Data);

        return base64Data;
      } else {
        return null;
      }
    } catch (e) {
      print('Error compressing and uploading profile pic: $e');
      return null;
    }
  }
}
