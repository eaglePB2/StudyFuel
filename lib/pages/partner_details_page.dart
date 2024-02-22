import 'package:flutter/material.dart';
import 'package:studyfuel/api/get_food.dart';
import 'package:studyfuel/components/food_tile.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/pages/food_details_page.dart';
import 'package:studyfuel/theme/colors.dart';

class PartnerDetailsPage extends StatefulWidget {
  final Map<String, dynamic> partnerData;

  const PartnerDetailsPage({super.key, required this.partnerData});

  @override
  State<PartnerDetailsPage> createState() => _PartnerDetailsPageState();
}

class _PartnerDetailsPageState extends State<PartnerDetailsPage> {
  late Map<String, dynamic> partner;

  @override
  void initState() {
    super.initState();
    partner = widget.partnerData;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: primaryColorAlt,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Row(
          children: [
            SizedBox(
                width:
                    8), // Adjust spacing between arrow icon and text if needed
            Text(
              'Partner Detail',
              style: TextStyle(
                color: Colors.white, // Adjust text color as needed
                fontSize: 18, // Adjust font size as needed
                fontWeight: FontWeight.bold, // Adjust font weight as needed
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(),
              _buildPartnerInfo(),
              _buildFoodList(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0),
            child: Container(
              height: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height * 0.2
                  : MediaQuery.of(context).size.height * 0.3,
              width: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height * 0.2
                  : MediaQuery.of(context).size.height * 0.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey[300],
                image: DecorationImage(
                  image: NetworkImage(partner['headerImage']),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerInfo() {
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            partner['name'],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Text(
            partner['tags'],
            style: const TextStyle(fontWeight: FontWeight.normal),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildOperatingHours(
                  Icons.timer_outlined, partner['businesshour'][0]),
              const SizedBox(width: 20),
              _buildOperatingHours(
                  Icons.timer_off_outlined, partner['resthour'][0],
                  color: Colors.red),
            ],
          ),
          const SizedBox(height: 10),
          _buildActiveDays(),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => _showContactInfoDialog(context),
            child: const Text('Contact'),
          ),
        ],
      ),
    );
  }

  Widget _buildOperatingHours(IconData icon, Map<String, dynamic> hour,
      {Color? color}) {
    return Column(
      children: [
        Icon(icon, color: color),
        Text(
          '${hour['start_time'].substring(0, 5)} ~ ${hour['end_time'].substring(0, 5)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildActiveDays() {
    final List<String> activeDays = _getActiveDays();
    return Column(
      children: [
        const Text(
          'Business Days:',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        Text(activeDays.join(', ')),
      ],
    );
  }

  List<String> _getActiveDays() {
    const List<String> dayNames = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun'
    ];
    final List<String> activeDays = [];
    final List<int> apiDays =
        partner['days'][0].values.toList().sublist(2).cast<int>();

    for (int i = 0; i < apiDays.length; i++) {
      if (apiDays[i] == 1) {
        activeDays.add(dayNames[i]);
      }
    }
    return activeDays;
  }

  Widget _buildFoodList() {
    return FutureBuilder<List<Food>>(
      future: GetFoodApi.getPublicData("products"),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData) {
            final List<Food>? foods = snapshot.data;
            if (foods != null && foods.isNotEmpty) {
              final List<Food> partnerFoods = foods
                  .where((food) => food.partnerId == partner['id'])
                  .toList();
              if (partnerFoods.isNotEmpty) {
                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: partnerFoods.length,
                  itemBuilder: (context, index) => FoodTile(
                    food: partnerFoods[index],
                    onTap: () => _navigateToFoodDetails(index, partnerFoods),
                  ),
                );
              } else {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'This Partner doesn\'t sell any food/beverages yet or is on rest.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
            } else {
              return const Center(child: Text('No data available.'));
            }
          } else if (snapshot.hasError) {
            return Center(child: Text('Error loading data: ${snapshot.error}'));
          }
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }

  void _showContactInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(partner['name']),
          content: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Email: ${partner['shopEmail']}'),
              Text('Owner: ${partner['owner']}'),
              Text('Location: ${partner['location'] ?? 'Not specified'}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToFoodDetails(int index, List<Food> partnerFoods) async {
    if (index >= 0 && index < partnerFoods.length) {
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FoodDetailsPage(
            food: partnerFoods[index],
          ),
        ),
      );
    } else {
      debugPrint("[partner_details_page.dart] | Invalid index: $index");
    }
  }
}
