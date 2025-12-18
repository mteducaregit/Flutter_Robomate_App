import 'dart:async';
import 'package:robomate/bloc/pdf_reader_bloc.dart';
import 'package:mtcomman/helpers/app_common.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:mtcomman/models/book_list_model.dart';

class PdfReaderScreen extends StatefulWidget {
  const PdfReaderScreen({super.key});

  @override
  State<PdfReaderScreen> createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  final Completer<PDFViewController> _controller =
      Completer<PDFViewController>();
  late PdfReaderBloc _bloc = PdfReaderBloc();

  int? pages = 0;
  double? currentPage = 0;
  bool isReady = false;
  Books? bookItem;
  Map? arg;

  @override
  void initState() {
    super.initState();
    _bloc.trackerStart();
    Future.delayed(const Duration(milliseconds: 10)).then((value) {
      arg = ModalRoute.of(context)!.settings.arguments as Map?;
      bookItem = arg?['bookItem'];
      currentPage = int.parse(arg?["currentPosition"] ?? '0').toDouble();
      setState(() {});
    });
  }

  @override
  void dispose() {
    _bloc.trackerStop(bookItem, currentPage);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pdfPath = arg?['pdfPath'];
    return Scaffold(
      appBar: AppBar(
        shadowColor: darkPinkColor,
        elevation: 0,
        backgroundColor: darkPinkColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Text(
          bookItem?.name ?? "",
          style: const PoppinsTextStyle.semiBold(color: Colors.white).size16(),
        ),
      ),
      body: Stack(
        children: [
          PDFView(
            filePath: pdfPath,
            password: arg?['pdfPassword'],
            defaultPage: currentPage?.toInt() ?? 0,
            enableSwipe: true,
            swipeHorizontal: true,
            autoSpacing: false,
            pageFling: false,
            onRender: (pages) {
              setState(() {
                this.pages = pages;
              });
            },
            onError: (error) {
              print(error.toString());
            },
            onPageError: (page, error) {
              print('$page: ${error.toString()}');
            },
            onViewCreated: (PDFViewController pdfViewController) {
              _controller.complete(pdfViewController);
            },
            onPageChanged: (int? page, int? total) {
              setState(() {
                currentPage = page?.toDouble();
              });
            },
          ),
          Positioned(
            bottom: 0,
            child: SizedBox(
              width: 100.w,
              child: Slider(
                onChanged: (value) {
                  _controller.future.then((controller) {
                    controller.setPage(value.toInt()).then((_) {
                      setState(() {
                        currentPage = value.toDouble();
                      });
                    });
                  });
                },
                max: double.parse('${bookItem?.totalpages}'),
                min: 0,
                value: currentPage!,
                inactiveColor: darkPinkColor,
                activeColor: darkPinkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
