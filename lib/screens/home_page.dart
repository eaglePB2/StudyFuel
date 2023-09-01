import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);
  static const routeName = '/home';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int count = 1;
  String data = 'home';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(data),
      ),
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                children: [
                  if (count == 1)
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Container(
                              color: Colors.red,
                              width: double.infinity,
                              height: 200,
                              child: const Text('data1'),
                            ),
                            Container(
                              color: Colors.red,
                              width: double.infinity,
                              height: 200,
                              child: const Text('data1'),
                            ),
                            Container(
                              color: Colors.red,
                              width: double.infinity,
                              height: 200,
                              child: const Text('data1'),
                            ),
                            Container(
                              color: Colors.red,
                              width: double.infinity,
                              height: 200,
                              child: const Text('data1'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (count == 2)
                    Expanded(
                      child: Container(
                        color: Colors.blue,
                        width: double.infinity,
                        child: const Text('data2'),
                      ),
                    ),
                  if (count == 3)
                    Expanded(
                      child: Container(
                        color: Colors.green,
                        width: double.infinity,
                        child: const Text('data3'),
                      ),
                    ),
                  if (count == 4)
                    Expanded(
                      child: Container(
                        color: Colors.yellow,
                        width: double.infinity,
                        child: const Text('data4'),
                      ),
                    ),
                  if (count == 5)
                    Expanded(
                      child: Container(
                        color: Colors.purple,
                        width: double.infinity,
                        child: InkWell(
                          child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 20),
                              width: double.infinity,
                              height: 25,
                              color: Colors.red,
                              child: const Text('data5')),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Container(
              color: Colors.deepPurple,
              width: double.infinity,
              height: 50,
              child: Wrap(
                direction: Axis.horizontal,
                children: [
                  InkWell(
                    onTap: () {
                      setState(() {
                        count = 1;
                        data = 'home';
                      });
                    },
                    child: Container(
                        width: MediaQuery.of(context).size.width / 5,
                        height: 50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.home,
                              color: Colors.white,
                            ),
                            Text(
                              'home',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        )),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        count = 2;
                        data = 'data2';
                      });
                    },
                    child: Container(
                        width: MediaQuery.of(context).size.width / 5,
                        height: 50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add,
                              color: Colors.white,
                            ),
                            Text(
                              'data2',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        )),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        count = 3;
                        data = 'data3';
                      });
                    },
                    child: Container(
                        width: MediaQuery.of(context).size.width / 5,
                        height: 50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add,
                              color: Colors.white,
                            ),
                            Text(
                              'data3',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        )),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        count = 4;
                        data = 'data4';
                      });
                    },
                    child: Container(
                        width: MediaQuery.of(context).size.width / 5,
                        height: 50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add,
                              color: Colors.white,
                            ),
                            Text(
                              'data4',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        )),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        count = 5;
                        data = 'data5';
                      });
                    },
                    child: Container(
                        width: MediaQuery.of(context).size.width / 5,
                        height: 50,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add,
                              color: Colors.white,
                            ),
                            Text(
                              'data5',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white),
                            ),
                          ],
                        )),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
