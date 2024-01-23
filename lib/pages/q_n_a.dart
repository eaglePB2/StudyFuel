import 'package:flutter/material.dart';
import 'package:studyfuel/theme/colors.dart';


class QNA extends StatelessWidget {
  const QNA({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // Remove the debug ribbon
      home: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          title: const Text("Q&A Section"),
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
          title: Text('Do you accommodate dietary restrictions or special requests for reservations?'),
          children: [
            Padding(
              padding: EdgeInsets.all(8.0),
              child: Text('Yes, we are happy to accommodate dietary restrictions or special requests. Please inform us of any specific requirements when making your reservation, and we will do our best to meet your needs.'),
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
      ],
    );
  }
}
