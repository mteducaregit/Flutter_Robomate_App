import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:gif_view/gif_view.dart';

class LoaderView extends StatefulWidget {
  const LoaderView({Key? key, required this.child}) : super(key: key);
  final Widget child;

  @override
  _LoaderViewState createState() => _LoaderViewState();

  static _LoaderViewState? of(BuildContext context, {bool nullOk = true}) {
    final _LoaderViewState? result =
    context.findRootAncestorStateOfType<_LoaderViewState>();
    if (nullOk || result != null) return result;
    throw FlutterError.fromParts(<DiagnosticsNode>[
      ErrorSummary(
          'LoaderView.of() called with a context that does not contain a LoaderView.'),
      ErrorDescription(
          'No LoaderView ancestor could be found starting from the context that was passed to LoaderView.of(). '
              'This usually happens when the context provided is from the same StatefulWidget as that '
              'whose build function actually creates the LoaderView widget being sought.'),
      ErrorHint(
          'There are several ways to avoid this problem. The simplest is to use a Builder to get a '
              'context that is "under" the LoaderView.'),
      ErrorHint(
          'A more efficient solution is to split your build function into several widgets. This '
              'introduces a new context from which you can obtain the LoaderView. In this solution, '
              'you would have an outer widget that creates the LoaderView populated by instances of '
              'your new inner widgets, and then in these inner widgets you would use LoaderView.of().\n'
              'A less elegant but more expedient solution is assign a GlobalKey to the LoaderView, '
              'then use the key.currentState property to obtain the LoaderViewState rather than '
              'using the LoaderView.of() function.'),
      context.describeElement('The context used was')
    ]);
  }
}

class _LoaderViewState extends State<LoaderView> {
  final _LoaderNotifier _notifier = _LoaderNotifier(false);
  bool isPrimaryColor = false;
  String? message;
  @override
  void initState() {
    super.initState();
    //  BackButtonInterceptor.add(myInterceptor);
  }

  @override
  void dispose() {
    //  BackButtonInterceptor.remove(myInterceptor);
    super.dispose();
  }

  // bool myInterceptor(bool stopDefaultButtonEvent, RouteInfo info) {
  //   return _notifier.value;
  // }

  @override
  Widget build(BuildContext context) {
 try {
   log(widget.child.runtimeType.toString());
   return Material(
     child: Stack(
       children: [
         Positioned.fill(child: widget.child),
         Positioned.fill(
             child: ValueListenableBuilder<bool>(
                 valueListenable: _notifier,
                 builder: (context, isShowing, widget) {
                   if (isShowing == true) {
                     return AbsorbPointer(
                       absorbing: true,
                       child: Center(
                         child: message == null
                             ? GifView.asset(
                           'assets/images/gif/loading_indicator.gif',
                           height: 200,
                           width: 200,
                         )
                             : Container(
                           width: MediaQuery
                               .of(context)
                               .size
                               .width,
                           height: MediaQuery
                               .of(context)
                               .size
                               .height,
                           color: Colors.black54,

                           child: Center(
                             child: Column(
                               //                                   mainAxisSize: MainAxisSize.min,
                               //                                   children: [
                               //                                     SpinKitThreeBounce(
                               //                                       color: isPrimaryColor
                               //                                           ? const Color(0xff1E9EFF)
                               //                                           : Theme.of(context)
                               //                                               .hintColor, // size: MediaQuery.of(context).size.width * 0.45,
                               //                                     ),
                               //                                     Text(
                               //                                       message.toString(),
                               //                                       style: const TextStyle(
                               //                                           fontWeight: FontWeight.bold,
                               //                                           fontSize: 17),
                               //                                     )
                               //                                   ],
                               //                                 ),
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 GifView.asset(
                                   'assets/images/gif/loading_indicator.gif',
                                   height: 200,
                                   width: 200,
                                 ),
                                 Text(
                                   message.toString(),
                                   style: TextStyle(
                                       fontWeight: FontWeight.bold,
                                       fontSize: 17),
                                 )
                               ],
                             ),
                           ),
                         ),
                       ),
                     );
                   }
                   return Container();
                 })),
       ],
     ),
   );
 }catch(e){
   return SizedBox();
 }
  }

  showLoader(bool isPrimaryColor) {
    this.isPrimaryColor = isPrimaryColor;
    message = null;
    _notifier.showLoader();
  }

  showLoaderWithText(String text) {
    message = text;
    _notifier.showLoader();
  }

  hideLoader() {
    _notifier.hideLoader();
  }

  toggleLoader() {
    _notifier.toggleLoader();
  }
}

showLoader(BuildContext context, {bool isPrimaryColor = false}) {
  LoaderView.of(context)!.showLoader(isPrimaryColor);
}

showLoaderWithText(BuildContext context, String text) {
  LoaderView.of(context)!.showLoaderWithText(text);
}

hideLoader(BuildContext context) {
  LoaderView.of(context)?.hideLoader();
}

toggleLoader(BuildContext context) {
  LoaderView.of(context)?.toggleLoader();
}

class _LoaderNotifier extends ValueNotifier<bool> {
  _LoaderNotifier(value) : super(value);

  _setShowing(bool isShowing) {
    value = isShowing;
    notifyListeners();
  }

  showLoader() {
    _setShowing(true);
  }

  hideLoader() {
    _setShowing(false);
  }

  toggleLoader() {
    _setShowing(!value);
  }
}

class AppLoader extends StatelessWidget {
  const AppLoader({Key? key, this.color}) : super(key: key);
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: SpinKitThreeBounce(
          color: color ?? Theme.of(context).hintColor,
          // size: MediaQuery.of(context).size.width * 0.45,
        ),
      ),
    );
  }
}
