import 'package:flutter/material.dart';
import 'package:studyfuel/api/get_history.dart';
import 'package:studyfuel/components/history_tile.dart';
import 'package:studyfuel/models/history.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: FutureBuilder<List<History>>(
        future: CallHistoryApi.postData("order")
            .then((dynamic data) => data.cast<History>().toList()),
        builder: (context, snapshot) {
          //debugPrint("ding");
          if (snapshot.connectionState == ConnectionState.done) {
            List<History>? histories = snapshot.data;

            if (histories != null && histories.isNotEmpty) {
              return Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(top: 15),
                  scrollDirection: Axis.vertical,
                  itemCount: histories.length,
                  itemBuilder: (context, index) => HistoryTile(
                    history: histories[index],
                    onTap: () => navigateToHistoryDetails(index),
                  ),
                ),
              );
            } else {
              return const Center(child: Text('No data available.'));
            }
          } else if (snapshot.hasError) {
            return Center(
                child: Text('Error loading data: ${snapshot.error}'));
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }

  //navigation
  void navigateToHistoryDetails(int index) async {
    /*
    // Load the list of histories from JSON
    List<dynamic> history = await CallHistoryApi.postData("history");

    // Check if the index is valid
    if (index >= 0 && index < history.length) {
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const HistoryPage(
              //food: history[index],
              ),
        ),
      );
    } else {
      print("Invalid index: $index");
    }
    */
  }
}
