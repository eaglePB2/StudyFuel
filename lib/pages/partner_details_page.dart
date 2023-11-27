import 'package:flutter/material.dart';
import 'package:studyfuel/models/partners.dart';

class PartnerDetailsPage extends StatefulWidget {
  final Partner partner;
  const PartnerDetailsPage({super.key, required this.partner});

  @override
  State<PartnerDetailsPage> createState() => _PartnerDetailsPageState();
}

class _PartnerDetailsPageState extends State<PartnerDetailsPage> {
  late Partner partner;

  @override
  void initState() {
    super.initState();
    partner = widget.partner;
  }


  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}