import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/utils/session_manager.dart';

import '../routes/routes.dart';
import '../ui/base/base_page.dart';
import 'appstoreconfirmscreen.dart';
import 'feature/getUpdateUserDetails/bloc/getupdateuser_bloc.dart';
import 'feature/getUpdateUserDetails/bloc/getupdateuser_event.dart';
import 'feature/pinCode/bloc/state_bloc.dart';
import 'feature/pinCode/bloc/state_event.dart';
import 'feature/pinCode/bloc/state_state.dart';

class Addcartscreen extends BasePage {
  const Addcartscreen({super.key});

  @override
  State<Addcartscreen> createState() => _AddcartscreenState();
}

class _AddcartscreenState extends BaseState<Addcartscreen> {
  final StateBloc getPinCodeBloc_ = StateBloc(RoboAppstoreRepository());
  final UserBloc getUserBloc_ = UserBloc(RoboAppstoreRepository());
  final TextEditingController nameController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  String? selectedState;
  String? selectedDistrict;
  String? selectedPinCode;
  bool isChecked = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    getPinCodeBloc_.add(FetchStateData());
    super.initState();
  }

  void _validateAndProceed(BuildContext context) {
    if (_formKey.currentState!.validate() && isChecked) {
      BlocProvider.of<UserBloc>(context).add(
        FetchUserDetails(
          userCode: SessionManager.instance.userModel.userCode.toString(),
          address: addressController.text.trim(),
          district: selectedDistrict ?? "",
          location: "Goregaon East 400063",
          phone: phoneController.text.trim(),
          pincode: selectedPinCode ?? "",
          stateName: selectedState ?? "",
        ),
      );

      Navigator.pushNamed(context, Routes.appstoreConfirmScreen);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Please fill all required fields and agree to terms.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<StateBloc>(
          create: (context) => getPinCodeBloc_,
        ),
        BlocProvider<UserBloc>(
          create: (context) => getUserBloc_,
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Cart', style: TextStyle(color: Colors.white)),
        ),
        body: BlocBuilder<StateBloc, StateDataState>(
          builder: (context, state) {
            if (state is StateDataLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is StateDataLoaded) {
              final stateList =
                  state.stateModel.stateList.map((e) => e.statename).toList();
              final districtList = state.stateModel.districtList
                  .map((e) => e.districtname)
                  .toList();
              final pinCodeList =
                  state.stateModel.pinCodeList.map((e) => e.pincode).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Please fill mandatory fields that are marked as '*'",
                        style: TextStyle(color: Colors.blue),
                      ),
                      const SizedBox(height: 16),
                      _buildInputField("* Enter your Name", nameController),
                      _buildInputField("* Address", addressController),
                      _buildDropdownField("Select State", stateList,
                          (value) => setState(() => selectedState = value)),
                      _buildDropdownField("Select District", districtList,
                          (value) => setState(() => selectedDistrict = value)),
                      _buildDropdownField("Select PinCode", pinCodeList,
                          (value) => setState(() => selectedPinCode = value)),
                      _buildInputField("* Phone", phoneController,
                          isPhone: true),
                      Row(
                        children: [
                          Checkbox(
                            value: isChecked,
                            activeColor: Colors.blue,
                            onChanged: (value) =>
                                setState(() => isChecked = value!),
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
                              style:
                                  TextStyle(fontSize: 18, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is StateDataError) {
              return Center(child: Text("Error: ${state.message}"));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  /*Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getPinCodeBloc_,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Cart', style: TextStyle(color: Colors.white)),
        ),
        body: BlocBuilder<StateBloc, StateDataState>(
          bloc: getPinCodeBloc_,
          builder: (context, state) {
            if (state is StateDataLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is StateDataLoaded) {
              final stateList =
                  state.stateModel.stateList.map((e) => e.statename).toList();
              final districtList = state.stateModel.districtList
                  .map((e) => e.districtname)
                  .toList();
              final pinCodeList =
                  state.stateModel.pinCodeList.map((e) => e.pincode).toList();

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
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
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Please fill mandatory fields that are marked as '*'",
                        style: TextStyle(color: Colors.blue),
                      ),
                      const SizedBox(height: 16),
                      _buildInputField("* Enter your Name", nameController),
                      _buildInputField("* Address", addressController),
                      _buildDropdownField("Select State", stateList,
                          (value) => setState(() => selectedState = value)),
                      _buildDropdownField("Select District", districtList,
                          (value) => setState(() => selectedDistrict = value)),
                      _buildDropdownField("Select PinCode", pinCodeList,
                          (value) => setState(() => selectedPinCode = value)),
                      _buildInputField("* Phone", phoneController,
                          isPhone: true),
                      Row(
                        children: [
                          Checkbox(
                            value: isChecked,
                            activeColor: Colors.blue,
                            onChanged: (value) =>
                                setState(() => isChecked = value!),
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
                              style:
                                  TextStyle(fontSize: 18, color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is StateDataError) {
              return Center(child: Text("Error: ${state.message}"));
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }*/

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

  Widget _buildDropdownField(
      String label, List<String> items, Function(String?) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Please select an option' : null,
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
}
