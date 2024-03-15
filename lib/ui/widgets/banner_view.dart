import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chewie/chewie.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_helper.dart';
import 'package:robomate/models/banner_model.dart';
import 'package:video_player/video_player.dart';

class BannerView extends StatefulWidget {
  final List<BannerModel> banners;

  const BannerView({Key? key, required this.banners}) : super(key: key);

  @override
  State<BannerView> createState() => _BannerViewState();
}

class _BannerViewState extends State<BannerView> {
  int _bannerIndex = 0;
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    initVideoController(widget.banners.first);
    super.initState();
  }

  initVideoController(BannerModel bannerModel) {
    if (bannerModel.linkType?.toLowerCase() == "video") {
      _videoPlayerController = VideoPlayerController.networkUrl(
          Uri.parse(bannerModel.bannerLink ?? ""))
        ..initialize().then((_) {
          _chewieController = ChewieController(
            videoPlayerController: _videoPlayerController,
            aspectRatio: 16 / 9,
            autoPlay: false,
            looping: true,
            allowMuting: false,
            allowedScreenSleep: false,
            fullScreenByDefault: false,
            showControls: true,
          );
          setState(() {
            _chewieController!.play();
          });
        }, onError: (e) {
          AppLogger.log(e.toString());
        });
    } else {
      if (_chewieController != null) {
        _chewieController!.pause();
      }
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
      width: MediaQuery.of(context).size.width,
      margin: const EdgeInsets.symmetric(horizontal: 0.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(0.0),
        image: DecorationImage(
          fit: BoxFit.cover,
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
      child: _chewieController != null
          ? Chewie(
              controller: _chewieController!,
            )
          : const Center(
              child: SizedBox(
                height: 25,
                width: 25,
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                ),
              ),
            ),
    );
  }
}
