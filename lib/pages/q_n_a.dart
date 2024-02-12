import 'package:flutter/material.dart';
import 'package:studyfuel/theme/colors.dart';


class QNA extends StatelessWidget {
  const QNA({super.key});

  @override
  Widget build(BuildContext context) {
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Remove the debug ribbon
      theme: ThemeData(
        brightness: currentBrightness,
        primaryColor: primaryColorAlt,
      ),
      home: Scaffold(
        appBar: AppBar(
          leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back)),
          title: const Text("Common FAQ Section"),
          elevation: 0,
          backgroundColor: primaryColorAlt,
        ),
        body: const QnaSection(),
      ),
    );
  }
}

class QNATile extends StatelessWidget {
  const QNATile({
    super.key,
    required this.title,
    required this.children,
  });

  final Widget title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      title: title,
      children: children,
    );
  }
}

class QnaSection extends StatelessWidget {
  const QnaSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        QNATile(
          title: Text('What is StudyFuel?'),
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Studyfuel is a new food delivery platform for all MMU affiliates. \nIt is aimed to decrease the time taken to queue etc.'),
            ),
          ],
        ),
        QNATile(
          title: Text('Can I cancel the order after I had ordered the food?'),
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('No, you can\'t modify the reservation details after successfully order the food. Please check our helpline or contact us directly to inquire about that.'),
            ),
          ],
        ),
         QNATile(
          title: Text('What is the primary customers for using this application?'),
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('The primary source of customers are from students, teachers or workers in MMU, with only supporting the stalls around the university itself.'),
            ),
          ],
        ),
        QNATile(
          title: Text('How to complete the order?'),
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Go to Order -> Click the QR icon on right top corner, then scan the QR provided by partners to complete the order.'),
            ),
          ],
        ),
        QNATile(
          title: Text('What kind of payment is supported?'),
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Align(
                alignment: Alignment.topLeft,
                child: Text('Currently we are only support Paypal as payment.')
                ),
            ),
          ],
        ),
      ],
    );
  }
}
