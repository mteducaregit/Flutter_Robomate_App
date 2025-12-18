import 'package:mtcomman/helpers/app_common.dart';
import 'package:flutter/services.dart';


class AppSettingsScreen extends StatefulWidget {


  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  @override
  void initState() {
    SystemChrome.setSystemUIOverlayStyle(
        SystemUiOverlayStyle(statusBarColor:HexColor.fromHex("#1ca67e")));
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        shadowColor: HexColor.fromHex("#1ca67e"),
        elevation: 0,
        backgroundColor: HexColor.fromHex("#1ca67e"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text('Content Settings',style: PoppinsTextStyle(color: Colors.white),),
      ),
      body: Padding(
        padding:  EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSettingsButton(
                context,
               "å",
                'Initialize & Migrate',
                'Initialize your device & migrate the course content using the license token.'
            ),
            SizedBox(height: 16),
            _buildSettingsButton(
                context,
                "Ļ",
                'Extend Course License',
                'Enter the license token to extend course validity.'
            ),
            SizedBox(height: 16),
            _buildSettingsSection(),
            SizedBox(height: 16),
            _buildUnlockButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsButton(BuildContext context, String icon, String title, String subtitle) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(16),
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.black),
      ),
      onPressed: () {},
      child: Row(
        children: [
          Text(icon,style: TextStyle(fontFamily: 'Robo',fontSize: 30),),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Text("ã",style: TextStyle(fontFamily: 'Robo',fontSize: 30),),
              SizedBox(width: 16),
              Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          const Text('Admin has rights to change the settings of this device.'),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildDatabaseButton('CLEAR'),
              _buildDatabaseButton('PULL'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatabaseButton(String label) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        backgroundColor: Colors.white,
        side: BorderSide(color: Colors.black),
      ),
      onPressed: () {},
      child: Text(label),
    );
  }

  Widget _buildUnlockButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(16),
        backgroundColor: Colors.white,

        side: BorderSide(color: Colors.black),
      ),
      onPressed: () {},
      child: Row(
        children: [
          Text("u",style: TextStyle(fontFamily: 'Robo',fontSize: 30),),
          SizedBox(width: 16),
          Expanded(
            child: Text(
              'Unlock Content',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}