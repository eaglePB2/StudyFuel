import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:merchantfuel/Services/regex.dart';
import 'package:merchantfuel/api/get_partner.dart';
import 'package:merchantfuel/api/update_partner.dart';
import 'package:merchantfuel/components/custom_textbox.dart';
import 'package:merchantfuel/theme/colors.dart';

class PartnerDetailsPage extends StatefulWidget {
  Map<String, dynamic> partnerData;

  PartnerDetailsPage({super.key, required this.partnerData});

  @override
  State<PartnerDetailsPage> createState() => _PartnerDetailsPageState();
}

class _PartnerDetailsPageState extends State<PartnerDetailsPage> {
  Future<void> editField(String field, String key,
      {bool onlyNumbers = false}) async {
    String newValue = "";
    final validator = RegExInputFormatter.withRegex('^\$|^([0-9]{0,11})?\$');
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          "Edit $field",
          style: const TextStyle(color: Colors.white),
        ),
        content: onlyNumbers
            ? TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: field,
                  hintStyle: const TextStyle(color: Colors.grey),
                ),
                onChanged: (value) {
                  newValue = value;
                },
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  validator
                ],
                keyboardType: TextInputType.number,
              )
            : TextField(
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Enter new $field",
                  hintStyle: const TextStyle(color: Colors.grey),
                ),
                onChanged: (value) {
                  newValue = value;
                },
              ),
        actions: [
          // cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),

          // save
          TextButton(
            onPressed: () => Navigator.of(context).pop(newValue),
            child: const Text(
              "Save",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );

    // Update firestore time!
    if (newValue.trim().isNotEmpty) {
      // update if changed value
      Map<String, dynamic> optimizedData = widget.partnerData['data'];
      optimizedData[key] = newValue;

      //Compress to 1 layer
      optimizedData["business_start_time"] =
          formatTime(optimizedData['businesshour'][0]['start_time']);
      optimizedData["business_end_time"] =
          formatTime(optimizedData['businesshour'][0]['end_time']);
      optimizedData["rest_start_time"] =
          formatTime(optimizedData['resthour'][0]['start_time']);
      optimizedData["rest_end_time"] =
          formatTime(optimizedData['resthour'][0]['end_time']);
      optimizedData["is_sunday"] =
          optimizedData['days'][0]['is_sunday'] == 1 ? true : false;
      optimizedData["is_monday"] =
          optimizedData['days'][0]['is_monday'] == 1 ? true : false;
      optimizedData["is_tuesday"] =
          optimizedData['days'][0]['is_tuesday'] == 1 ? true : false;
      optimizedData["is_wednesday"] =
          optimizedData['days'][0]['is_wednesday'] == 1 ? true : false;
      optimizedData["is_thursday"] =
          optimizedData['days'][0]['is_thrusday'] == 1 ? true : false;
      optimizedData["is_friday"] =
          optimizedData['days'][0]['is_friday'] == 1 ? true : false;
      optimizedData["is_saturday"] =
          optimizedData['days'][0]['is_saturday'] == 1 ? true : false;
      //String base64EncodedImage = base64Encode(utf8.encode(optimizedData['partner_image']));
      // String prunedBase64 = pruneBase64Prefix(optimizedData['partner_image']);
      //optimizedData['partner_image'] = base64EncodedImage;

      print("Data is:");
      print(optimizedData);

      var res = await UpdatePartnerApi.postData(
          'partner/${optimizedData["id"]}/update', optimizedData);
      var body = json.decode(res);
      debugPrint(res);

      if (body['success'] == true) {
        // If the post is successful, refresh the data here
        await refreshData();
      }
    }
  }

  Future<void> refreshData() async {
    try {
      var refreshedData = await PartnerApi.getPartnerData('your_api_url');
      // Handle the refreshed data as needed
      // For example, update the state with the new data
      setState(() {
        widget.partnerData = refreshedData;
      });
    } catch (e) {
      // Handle the error if refreshing the data fails
      print('Error refreshing data: $e');
    }
  }

  String pruneBase64Prefix(String base64String) {
    const String base64Prefix = 'data:image/jpeg;base64,/9j/';
    return base64String.startsWith(base64Prefix)
        ? base64String.substring(base64Prefix.length)
        : base64String;
  }

  String formatTime(String time) {
    List<String> timeParts = time.split(':');
    return '${timeParts[0]}:${timeParts[1]}';
  }

  bool validateMobileInput(String value, bool onlyNumbers) {
    if (onlyNumbers) {
      // Validation for mobile number using the provided regex
      RegExp mobileNumberRegex = RegExp(r'0(1[0-9]{1,2})?[0-9]{9,10}$');
      if (!mobileNumberRegex.hasMatch(value)) {
        // Show error message
        showErrorMessage("Mobile number is incorrect");
        return false;
      }
    }
    return true;
  }

  Future<void> showErrorMessage(String message) async {
    await showDialog(
        context: context,
        builder: (context) => AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text(
                "Error",
                style: TextStyle(color: Colors.white),
              ),
              content: Text(
                message,
                style: const TextStyle(color: Colors.red),
              ),
              actions: [
                // OK button
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close the error dialog
                    editField('phone number', "phone", onlyNumbers: true);
                  },
                  child: const Text(
                    "OK",
                    style: TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ));
  }

  Future<void> editDaysAvailability(Map<String, dynamic> optimizedData) async {
    bool monday = optimizedData['days'][0]['is_monday'] == 1 ? true : false;
    bool tuesday = optimizedData['days'][0]['is_tuesday'] == 1 ? true : false;
    bool wednesday =
        optimizedData['days'][0]['is_wednesday'] == 1 ? true : false;
    bool thursday = optimizedData['days'][0]['is_thursday'] == 1 ? true : false;
    bool friday = optimizedData['days'][0]['is_friday'] == 1 ? true : false;
    bool saturday = optimizedData['days'][0]['is_saturday'] == 1 ? true : false;
    bool sunday = optimizedData['days'][0]['is_sunday'] == 1 ? true : false;

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text(
          "Edit Days Availability",
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buildDayCheckbox('Monday', monday, (value) => monday = value!),
            buildDayCheckbox('Tuesday', tuesday, (value) => tuesday = value!),
            buildDayCheckbox(
                'Wednesday', wednesday, (value) => wednesday = value!),
            buildDayCheckbox(
                'Thursday', thursday, (value) => thursday = value!),
            buildDayCheckbox('Friday', friday, (value) => friday = value!),
            buildDayCheckbox(
                'Saturday', saturday, (value) => saturday = value!),
            buildDayCheckbox('Sunday', sunday, (value) => sunday = value!),
          ],
        ),
        actions: [
          // cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),

          // save
          TextButton(
            onPressed: () {
              // Save the selected days here
              Navigator.pop(context);
            },
            child: const Text(
              "Save",
              style: TextStyle(
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _buildDaysAvailabilityEditor(
      Map<String, dynamic> optimizedData) async {
    await editDaysAvailability(optimizedData);
  }

  Future<void> pickTime(
      BuildContext context, String field, String timeField) async {
    TimeOfDay? startTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (startTime != null) {
      TimeOfDay? endTime = await showTimePicker(
        context: context,
        initialTime: startTime,
      );

      if (endTime != null) {
        DateTime startDateTime =
            DateTime(1, 1, 1, startTime.hour, startTime.minute);
        DateTime endDateTime = DateTime(1, 1, 1, endTime.hour, endTime.minute);

        if (endDateTime.isAfter(startDateTime)) {
          String formattedStartTime =
              "${startTime.hour}:${startTime.minute}:00";
          String formattedEndTime = "${endTime.hour}:${endTime.minute}:00";

          // Update your data here based on 'field', 'timeField', 'formattedStartTime', and 'formattedEndTime'
          // For example, if field is 'businesshour', update optimizedData['businesshour'][0]['start_time'] and ['end_time']
        } else {
          // Show an error message or handle the case where the end time is earlier than the start time
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                  'Error editing your time: End time should be later than start time.'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> optimizedData = widget.partnerData['data'];
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your profile"),
        backgroundColor: primaryColorAlt,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // user details
            Padding(
              padding: const EdgeInsets.only(left: 25.0),
              child: Text(
                "Personal Accounts",
                style: GoogleFonts.bebasNeue(
                  fontSize: 24,
                ),
              ),
            ),

            CustomTextBox(
              text: optimizedData['partner_name'],
              sectionName: "Your name",
              onPressed: () => editField('partner name', 'partner_name'),
            ),

            CustomTextBox(
              text: optimizedData['phone'],
              sectionName: "Your mobile phone",
              onPressed: () =>
                  editField('mobile phone', 'phone', onlyNumbers: true),
            ),

            const SizedBox(height: 20),

            // user details
            Padding(
              padding: const EdgeInsets.only(left: 25.0),
              child: Text(
                "Business Information",
                style: GoogleFonts.bebasNeue(
                  fontSize: 24,
                ),
              ),
            ),

            CustomTextBox(
              text: optimizedData['shop_name'],
              sectionName: "Your shop name",
              onPressed: () => editField('shop name', 'shop_name'),
            ),

            CustomTextBox(
              text: optimizedData['shop_email'],
              sectionName: "Your business email",
              onPressed: () => editField('business email', 'shop_email'),
            ),

            CustomTextBox(
              text: optimizedData['address'],
              sectionName: "Your shop address",
              onPressed: () => editField('shop address', 'address'),
            ),

            CustomTextBox(
              text: optimizedData['tags'],
              sectionName: "Your shop tags",
              onPressed: () => editField('shop tags', 'tags'),
            ),

            const SizedBox(height: 20),

            // user details
            Padding(
              padding: const EdgeInsets.only(left: 25.0),
              child: Text(
                "Business Hours",
                style: GoogleFonts.bebasNeue(
                  fontSize: 24,
                ),
              ),
            ),

            CustomTextBox(
              text:
                  "${optimizedData['businesshour'][0]['start_time']} - ${optimizedData['businesshour'][0]['end_time']}",
              sectionName: "Business range",
              onPressed: () => pickTime(context, 'businesshour', 'start_time'),
            ),

            CustomTextBox(
              text:
                  "${optimizedData['resthour'][0]['start_time']} - ${optimizedData['resthour'][0]['end_time']}",
              sectionName: "Rest range",
              onPressed: () => pickTime(context, 'resthour', 'start_time'),
            ),

            CustomTextBox(
              text: "",
              sectionName: "Days Availability",
              onPressed: () => _buildDaysAvailabilityEditor(optimizedData),
              child: Column(
                children: [
                  buildDayAvailability(
                      'Monday', optimizedData['days'][0]['is_monday']),
                  buildDayAvailability(
                      'Tuesday', optimizedData['days'][0]['is_tuesday']),
                  buildDayAvailability(
                      'Wednesday', optimizedData['days'][0]['is_wednesday']),
                  buildDayAvailability(
                      'Thursday', optimizedData['days'][0]['is_thursday']),
                  buildDayAvailability(
                      'Friday', optimizedData['days'][0]['is_friday']),
                  buildDayAvailability(
                      'Saturday', optimizedData['days'][0]['is_saturday']),
                  buildDayAvailability(
                      'Sunday', optimizedData['days'][0]['is_sunday']),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDayCheckbox(
      String day, bool value, ValueChanged<bool?> onChanged) {
    return CheckboxListTile(
      title: Text(
        day,
        style: const TextStyle(
          color: Colors.white,
        ),
      ),
      value: value,
      onChanged: (newValue) {
        setState(() {
          onChanged(newValue);
        });
      },
      controlAffinity: ListTileControlAffinity.leading,
      tileColor: Colors.grey[800],
      checkColor: Colors.white,
    );
  }

  Widget buildDayAvailability(String day, int availability) {
    return Row(
      children: [
        Text(day),
        Icon(availability == 1 ? Icons.check : Icons.close),
        const SizedBox(width: 8),
      ],
    );
  }
}
