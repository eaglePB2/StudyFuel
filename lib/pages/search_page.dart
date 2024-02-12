import 'package:flutter/material.dart';
import 'package:studyfuel/api/get_tags.dart';
import 'package:studyfuel/components/food_tile.dart';
import 'package:studyfuel/models/food.dart';
import 'package:studyfuel/pages/food_details_page.dart';
import 'package:studyfuel/theme/colors.dart';

class SearchPage extends StatefulWidget {
  final List<Food>? foodList;
  const SearchPage({super.key, required this.foodList});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late List<Food> displayList;
  late List<String> tagList;
  List<String> selectedTags = [];

  @override
  void initState() {
    super.initState();
    displayList = widget.foodList!.cast<Food>().toList();
    tagList = [];
    fetchTags();
  }

  void fetchTags() async {
    try {
      List<String> tags = await GetFoodApi.getTagsData();
      setState(() {
        tagList = tags;
        print(tags);
      });
    } catch (e) {
      // Handle the error, e.g., show an error message
      debugPrint('Error fetching tags: $e');
    }
  }

  void updateList(String value) {
    setState(() {
      displayList = widget.foodList!
          .where((element) =>
              element.name.toLowerCase().contains(value.toLowerCase()))
          .toList();

      // If no search value is provided, apply tag filtering
      if (value.isEmpty) {
        applyTagFilter();
      }
    });
  }

  void filterByTag(String selectedTag) {
    setState(() {
      if (selectedTags.contains(selectedTag)) {
        selectedTags.remove(selectedTag);
      } else {
        selectedTags.add(selectedTag);
      }

      // Apply tag filtering
      applyTagFilter();
    });
  }

  void applyTagFilter() {
    if (selectedTags.isEmpty) {
      // If no tags are selected, show all foods
      displayList = widget.foodList!.toList();
    } else {
      // Filter foods based on selected tags
      displayList = widget.foodList!
          .where((element) =>
              selectedTags.any((tag) => element.tags.contains(tag)))
          .toList();
    }
  }

  void navigateToFoodDetails(int index) {
    // Check if the index is valid
    if (index >= 0 && index < displayList.length) {
      if (!context.mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => FoodDetailsPage(
            food: displayList[index],
          ),
        ),
      );
    } else {
      debugPrint("[menu_page.dart] | Invalid index: $index");
    }
  }

  @override
  Widget build(BuildContext context) {
    print(tagList);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: primaryColorAlt,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          "Search for your food",
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              onChanged: (value) => updateList(value),
              style: const TextStyle(),
              decoration: InputDecoration(
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                  borderSide: BorderSide.none,
                ),
                hintText: "Enter the keywords",
                prefixIcon: const Icon(Icons.search),
                prefixIconColor: Colors.black,
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            // place the tags here
            const Text(
              "Popular Categories:",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Wrap(
              children: tagList.map((tag) => buildTag(tag)).toList(),
            ),
            const SizedBox(
              height: 20,
            ),
            Expanded(
              child: displayList.isNotEmpty
                  ? ListView.builder(
                      scrollDirection: Axis.vertical,
                      itemCount: displayList.length,
                      itemBuilder: (context, index) => FoodTile(
                        food: displayList[index],
                        onTap: () => {
                          navigateToFoodDetails(index),
                        },
                      ),
                    )
                  : Center(
                      child: Text("No Result is found.",
                          style: TextStyle(
                              color: Colors.grey[300],
                              fontSize: 22,
                              fontWeight: FontWeight.bold)),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTag(String tag) {
    bool isSelected = selectedTags.contains(tag);

    return GestureDetector(
      onTap: () => filterByTag(tag),
      child: Container(
        margin: const EdgeInsets.all(4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(tag, style: const TextStyle(color: Colors.black)),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}
