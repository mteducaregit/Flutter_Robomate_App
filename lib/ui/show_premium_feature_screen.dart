import 'package:cached_network_image/cached_network_image.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/schedule_bloc.dart';
import 'package:mtcomman/helpers/app_message.dart';
import 'package:robomate/ui/widgets/month_list_item_container.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../bloc/youtube_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:mtcomman/models/demo_video_model.dart';

class ShowPremiumFeatureScreen extends BasePage {
  const ShowPremiumFeatureScreen({super.key});

  @override
  State<ShowPremiumFeatureScreen> createState() =>
      _ShowPremiumFeatureScreenState();
}

class _ShowPremiumFeatureScreenState extends BaseState<ShowPremiumFeatureScreen>
    with TickerProviderStateMixin {
  PageController controller = PageController();
  final List<Widget> _list = <Widget>[];
  int position = 0;
  late ScheduleBloc bloc;
  final connectivityResult = Connectivity().checkConnectivity();

  @override
  void initState() {
    bloc = context.read<ScheduleBloc>();

    Future.delayed(const Duration(milliseconds: 100)).then((value) {
      setupData();
    });
    super.initState();
  }

  setupData() {
    final arg = context.arguments as Map?;
    var str = arg?['pageViewValue'];
    for (String item in str) {
      List<String> parts = item.split('@');
      String imagePath = parts[0];
      String title = parts[1];
      String description = parts[2];
      _list.add(buildPageView(
          title: title, image: imagePath, description: description));
    }
    position = arg?['position'];
    controller.jumpToPage(position);
  }

  List<Widget> _buildPageIndicator() {
    List<Widget> list = [];
    for (int i = 0; i < _list.length; i++) {
      list.add(i == position ? _indicator(true) : _indicator(false));
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar(),
      body: body(),
    );
  }

  appBar() {
    return AppBar(
      leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new,
            color: HexColor.fromHex("#643D16"),
          ),
          onPressed: () {
            Navigator.pop(context);
          }),
      title: Text(
        "Robomate+ Feature",
        style: PoppinsTextStyle.medium(color: HexColor.fromHex("#643D16"))
            .size14(),
      ),
      backgroundColor: HexColor.fromHex("#FDD301"),
    );
  }

  Widget body() {
    return Container(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
              flex: 1,
              child: Container(
                color: HexColor.fromHex("#FDD301"),
                padding: const EdgeInsets.all(30),
                child: Center(
                  child: Text(
                      "Your present subscription provides you access to complete course content. \nUpgrade to premium version to get other features of Robomate+, such as",
                      style: PoppinsTextStyle.medium(
                              color: HexColor.fromHex("#643D16"))
                          .size14()),
                ),
              )),
          Expanded(
              flex: 3,
              child: PageView(
                scrollDirection: Axis.horizontal,
                controller: controller,
                onPageChanged: (num) {
                  setState(() {
                    position = num;
                  });
                },
                children: _list,
              )),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: _buildPageIndicator(),
          ),
          bottomContainer()
        ],
      ),
    );
  }

  Widget buildPageView({String? title, String? image, String? description}) {
    return Container(
      margin: EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (title != null)
            Text(
              title,
              textAlign: TextAlign.center,
              style: PoppinsTextStyle.medium().size16(),
            ),
          if (image != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: CachedNetworkImage(
                height: 30.h,
                width: 80.w,
                imageUrl: image,
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
            ),
          if (description != null)
            Text(
              description,
              textAlign: TextAlign.center,
              style: PoppinsTextStyle.medium().size14(),
            )
        ],
      ),
    );
  }

  Widget _indicator(bool isActive) {
    return Container(
      height: 10,
      child: AnimatedContainer(
        duration: Duration(milliseconds: 150),
        margin: EdgeInsets.symmetric(horizontal: 4.0),
        height: 8.0,
        width: 8.0,
        decoration: BoxDecoration(
          boxShadow: [
            isActive
                ? BoxShadow(
                    color: Colors.grey,
                  )
                : BoxShadow(
                    color: Colors.transparent,
                  )
          ],
          shape: BoxShape.circle,
          color: isActive ? Color(0XFF6BC4C9) : Color(0XFFEAEAEA),
        ),
      ),
    );
  }

  Widget bottomContainer() {
    return Container(
      padding: EdgeInsets.all(10),
      child: Column(
        children: [
          OutlinedButton(
            style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(40),
                foregroundColor: HexColor.fromHex("#81BF7C")),
            onPressed: () {
              handleMoreDetails();
            },
            child: Text('I need more details, Call me',
                style: PoppinsTextStyle.medium().size16()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                minimumSize: Size.fromHeight(40),
                backgroundColor: HexColor.fromHex("#81BF7C")),
            onPressed: () {
              handleTollFree();
            },
            child: Text(
              'Call Now(Toll Free)',
              style: PoppinsTextStyle.medium(color: Colors.white).size16(),
            ),
          )
        ],
      ),
    );
  }

  handleMoreDetails() {
    AppMessage.successMessage(
        "You query has been posted successfully. Robomate+ support " +
            "team will shortly contact you. Thank you for showing interest in Robomate+");

    if (connectivityResult != ConnectivityResult.none) {
      bloc.sendFeedback(position == 5 ? "Network" : "CallMe");
    }
  }

  handleTollFree() async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: "1800 2100 009",
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      }
    } catch (e) {
      AppLogger.log(e.toString());
    }

    if (connectivityResult != ConnectivityResult.none) {
      bloc.sendFeedback("Called");
    }
  }
}
