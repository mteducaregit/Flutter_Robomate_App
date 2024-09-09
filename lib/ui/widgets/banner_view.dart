import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/models/banner_model.dart';
import 'dart:io' show Platform;

class BannerView extends StatefulWidget {
  final List<BannerModel> banners;

  const BannerView({Key? key, required this.banners}) : super(key: key);

  @override
  State<BannerView> createState() => _BannerViewState();
}

class _BannerViewState extends State<BannerView> {
  int _bannerIndex = 0;

  String viewType = "videoplayer";
  Map<String, dynamic>? creationParams;

  @override
  void initState() {
    initVideoController(widget.banners.first);
    super.initState();
  }

  initVideoController(BannerModel bannerModel) {
    if (bannerModel.linkType?.toLowerCase() == "video") {
      creationParams = {
        "videoUrl": Uri.parse(bannerModel.bannerLink ?? ""),
        "isHasToken": false,
        "authUrl": "",
        "isBanner": true
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: AppHelper.instance.isTablet(context) ? 33.h : 200,
          child: CarouselSlider(
            options: CarouselOptions(
                height: AppHelper.instance.isTablet(context) ? 33.h : 200,
                autoPlay: true,
                enlargeCenterPage: true,
                viewportFraction: 1.0,
                autoPlayInterval: const Duration(seconds: 6),
                onPageChanged: (index, reason) {
                  setState(() {
                    _bannerIndex = index;
                  });
                  initVideoController(widget.banners[index]);
                }),
            items: widget.banners.map((banner) {
              return Builder(
                builder: (BuildContext context) {
                  if (banner.linkType?.toLowerCase() == "image") {
                    return buildImage(banner);
                  } else if (banner.linkType?.toLowerCase() == "video") {
                    return buildVideo(banner);
                  }
                  return Container();
                },
              );
            }).toList(),
          ),
        ),
        DotsIndicator(
          dotsCount: widget.banners.length,
          position: _bannerIndex,
          decorator: DotsDecorator(
            size: const Size.square(9.0),
            activeSize: const Size(18.0, 9.0),
            activeShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5.0)),
          ),
        )
      ],
    );
  }

  Widget buildImage(BannerModel bannerModel) {
    bool isUrl = bannerModel.bannerLink!.isStringURL();
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(0.0),
        image: DecorationImage(
          fit:  AppHelper.instance.isTablet(context) ? BoxFit.contain : BoxFit.cover,
          image: isUrl
              ? CachedNetworkImageProvider(bannerModel.bannerLink ?? "")
              : AssetImage(bannerModel.bannerLink ?? "") as ImageProvider,
        ),
      ),
    );
  }

  Widget buildVideo(BannerModel bannerModel) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 150,
      margin: const EdgeInsets.symmetric(horizontal: 0.0),
      child: Platform.isAndroid ? buildAndroidView() : buildIOSView(),
    );
  }

  Widget buildAndroidView() {
    return PlatformViewLink(
      viewType: viewType,
      surfaceFactory: (context, controller) {
        return AndroidViewSurface(
          controller: controller as AndroidViewController,
          gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
          hitTestBehavior: PlatformViewHitTestBehavior.opaque,
        );
      },
      onCreatePlatformView: (params) {
        return PlatformViewsService.initSurfaceAndroidView(
          id: params.id,
          viewType: viewType,
          layoutDirection: TextDirection.ltr,
          creationParams: creationParams,
          creationParamsCodec: const StandardMessageCodec(),
          onFocus: () {
            params.onFocusChanged(true);
          },
        )
          ..addOnPlatformViewCreatedListener(params.onPlatformViewCreated)
          ..create();
      },
    );
  }

  Widget buildIOSView() {
    return UiKitView(
      viewType: viewType,
      layoutDirection: TextDirection.ltr,
      creationParams: creationParams,
      creationParamsCodec: const StandardMessageCodec(),
    );
  }
}
