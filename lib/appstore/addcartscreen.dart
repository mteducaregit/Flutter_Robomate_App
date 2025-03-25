import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/appstore/repository/roboappstore_repository.dart';

import 'feature/pinCode/bloc/state_bloc.dart';
import 'feature/pinCode/bloc/state_event.dart';
import 'feature/pinCode/bloc/state_state.dart';

class Addcartscreen extends StatefulWidget {
  const Addcartscreen({super.key});

  @override
  State<Addcartscreen> createState() => _AddcartscreenState();
}

class _AddcartscreenState extends State<Addcartscreen> {
  final StateBloc getPinCodeBloc_ = StateBloc(RoboAppstoreRepository());
  bool isChecked = false;
  @override
  void initState() {
    getPinCodeBloc_.add(FetchStateData());
    super.initState();
  }

  @override
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getPinCodeBloc_,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.redAccent[700],
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Cart',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: BlocBuilder<StateBloc, StateDataState>(
          bloc: getPinCodeBloc_,
          builder: (context, state) {
            if (state is StateDataLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is StateDataLoaded) {
              final stateList = state.stateModel.stateList;
              final districtList = state.stateModel.districtList;
              final pinCodeList = state.stateModel.pinCodeList;

              return SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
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

                    // Title
                    const Text(
                      "Share your mailing address",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      "Please fill mandatory fields that are marked as '*'",
                      style: TextStyle(color: Colors.blue),
                    ),
                    const SizedBox(height: 16),
                    _buildInputField("* Enter your Name"),
                    _buildInputField("* Address"),
                    _buildDropdownField("Select State",
                        stateList.map((e) => e.statename).toList()),
                    _buildDropdownField("Select District",
                        districtList.map((e) => e.districtname).toList()),
                    _buildDropdownField("Select PinCode",
                        pinCodeList.map((e) => e.pincode).toList()),
                    _buildInputField("* Phone"),
                    Row(
                      children: [
                        Checkbox(
                          value: isChecked,
                          activeColor: Colors.blue,
                          onChanged: (value) {
                            setState(() {
                              isChecked = value!;
                            });
                          },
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
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          "Save & Continue",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            } else if (state is StateDataError) {
              return Center(child: Text("Error: ${state.message}"));
            }
            return SizedBox(); // Empty state
          },
        ),
      ),
    );
  }

  Widget _buildInputField(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }

  Widget _buildDropdownField(String label, List<String> items) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: (value) {},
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
