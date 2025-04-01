import 'package:flutter/material.dart';
import 'package:robomate/ui/base/base_page.dart';

class LocationDropdowns extends BasePage {
  const LocationDropdowns({super.key});

  @override
  _LocationDropdownsState createState() => _LocationDropdownsState();
}

class _LocationDropdownsState extends   BaseState<LocationDropdowns> {
  List<String> states = [];
  List<String> districts = [];
  List<String> pincodes = [];

  String? selectedState;
  String? selectedDistrict;
  String? selectedPincode;

  @override
  void initState() {
    super.initState();
    setupStateDropdown();
  }

  void setupStateDropdown() {
    setState(() {
      states = getStateList(); // Fetch the list of states
      if (states.isNotEmpty) {
        selectedState = states.first;
        updateDistrictDropdown(selectedState!);
      }
    });
  }

  void updateDistrictDropdown(String state) {
    setState(() {
      districts = getDistrictList(state);
      selectedDistrict = districts.isNotEmpty ? districts.first : null;
      updatePincodeDropdown(selectedDistrict ?? '');
    });
  }

  void updatePincodeDropdown(String district) {
    setState(() {
      pincodes = getPincodeList(district);
      selectedPincode = pincodes.isNotEmpty ? pincodes.first : null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDropdownField("Select State", states, (value) {
          setState(() {
            selectedState = value;
            updateDistrictDropdown(value!);
          });
        }, selectedState),

        _buildDropdownField("Select District", districts, (value) {
          setState(() {
            selectedDistrict = value;
            updatePincodeDropdown(value!);
          });
        }, selectedDistrict),

        _buildDropdownField("Select Pincode", pincodes, (value) {
          setState(() {
            selectedPincode = value;
          });
        }, selectedPincode),
      ],
    );
  }

  Widget _buildDropdownField(String label, List<String> items, Function(String?) onChanged, String? initValue) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: DropdownButtonFormField<String>(
        value: items.contains(initValue) ? initValue : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: onChanged,
        validator: (value) => value == null ? 'Please select an option' : null,
      ),
    );
  }

  List<String> getStateList() {
    return ["State 1", "State 2", "State 3"]; // Replace with real data
  }

  List<String> getDistrictList(String state) {
    return ["District 1", "District 2", "District 3"]; // Replace with real data
  }

  List<String> getPincodeList(String district) {
    return ["123456", "654321", "789456"]; // Replace with real data
  }
}
