import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:robomate/bloc/pdf_reader_bloc.dart';

import '../../helpers/app_common.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';

import '../../models/book_list_model.dart';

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
    //  _bloc = context.read<PdfReaderBloc>();
    _bloc.trackerStart();
    super.initState();
  }

  @override
  void dispose() {
    _bloc.trackerStop(bookItem, currentPage);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var arg = context.arguments as Map?;
    bookItem = arg?['bookItem'];
    currentPage = int.parse(arg?["currentPosition"]).toDouble();
    return Scaffold(
      appBar: AppBar(
        shadowColor: darkPinkColor,
        elevation: 0,
        backgroundColor: darkPinkColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () {
            // _bloc.trackerStop();
            Navigator.pop(context);
          },
        ),
        title: Text(
          bookItem?.name.toString() ?? "",
          style: const PoppinsTextStyle.semiBold(color: Colors.white).size16(),
        ),
      ),
      body: Stack(
        children: [
          PDFView(
            filePath: arg?['pdfPath'],
            password: arg?['pdfPassword'],
            defaultPage: currentPage?.toInt() ?? 0,
            enableSwipe: true,
            swipeHorizontal: true,
            autoSpacing: false,
            pageFling: false,
            onRender: (_pages) {},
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
              print('page change: $page/$total');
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
                    _controller.future.then((values) {
                      setState(() {
                        values.setPage(value.toInt());
                      });
                    });
                  },
                  max: double.parse('${bookItem?.totalpages}'),
                  min: 0,
                  value: currentPage!,
                  inactiveColor: darkPinkColor,
                  activeColor: darkPinkColor,
                ),
              ))
        ],
      ),
    );
  }
}
