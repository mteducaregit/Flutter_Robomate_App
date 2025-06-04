import 'dart:convert';

import 'package:appstore/appstore/feature/appStore_user_model.dart';

/*import 'package:appstore/appstore/feature/pinCode/bloc/state_bloc.dart';
import 'package:appstore/appstore/feature/pinCode/bloc/state_event.dart';
import 'package:appstore/appstore/feature/pinCode/bloc/state_state.dart';*/
import 'package:appstore/appstore/feature/pinCode/pincodeModel.dart';
import 'package:appstore/appstore/helper/app_common.dart';
import 'package:appstore/appstore/routes/Routes.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:appstore/appstore/repository/roboappstore_repository.dart';

import '../helpers/app_message.dart';
import 'feature/getUpdateUserDetails/bloc/getUpdateUserDetails_bloc.dart';
import 'feature/getUpdateUserDetails/bloc/getUpdateUserDetails_event.dart';
import 'feature/getUpdateUserDetails/event/getUpdateUserDetails_one_time_bloc.dart';
import 'feature/pincode/bloc/pincoderenew_bloc.dart';
import 'feature/pincode/bloc/pincoderenew_event.dart';
import 'feature/pincode/bloc/pincoderenew_state.dart';
import 'feature/pincode/event/pincode_one_time_bloc.dart';

//import 'package:robomate/utils/session_manager.dart';

class Addcartscreen extends BasePage {
  const Addcartscreen({super.key});

  @override
  State<Addcartscreen> createState() => _AddcartscreenState();
}

class _AddcartscreenState extends BaseState<Addcartscreen> {
  // final StateBloc getPinCodeBloc_ = StateBloc(RoboAppstoreRepository());
  // final UserBloc getUserBloc_ = UserBloc(RoboAppstoreRepository());
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String? selectedState;
  String? selectedDistrict;
  String? selectedPinCode;
  bool isChecked = false;
  final _formKey = GlobalKey<FormState>();
  var countValue = 0;

//  ProductPlanDetails? product;
  List<String> stateList = [];
  List<String> districtList = [];
  List<String> pinCodeList = [];

  StateModel? stateModel;
  var isSync = false;

  @override
  void initState() {
    BlocProvider.of<PincoderenewBloc>(context).add(FetchStateData(
      oneTimeBloc: BlocProvider.of<PincodeOneTimeBloc>(context),
      context: context,
    ));
    // getPinCodeBloc_.add(FetchStateData(context));

    super.initState();
  }

  void _validateAndProceed(BuildContext context) {
    if (isChecked &&
        !isEmpty(nameController.text) &&
        !isEmpty(addressController.text) &&
        !isEmpty(phoneController.text)) {
      BlocProvider.of<GetUpdateUserDetailsBloc>(context).add(fetchUserDetails(
        oneTimeBloc: BlocProvider.of<GetUpdateUserDetailsOneTimeBloc>(context),
        userCode: pref.userModel?.userCode.toString() ?? "",
        address: addressController.text.trim(),
        district: selectedDistrict ?? "",
        location: addressController.text.trim(),
        phone: phoneController.text.trim(),
        pincode: selectedPinCode ?? "",
        stateName: selectedState ?? "",
      ));
      /* getUserBloc_.add(
        FetchUserDetails(
          userCode: pref.userModel?.userCode.toString() ?? "",
          address: addressController.text.trim(),
          district: selectedDistrict ?? "",
          location: addressController.text.trim(),
          phone: phoneController.text.trim(),
          pincode: selectedPinCode ?? "",
          stateName: selectedState ?? "",
        ),
      );*/
      var appstoreModel = AppStoreUserModel(
        address: addressController.text.trim(),
        districtName: selectedDistrict ?? "",
        location: addressController.text.trim(),
        phone: phoneController.text.trim(),
        pincode: selectedPinCode ?? "",
        stateName: selectedState ?? "",
      );

      Navigator.pushNamed(context, Routes.appstoreConfirmScreen,
          arguments: {"user": appstoreModel});
    } else {
      AppMessage.errorMessage(
          "Please fill all required fields and agree to terms.");
      /*   ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Please fill all required fields and agree to terms.')),
      );*/
    }
  }

  @override
  Widget build(BuildContext context) {
    countValue =
        pref.getUserBudgetCount(pref.selectedProduct?.productCode) ?? 0;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent[700],
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Cart', style: TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStepCircle("1", true),
                _buildStepLine(),
                _buildStepCircle("2", true),
                _buildStepLine(),
                _buildStepCircle("3", false),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              "Share your mailing address",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            const Text(
              "Please fill mandatory fields that are marked as '*'",
              style: TextStyle(color: Colors.blue),
            ),
            const SizedBox(height: 16),
            _buildInputField("* Enter your Name", nameController),
            _buildInputField("* Address", addressController),
            BlocBuilder<PincoderenewBloc, PincoderenewState>(
              builder: (context, state) {
                if (state is StateDataLoaded) {
                  if (!isSync) {
                    stateModel = state.stateModel;

                    stateList = state.stateModel.stateList
                        .map((e) => e.statename)
                        .toList();
                    districtList = state.stateModel.districtList
                        .map((e) => e.districtname)
                        .toList();
                    pinCodeList = state.stateModel.pinCodeList
                        .map((e) => e.pincode)
                        .toList();

                    // Set default values safely
                    selectedState ??=
                        stateList.isNotEmpty ? stateList.first : null;

                    selectedDistrict ??=
                        districtList.isNotEmpty ? districtList.first : null;
                    selectedPinCode ??=
                        pinCodeList.isNotEmpty ? pinCodeList.first : null;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      isSync = true;
                      setupStateDropdown();
                    });
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDropdownField(
                        "Select State",
                        stateList,
                        (value) {
                          setState(() {
                            selectedState = value;
                            updateDistrictDropdown(value!);
                          });
                        },
                        selectedState,
                      ),
                      _buildDropdownField(
                        "Select District",
                        districtList,
                        (value) {
                          setState(() {
                            selectedDistrict = value;
                            updatePincodeDropdown(value!);
                          });
                        },
                        selectedDistrict,
                      ),
                      _buildDropdownField(
                        "Select PinCode",
                        pinCodeList,
                        (value) {
                          setState(() => selectedPinCode = value);
                        },
                        selectedPinCode,
                      ),
                      _buildInputField("* Phone", phoneController,
                          isPhone: true),
                    ],
                  );
                } else {
                  return const SizedBox(); // Return an empty widget instead of Container
                }
              },
            ),
            Row(
              children: [
                Checkbox(
                  value: isChecked,
                  activeColor: Colors.blue,
                  onChanged: (value) => setState(() => isChecked = value!),
                ),
                const Expanded(
                  child: Text(
                    "I hereby declare that the above information is correct.",
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => _validateAndProceed(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text("Save & Continue",
                    style: TextStyle(fontSize: 18, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController controller,
      {bool isPhone = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        validator: (value) => value!.isEmpty ? 'This field is required' : null,
      ),
    );
  }

/*  Widget _buildDropdownField(String label, List<String> items,
      Function(String?) onChanged, String? initValue) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<String>(
        value: items.contains(initValue) ? initValue : null,
        // Ensure valid initial value
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: items.asMap().entries.map((entry) {
          return DropdownMenuItem(
            value: entry.value,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Please select an option' : null,
      ),
    );
  }*/

  Widget _buildDropdownField(String label, List<String> items,
      Function(String?) onChanged, String? initValue) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownSearch<String>(
        selectedItem: initValue,
        items: (filter, infiniteScrollProps) => items,
        popupProps: PopupProps.menu(
          showSearchBox: false,
          searchFieldProps: TextFieldProps(
            decoration: InputDecoration(
              labelText: label,
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
            ),
          ),
        ),
        validator: (value) => value == null ? 'Please select an option' : null,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildStepCircle(String step, bool isActive) {
    return CircleAvatar(
      radius: 16,
      backgroundColor: isActive ? Colors.blue : Colors.grey.shade300,
      child: Text(
        step,
        style: TextStyle(color: isActive ? Colors.white : Colors.black),
      ),
    );
  }

  Widget _buildStepLine() {
    return Container(
      width: 30,
      height: 2,
      color: Colors.blue,
    );
  }

  void setupStateDropdown() {
    setState(() {
      if (stateList.isNotEmpty) {
        setUpStateDropdown();
        setUpDistrictDropdown();
        setUpPinCodeDropdown();
      }
    });
  }

  void updateDistrictDropdown(String selectedState) {
    print("Selected State in updateDistrictDropdown: $selectedState");
    setState(() {
      districtList.clear();
      if (stateModel != null && stateModel!.districtList != null) {
        districtList.addAll(stateModel!.districtList
            .where((district) => district.statename == selectedState)
            .map((district) => district.districtname)
            .whereType<String>()
            .toList());
      }
      print("Updated districtList: $districtList");
      selectedDistrict = districtList.isNotEmpty ? districtList.first : null;
    });
    if (selectedDistrict != null) {
      updatePincodeDropdown(selectedDistrict!);
    } else {
      setState(() {
        pinCodeList.clear();
        selectedPinCode = null;
      });
    }
  }

  void updatePincodeDropdown(String district) {
    print("Selected District in updatePincodeDropdown: $district");
    setState(() {
      pinCodeList.clear();
      if (stateModel != null && stateModel!.pinCodeList != null) {
        pinCodeList.addAll(stateModel!.pinCodeList
            .where((pin) => pin.districtname == district)
            .map((pin) => pin.pincode)
            .whereType<String>()
            .toList());
      }
      print("Updated pinCodeList: $pinCodeList");
      selectedPinCode = pinCodeList.isNotEmpty ? pinCodeList.first : null;
    });
  }

  void setUpDistrictDropdown() {
    var data = pref?.appStoreUserDetails;
    AppStoreUserModel? selectedProduct;
    try {
      if (data != null) {
        Map<String, dynamic> decodedMap = json.decode(data);
        selectedProduct = AppStoreUserModel.fromJson(decodedMap);
      }
    } catch (e) {}
    setState(() {
      districtList.clear();

      // Filter and update district list based on selected state
      districtList.addAll(stateModel?.districtList
              .where((district) => district.statename == selectedState)
              .map((district) => district.districtname)
              .whereType<String>()
              .toList() ??
          []);

      // Find the index of the user's district
      int indexOfDistrict =
          districtList.indexOf(selectedProduct?.districtName ?? "");

      // Ensure index is valid
      selectedDistrict = (indexOfDistrict != -1)
          ? districtList[indexOfDistrict]
          : (districtList.isNotEmpty ? districtList.first : null);
    });

    updatePincodeDropdown(selectedDistrict ?? "");
  }

  void setUpStateDropdown() {
    var data = pref?.appStoreUserDetails;
    AppStoreUserModel? user;
    try {
      if (data != null) {
        Map<String, dynamic> decodedMap = json.decode(data);
        user = AppStoreUserModel.fromJson(decodedMap);
      }
    } catch (e) {
      print(e.toString());
    }
    setState(() {
      stateList.clear();

      // Filter and update district list based on selected state
      stateList.addAll(stateModel?.stateList
              //  .where((district) => district.statename == selectedState)
              .map((district) => district.statename)
              .whereType<String>()
              .toList() ??
          []);

      // Find the index of the user's district
      int indexOfDistrict = stateList.indexOf(user?.stateName ?? "");

      // Ensure index is valid
      selectedState = (indexOfDistrict != -1)
          ? stateList[indexOfDistrict]
          : (stateList.isNotEmpty ? stateList.first : null);
    });

    updateDistrictDropdown(selectedState ?? "");
  }

  void setUpPinCodeDropdown() {
    var data = pref?.appStoreUserDetails;
    AppStoreUserModel? user;
    try {
      if (data != null) {
        Map<String, dynamic> decodedMap = json.decode(data);
        user = AppStoreUserModel.fromJson(decodedMap);
      }
    } catch (e) {}
    setState(() {
      pinCodeList.clear();

      // Filter and update district list based on selected state
      pinCodeList.addAll(stateModel?.pinCodeList
              .where((district) => district.pincode == selectedPinCode)
              .map((district) => district.pincode)
              .whereType<String>()
              .toList() ??
          []);

      // Find the index of the user's district
      int indexOfDistrict = stateList.indexOf(user?.pincode ?? "");

      // Ensure index is valid
      selectedPinCode = (indexOfDistrict != -1)
          ? stateList[indexOfDistrict]
          : (pinCodeList.isNotEmpty ? pinCodeList.first : null);
    });
  }
}
