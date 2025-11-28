import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:qr_code_scanner/qr_code_scanner.dart';
import 'package:smart_buy/razorpay.dart';
import 'package:smart_buy/upi.dart';

void main() {
  runApp(const MyApp());
}

class Product {
  String id = "";
  String name = "";
  String quantity = "";
  String price = "";

  Product(
      {required this.id,
      required this.name,
      required this.quantity,
      required this.price});
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
          // This is the theme of your application.
          //
          // Try running your application with "flutter run". You'll see the
          // application has a blue toolbar. Then, without quitting the app, try
          // changing the primarySwatch below to Colors.green and then invoke
          // "hot reload" (press "r" in the console where you ran "flutter run",
          // or simply save your changes to "hot reload" in a Flutter IDE).
          // Notice that the counter didn't reset back to zero; the application
          // is not restarted.

          primarySwatch: Colors.green),
      home: const MyHomePage(title: 'smart shopper'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final GlobalKey _globalKey = GlobalKey();
  final RazorPayIntegration _integration = RazorPayIntegration();

  @override
  void initState() {
    super.initState();
    _integration.intiateRazorPay();
  }

  QRViewController? controller;
  Barcode? result;
  // List<String?> _scannedProducts = [];
  List<Product?> productList = [];
  bool isLoading = false;
  num totalAmount = 0;
  String total = "";

  void qr(QRViewController controller) {
    this.controller = controller;

    controller.scannedDataStream.listen((event) {
      setState(() {
        isLoading = true;
      });

      setState(() {
        result = event;
        productList.add(getProduct(result?.code));
        // isLoading = true;
        // sleep(Duration(milliseconds: 700));
        //_scannedProducts.add(result?.code);
        //  isLoading = false;
        //  isScanning = false;
        controller?.pauseCamera();

        sleep(Duration(seconds: 2));
        controller?.resumeCamera();
      });
      setState(() {
        isLoading = false;
      });

      // subscription!.cancel();
      //isScanning = false;
    });
  }

  Product? getProduct(String? value) {
    if (value != null) {
      final split = value.split(',');
      final Map<int, String> values = {
        for (int i = 0; i < split.length; i++) i: split[i]
      };
      return Product(
        id: values[0]!,
        name: values[1]!,
        quantity: values[2]!,
        price: values[3]!,
      );
    }
    return null;
  }

  void addToList() {
    setState(() {
      Product product = new Product(
        id: '123',
        name: 'T-Shirt',
        quantity: '1',
        price: '15.17',
      );
      productList.add(product);
      calculateTotal();

      //_scannedProducts.add("alf");
    });
  }

  // void _navigateToCheckout(BuildContext context) {
  //   Navigator.of(context)
  //       .push(MaterialPageRoute(builder: (context) => UpiCheckout()));
  // }
/* 
  void launchUPIApp() async {
    String _url =
        'upi://pay?pa=8428021642@ybl&pn=Alister&am=1&tn=Test Payment&cu=INR';
    var result = await launch(_url);
    debugPrint(result.toString());
    if (result == true) {
      print("Done");
    } else if (result == false) {
      print("Fail");
    }
  } */

  void removeFromList() {
    setState(() {
      productList.clear();
      totalAmount = 0;
    });
  }

  void calculateTotal() {
    setState(() {
      if (!productList.isEmpty) {
        num sum = 0;
        for (var i = 0; i < productList.length; i++) {
          sum = sum + num.parse(productList[i]!.price);
        }
        totalAmount = sum;
      }
    });
  }

  num getTotal() {
    return totalAmount;
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      body: Flex(
        direction: Axis.vertical,
        children: <Widget>[
          Expanded(
              flex: 1,
              child: Container(
                  // First Element
                  child: QRView(key: _globalKey, onQRViewCreated: qr))),
          // Visibility(
          //   visible: isLoading,
          //   child: Center(
          //     child: CircularProgressIndicator(),
          //   ),
          // ),
          Expanded(
              flex: 1,
              child: Container(
                // Second Element
                //color: Color.fromARGB(255, 199, 245, 188),
                width: 1000,
                height: 1000,
                child: ListView.builder(
                  scrollDirection: Axis.vertical,
                  shrinkWrap: true,
                  itemCount: productList.length,
                  itemBuilder: (context, index) {
                    return Dismissible(
                        key: UniqueKey(),
                        // only allows the user swipe from right to left
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          setState(() {
                            productList.removeAt(index);
                            if (index == 0) {
                              totalAmount = 0;
                            }
                            calculateTotal();
                          });
                        },
                        // This will show up when the user performs dismissal action
                        // It is a red background and a trash icon
                        background: Container(
                          color: Color.fromARGB(255, 238, 91, 81),
                          margin: const EdgeInsets.symmetric(horizontal: 15),
                          alignment: Alignment.centerRight,
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        child: Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 15, vertical: 5),
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(productList[index]!.id),
                                backgroundColor:
                                    Color.fromARGB(255, 139, 139, 139),
                                foregroundColor: Color.fromARGB(255, 7, 7, 7),
                              ),
                              title: Text(productList[index]!.name),
                              subtitle: Text("x" +
                                  productList[index]!.quantity +
                                  " Price: " +
                                  productList[index]!.price),
                              trailing: const Icon(Icons.arrow_back),
                            )));
                  },
                ),
              )),
          SizedBox(
              child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              FloatingActionButton.small(
                onPressed: removeFromList,
                child: Icon(Icons.clear_all_outlined),
              ),
              FloatingActionButton.small(
                onPressed: addToList,
                child: Icon(Icons.add),
              ),
              FloatingActionButton.extended(
                //onPressed: addToList,
                onPressed: () {
                  //  launchUPIApp();
                  if (!productList.isEmpty) {
                    double sum = 0;
                    for (var i = 0; i < productList.length; i++) {
                      sum = sum + num.parse(productList[i]!.price);
                    }
                    totalAmount = sum;
                  }
                  _integration.openSession(amount: totalAmount);
                },
                label: Text('checkout'),
                icon: Icon(Icons.shopping_cart_checkout),
              ),
              Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: Colors.green),
                child: Padding(
                  padding: EdgeInsets.all(3.0),
                  child: Text(
                    "Total : $totalAmount",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              )
            ],
          )),
        ],
      ),
    );
  }
}
