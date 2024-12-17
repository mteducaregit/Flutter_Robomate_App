import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:robomate/helpers/app_common.dart';
import 'package:robomate/helpers/app_message.dart';
import 'package:path/path.dart' as path;
import 'package:intl/intl.dart';
import 'package:robomate/models/chapter_model.dart';

import '../../bloc/auth/signIn_bloc.dart';
import '../../bloc/home_bloc.dart';
import '../../bloc/qrcode_bloc.dart';
import '../../bloc/subject_details/subject_detail_bloc.dart';
import '../../cubits/home_screen_cubit/home_screen_cubit.dart';
import '../../models/course_model.dart';
import '../../models/product_model.dart';
import '../../models/subject_list_model.dart';
import '../../routes/routes.dart';
import '../../utils/data_base_copy.dart';
import '../../utils/mt_constants.dart';
import '../../utils/session_manager.dart';
import '../../utils/utils.dart';
import '../../helpers/widgets/loader.dart';

class QrScannerScreen extends BasePage {
  QrScannerScreen({Key? key}) : super(key: key);

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends BaseState<QrScannerScreen> {
  final GlobalKey qrKey = GlobalKey(debugLabel: 'QR');
  Barcode? result;
  QRViewController? controller;
  bool isFlashOn = false;
  late HomeBloc _bloc = HomeBloc();
  final SignInBloc _signInBloc = SignInBloc();
  SubjectDetailsBloc subBloc = SubjectDetailsBloc();
  ChapterCodeCubit _chapterBloc = ChapterCodeCubit();
  String? appName;
  bool isFromLMSCategory = false;
  String? chapterCodeHandel;
  String? subjectCodes;
  late HomeScreenCubit _productsList;

  @override
  void reassemble() {
    super.reassemble();
    if (Platform.isAndroid) {
      controller?.pauseCamera();
    } else if (Platform.isIOS) {
      controller?.resumeCamera();
    }
  }

  @override
  void initState() {
    _productsList = HomeScreenCubit();
    _productsList.getProductModels();
    super.initState();
  }

  @override
  void dispose() {
    controller?.dispose();
    _productsList.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeScreenCubit, HomeScreenState>(
      bloc: _productsList,
      builder: (context, state) {
        if (state is GetProductModelSuccessState) {
          return Scaffold(
            appBar: AppBar(
              leading: InkWell(
                child: const Icon(
                  Icons.close,
                  color: primaryColor,
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ),
            body: Padding(
              padding: const EdgeInsets.all(12.0),
              child: SizedBox(
                width: MediaQuery.of(context).size.width,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Place the QR code inside the Area',
                      style: PoppinsTextStyle.bold(),
                    ),
                    const Text(
                      'Scanning will start automatically',
                      style: PoppinsTextStyle.semiBold(),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * .8,
                      height: MediaQuery.of(context).size.width * .8,
                      child: QRView(
                        key: qrKey,
                        onQRViewCreated: _onQRViewCreated,
                      ),
                    ),
                    const SizedBox(height: 30),
                    CircleAvatar(
                      backgroundColor: primaryColor,
                      child: IconButton(
                        onPressed: () async {
                          await controller?.toggleFlash();
                          isFlashOn = !isFlashOn;
                          setState(() {});
                        },
                        icon: Icon(
                          isFlashOn ? Icons.flash_off : Icons.flash_on,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }

  void _onQRViewCreated(QRViewController controller) {
    this.controller = controller;
    controller.scannedDataStream.listen((scanData) {
      controller.pauseCamera();

      try {
        if (scanData.code == null || scanData.code!.isEmpty) {
          throw FormatException("Empty QR code data.");
        }

        Map<String, dynamic> data = jsonDecode(scanData.code!);

        if (data.containsKey('productCode') &&
            data.containsKey('subjectCode') &&
            data.containsKey('chapterCode')) {
          var productCode = data['productCode'].toString();
          var subjectCode = data['subjectCode'].toString();
          var chapterCode = data['chapterCode'].toString();
          chapterCodeHandel = chapterCode;
          context
              .read<ChapterCodeCubit>()
              .setChapterCodeHandel(chapterCodeHandel);
          subjectCodes = subjectCode;
          List<ProductModel> filteredProducts =
              _filterProductsByCode(productCode);
          if (filteredProducts.isEmpty) {
            AppMessage.errorMessage("Product not found.");
            return;
          }
          SessionManager.instance.selectedProduct = filteredProducts.first;

          /* SessionManager.instance.selectedSubject = SubjectListModel(
            subjectCode: subjectCode,
          );*/

          saveCourseAndRefresh(SessionManager.instance.selectedProduct);
        } else {
          throw FormatException("Missing fields in QR code data.");
        }
      } catch (e) {
        AppMessage.errorMessage("Invalid QR code format.");
      }
      setState(() {
        result = scanData;
      });
    });
  }

  List<ProductModel> _filterProductsByCode(String productCode) {
    var state = _productsList.state;
    if (state is GetProductModelSuccessState) {
      return state.products
          .where((product) => product.productCode == productCode)
          .toList();
    }
    return [];
  }

  void saveCourseAndRefresh(ProductModel? selectedProduct) async {
    pref.selectedProduct = selectedProduct;
    pref.selectedCourseCode = selectedProduct?.courseCode;
    pref.selectedCourseName = selectedProduct?.courseName;
    pref.productStartDate = selectedProduct?.validityStartDate.toString();
    pref.productEndDate = selectedProduct?.validityEndDate.toString();

    if (!(selectedProduct?.isMonthlySubscription == true)) {
      if (isConnectionAvailable == true) {
        showLoader(context);
        if (!(pref.selectedProduct?.isOnline == false)) {
          _bloc.checkProductDBExist(selectedProduct?.productCode).then((value) {
            if (!(value == true)) {
              _bloc.getCoursePath().then((value) async {
                if (value) {
                  hideLoader(context);
                  await _bloc.insertColumnInCourseDB();
                  gotoHomeScreen();
                }
              });
            } else {
              hideLoader(context);
              gotoHomeScreen();
            }
          });
        } else {
          hideLoader(context);
          await doTask();
        }
      } else {
        AppMessage.errorMessage("Internet connection unavailable.");
      }
    }
  }

  Future<void> doTask() async {
    var productDatabaseName =
        SessionManager.instance.selectedProduct.productCode;
    var productCode = SessionManager.instance.selectedProduct.productCode;
    var userCode = SessionManager.instance.userModel.userCode;

    String? result = '';
    if (!isEmpty(productCode)) {
      File dbFile =
          File(await _bloc.getDatabasePath(productDatabaseName ?? ""));
      DataBaseCopy dbCopy = DataBaseCopy();
      String? strFolderLocation = pref.sdcardLocation;
      String encryptedPath = path.join(
        strFolderLocation ?? "",
        SessionManager.instance.selectedProduct.productCode,
        SessionManager.instance.selectedProduct.courseName,
      );

      bool isDbFileCopied = pref.productDBCopySuccessFull;

      if (!(isDbFileCopied)) {
        if (await dbFile.exists()) {
          await dbFile.delete();
        }
        if (encryptedPath.isNotEmpty) {
          String dbPath = path.dirname(dbFile.path);
          bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
              encryptedPath, dbPath, MtConstants.databasePassword);
          if (isSuccess) {
            pref.productDBCopySuccessFull = true;
            result = path.join(encryptedPath, dbFile.path);
          } else {
            result = null;
          }
        }
      } else {
        if (!await dbFile.exists()) {
          if (encryptedPath.isNotEmpty) {
            String dbPath = path.dirname(dbFile.path);
            bool isSuccess = await dbCopy.decryptDB(path.basename(dbFile.path),
                encryptedPath, dbPath, MtConstants.databasePassword);
            if (isSuccess) {
              pref.productDBCopySuccessFull = true;
              result = path.join(encryptedPath, dbFile.path);
            } else {
              result = 'success';
            }
          } else {
            result = 'success';
          }
        } else {
          result = 'success';
        }
      }
    }

    if (!isEmpty(result)) {
      if (!(result?.equalsIgnoreCase("success") == true)) {
        File file = File(result!);
        if (await file.exists()) {
          DateTime lastModified = await file.lastModified();
          String formattedDate =
              DateFormat('yyyy-MM-dd HH:mm:ss').format(lastModified);

          if (formattedDate.isNotEmpty) {
            pref.contentStructureLastDownloadDate = formattedDate;
            pref.testLastDownloadDate = formattedDate;
          }
        }
      }

      gotoHomeScreen();
    } else {
      if (pref.sdCartLocation) {
        await _bloc.getCoursePath().then((value) async {
          if (value) {
            _bloc.insertColumnInCourseDB();
            await getAndSaveConfiguration();
            gotoHomeScreen();
          }
        });
      } else {
        await showSDCardAlert();
      }
    }
  }

  showSDCardAlert() async {
    AppMessage.showSDCardAlert(context, appName ?? "RobomatePlus", () async {
      handleOnlineVia();
      Navigator.pop(context);
    }, () async {
      await _openSDFilePicker();
      Navigator.pop(context);
    });
  }

  gotoHomeScreen() async {
    if (isFromLMSCategory) {
      pref.isLoggedIn = true;

      try {
        if (pref.isProductSubScripted == true) {
          var emailId = pref.userEmail;

          Map<String, dynamic> eventValue = {
            "af_customer_user_id": pref.userModel?.userCode,
            "user_email": "xxxx${emailId?.substring(4)}",
            "category_name": pref.selectedCourseCategory?.name,
            "course_selected": pref.selectedProduct?.courseDisplayName
          };
          Utils.AFLogEvent("trial_period_enrolled", eventValue);
          Utils.FALogEvent("trial_period_enrolled", eventValue);
        }
      } catch (e) {}

      Navigator.pushNamedAndRemoveUntil(
          context, Routes.homeScreen, (route) => false);
    } else {
      Navigator.pop(
        context,
        {
          "chapterCode": chapterCodeHandel,
          "subjectCode": subjectCodes,
        },
      );
    }
  }

  Future<void> handleOnlineVia() async {
    showLoader(context);
    if (isConnectionAvailable) {
      await _bloc.getCoursePath().then((value) async {
        if (value) {
          hideLoader(context);
          _bloc.insertColumnInCourseDB();
          await getAndSaveConfiguration();
          gotoHomeScreen();
        }
      });
    } else {
      hideLoader(context);
      AppMessage.errorMessage("Internet connection unavailable.");
    }
  }

  Future<void> getAndSaveConfiguration() async {
    showLoader(context);
    try {
      await _signInBloc.getConfiguration().then((value) {
        hideLoader(context);
      }, onError: (error) {
        hideLoader(context);
      });
    } catch (e) {
      hideLoader(context);
    }
  }

  Future<void> _openSDFilePicker() async {
    String _filePath = '';
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );

    if (result != null) {
      _filePath = result.files.single.path!;

      if (_filePath.contains(MtConstants.externalSDCardLocName)) {
        String sdcardPath =
            '${_filePath.substring(0, _filePath.lastIndexOf('/'))}/${MtConstants.rootFolderName}';

        pref.sdcardLocation = sdcardPath;
        pref.sdCartLocation = true;
        AppMessage.successMessage(
            "Your SD card path has been successfully updated.");
      } else {
        AppMessage.errorMessage("Unable to find sdcard location.");
      }
    } else {
      AppMessage.errorMessage("Unable to find sdcard location.");
    }
  }
}
