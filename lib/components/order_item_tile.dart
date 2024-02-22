import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:studyfuel/api/get_status_name.dart';
import 'package:studyfuel/api/update_rating.dart';
import 'package:studyfuel/theme/colors.dart';

class OrderTile extends StatefulWidget {
  final order;
  final void Function()? onTap;

  const OrderTile({
    super.key,
    required this.order,
    required this.onTap,
  });

  @override
  State<OrderTile> createState() => _OrderTileState();
}

class _OrderTileState extends State<OrderTile> {
  double userRating = 0;
  bool starPressed = false;
  bool ratingSaved = false;
  final String ratingStatusKey = 'rating_status';

  @override
  void initState() {
    super.initState();
    userRating = widget.order.ratingValue.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    Future<String> getStatusName(int statusId) async {
      // Replace this with your actual API result
      Map<int, String> statusMap = await GetStatusApi.getData();
      return statusMap[statusId] ?? "Unknown Status";
    }

    //print(widget.order.ratingValue);
    Brightness currentBrightness = MediaQuery.of(context).platformBrightness;

    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        decoration: BoxDecoration(
          color: (currentBrightness == Brightness.light)
              ? Colors.grey[100]
              : Colors.grey[500],
          borderRadius: BorderRadius.circular(20),
        ),
        margin: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Capsule Image?
            Row(
              children: [
                const Icon(Icons.tag),
                const SizedBox(width: 5),

                // Status & Price
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FutureBuilder<String>(
                        future: getStatusName(widget.order.productStatus),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Text(
                                "Loading..."); // Or a loading indicator
                          } else if (snapshot.hasError) {
                            return Text("Error: ${snapshot.error}");
                          } else {
                            return Text(
                              snapshot.data ?? "Unknown Status",
                              style: const TextStyle(color: primaryColorAlt),
                            );
                          }
                        },
                      ),
                      Text(
                        // widget.order.productName.length > 20
                        //     ? '${widget.order.productName.substring(0, 20)}...' // Display up to 20 characters
                        //     : widget.order.productName,
                        widget.order.productName,
                        style: GoogleFonts.notoSansMono(fontSize: 14),
                        overflow: TextOverflow.visible,
                        // maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            //Partner Name
            Row(
              children: [
                const Icon(Icons.store),
                const SizedBox(width: 5),
                Text(
                  widget.order.partnerName,
                  style: GoogleFonts.notoSansMono(fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 10),
            //Shop Phone
            Row(
              children: [
                const Icon(Icons.phone),
                const SizedBox(width: 5),
                Text(
                  widget.order.shopPhone,
                  style: GoogleFonts.notoSansMono(fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 10),
            //Shop Address
            Row(
              children: [
                const Icon(Icons.location_on),
                const SizedBox(width: 5),
                Text(
                  widget.order.shopAddress,
                  style: GoogleFonts.notoSansMono(fontSize: 14),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Quantity and Price
            Row(
              children: [
                const Icon(Icons.countertops),
                const SizedBox(width: 5),

                // Quantity
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Quantity",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    Text(widget.order.productQuantity.toString()),
                  ],
                ),
                const SizedBox(width: 70),

                const Icon(Icons.price_change),
                const SizedBox(width: 5),

                // Price
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Price",
                      style: TextStyle(color: Colors.grey[700]),
                    ),
                    Text("RM ${widget.order.productPrice.toStringAsFixed(2)}"),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Rating System (if productStatus is 6)
            if (widget.order.productStatus == 6) ...[
              const SizedBox(height: 20),
              Text(
                "Rate this product",
                style: TextStyle(color: Colors.grey[700]),
              ),
              const SizedBox(height: 5),
              RatingBarWidget(
                ignoreGestures:
                    ratingSaved, // Disable gestures if rating is saved
                initialRating: userRating,
                onRatingUpdate: (newRating) {
                  setState(() {
                    userRating = newRating;
                    starPressed =
                        true; // Update starPressed when a star is pressed
                  });
                },
              ),
              const SizedBox(height: 10),
              // Show the ElevatedButton only if the rating is not saved and a star is pressed
              if (!ratingSaved)
                ElevatedButton(
                  onPressed: (starPressed && userRating != 0)
                      ? () async {
                          try {
                            print(userRating);
                            UpdateRatingApi updateRatingApi = UpdateRatingApi();
                            Response response = await updateRatingApi.postData(
                                "rating/store",
                                widget.order.productID,
                                widget.order.OrderID,
                                userRating);

                            if (response.statusCode == 200) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'You had successfully rated this product!'),
                                ),
                              );
                              setState(() {
                                ratingSaved =
                                    true; // Update the ratingSaved variable
                              });
                            }
                          } catch (e) {
                            print("Error: $e");
                            // Handle the error as needed
                          }
                        }
                      : null, // Disable button if a star is not pressed or rating is 0
                  child: const Text("Save Rating"),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class RatingBarWidget extends StatelessWidget {
  final double initialRating;
  final bool ignoreGestures;
  final ValueChanged<double> onRatingUpdate;

  const RatingBarWidget({
    super.key,
    required this.initialRating,
    required this.ignoreGestures,
    required this.onRatingUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return RatingBar.builder(
      ignoreGestures: ignoreGestures,
      initialRating: initialRating,
      minRating: 1,
      direction: Axis.horizontal,
      allowHalfRating: false,
      itemCount: 5,
      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0),
      itemBuilder: (context, _) => const Icon(
        Icons.star,
        color: Colors.amber,
      ),
      onRatingUpdate: onRatingUpdate,
    );
  }
}
