// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:merchantfuel/Services/regex.dart';
import 'package:merchantfuel/api/get_partner.dart';
import 'package:merchantfuel/api/update_partner.dart';
import 'package:merchantfuel/components/custom_textbox.dart';
import 'package:merchantfuel/components/custom_time_picker.dart';
import 'package:merchantfuel/theme/colors.dart';
import 'package:merchantfuel/components/custom_checkbox_days.dart';

class PartnerDetailsPage extends StatefulWidget {
  Map<String, dynamic> partnerData;

  PartnerDetailsPage({super.key, required this.partnerData});

  @override
  State<PartnerDetailsPage> createState() => _PartnerDetailsPageState();
}

class _PartnerDetailsPageState extends State<PartnerDetailsPage> {
  List<String> tagList = [];

  String descriptionText(String key) {
    if (key == "phone") {
      return "Your phone number should start from 01X, no dashes needed.";
    } else if (key == "address") {
      return "Your address format should be like: \n<Venue>, <Room Code>, <MMU?>";
    } else if (key == "tags") {
      return "The tags is separated with comma (,).";
    } else {
      return "";
    }
      
  }

  Future<void> editField(String field, String key,
      {bool onlyNumbers = false, bool isEmail = false}) async {
    Map<String, dynamic> optimizedData = widget.partnerData['data'];
    String newValue = "";
    //final validator = RegExInputFormatter.withRegex('^\$|^([0-9]{0,11})?\$');
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text(
          "Edit $field",
          style: const TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              buildTextFormField(optimizedData[key], onlyNumbers, isEmail,
                  (value) {
                newValue = value;
              }),
              Text(
                descriptionText(key),
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ],
          ),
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
            onPressed: () async {
              if (validateMobileInput(newValue, onlyNumbers) &&
                  validateEmail(newValue, isEmail)) {
                Navigator.of(context).pop();
                await handleSaveAction(newValue, optimizedData, key, field);
              }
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

  Widget buildTextFormField(String initialValue, bool onlyNumbers, bool isEmail,
      ValueChanged<String> onChanged) {
    return onlyNumbers
        ? TextFormField(
            autofocus: true,
            initialValue: initialValue,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: "Enter new value",
              hintStyle: TextStyle(color: Colors.grey),
            ),
            onChanged: onChanged,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              RegExInputFormatter.withRegex('^\$|^([0-9]{0,11})?\$')
            ],
            keyboardType: TextInputType.number,
          )
        : isEmail
            ? TextFormField(
                autofocus: true,
                initialValue: initialValue,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Enter new email",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                onChanged: onChanged,
              )
            : TextFormField(
                autofocus: true,
                initialValue: initialValue,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "Enter new value",
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                onChanged: onChanged,
              );
  }

  Future<void> handleSaveAction(String newValue,
      Map<String, dynamic> optimizedData, String key, String field) async {
    if (newValue.trim().isNotEmpty) {
      // update if changed value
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
          optimizedData['days'][0]['is_thursday'] == 1 ? true : false;
      optimizedData["is_friday"] =
          optimizedData['days'][0]['is_friday'] == 1 ? true : false;
      optimizedData["is_saturday"] =
          optimizedData['days'][0]['is_saturday'] == 1 ? true : false;
      optimizedData['is_break'] = optimizedData['resthour'][0]['is_break'];
      //String base64EncodedImage = base64Encode(utf8.encode(optimizedData['partner_image']));
      // String prunedBase64 = pruneBase64Prefix(optimizedData['partner_image']);
      //optimizedData['partner_image'] = base64EncodedImage;

      debugPrint("Data is: \n$optimizedData");

      var res = await UpdatePartnerApi.postData(
          'partner/${optimizedData["id"]}/update', optimizedData);
      var body = json.decode(res);
      debugPrint(res);

      if (body['success'] == true) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text('Edit Successful! \nEdited data: $field -> $newValue.'),
          ),
        );
      } else {
        String eMessage = body['message'];
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Edit Failed! \n$eMessage'),
          ),
        );
      }

      await refreshData();
    }
  }

  Future<void> handleTimeAction(String startTime, String endTime,
      Map<String, dynamic> optimizedData, String key, bool changes) async {
    String formatTime(String time) {
      List<String> components = time.split(':');
      return '${components[0]}:${components[1]}';
    }

    if (key == "businesshour") {
      optimizedData["business_start_time"] = formatTime(startTime);
      optimizedData["business_end_time"] = formatTime(endTime);
      optimizedData["rest_start_time"] =
          formatTime(optimizedData['resthour'][0]['start_time']);
      optimizedData["rest_end_time"] =
          formatTime(optimizedData['resthour'][0]['end_time']);
    } else if (key == "resthour") {
      optimizedData["rest_start_time"] = formatTime(startTime);
      optimizedData["rest_end_time"] = formatTime(endTime);
      optimizedData["business_start_time"] =
          formatTime(optimizedData['businesshour'][0]['start_time']);
      optimizedData["business_end_time"] =
          formatTime(optimizedData['businesshour'][0]['end_time']);
      optimizedData["is_break"] = changes;
    }

    optimizedData["is_sunday"] =
        optimizedData['days'][0]['is_sunday'] == 1 ? true : false;
    optimizedData["is_monday"] =
        optimizedData['days'][0]['is_monday'] == 1 ? true : false;
    optimizedData["is_tuesday"] =
        optimizedData['days'][0]['is_tuesday'] == 1 ? true : false;
    optimizedData["is_wednesday"] =
        optimizedData['days'][0]['is_wednesday'] == 1 ? true : false;
    optimizedData["is_thursday"] =
        optimizedData['days'][0]['is_thursday'] == 1 ? true : false;
    optimizedData["is_friday"] =
        optimizedData['days'][0]['is_friday'] == 1 ? true : false;
    optimizedData["is_saturday"] =
        optimizedData['days'][0]['is_saturday'] == 1 ? true : false;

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

  Future<void> handleDayAction(Map<String, bool> selectedDays,
      Map<String, dynamic> optimizedData) async {
    optimizedData["rest_start_time"] =
        formatTime(optimizedData['resthour'][0]['start_time']);
    optimizedData["rest_end_time"] =
        formatTime(optimizedData['resthour'][0]['end_time']);
    optimizedData["business_start_time"] =
        formatTime(optimizedData['businesshour'][0]['start_time']);
    optimizedData["business_end_time"] =
        formatTime(optimizedData['businesshour'][0]['end_time']);
    optimizedData['is_break'] = optimizedData['resthour'][0]['is_break'];

    optimizedData["is_sunday"] = selectedDays['sunday']! ? 1 : 0;
    optimizedData["is_monday"] = selectedDays['monday']! ? 1 : 0;
    optimizedData["is_tuesday"] = selectedDays['tuesday']! ? 1 : 0;
    optimizedData["is_wednesday"] = selectedDays['wednesday']! ? 1 : 0;
    optimizedData["is_thursday"] = selectedDays['thursday']! ? 1 : 0;
    optimizedData["is_friday"] = selectedDays['friday']! ? 1 : 0;
    optimizedData["is_saturday"] = selectedDays['saturday']! ? 1 : 0;

    debugPrint("Data is: \n$optimizedData");

    var res = await UpdatePartnerApi.postData(
        'partner/${optimizedData["id"]}/update', optimizedData);
    var body = json.decode(res);
    debugPrint(res);

    if (body['success'] == true) {
      // If the post is successful, refresh the data here
      await refreshData();
    }
  }

  Future<void> refreshData() async {
    try {
      widget.partnerData = await PartnerApi.getPartnerData('partner/show');
      setState(() {
        widget.partnerData;
      });
    } catch (e) {
      debugPrint('Error refreshing data: $e');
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

  void _removeTag(String tag) {
    tagList.remove(tag);
    String tagsString = tagList.join(', ');
    Map<String, dynamic> optimizedData = widget.partnerData['data'];
    handleSaveAction(tagsString, optimizedData, "tags", "tags");
    setState(() {});
  }

  bool validateEmail(String value, bool isEmail) {
    if (isEmail) {
      RegExp regex = RegExp(r'^[\w\.-]+@[a-zA-Z\d\.-]+\.[a-zA-Z]{2,}$');
      if (!regex.hasMatch(value)) {
        showErrorMessage('Email address format is incorrect.');
        return false;
      }
    }

    return true;
  }

  bool validateMobileInput(String value, bool onlyNumbers) {
    if (onlyNumbers) {
      RegExp mobileNumberRegex = RegExp(r'0(1[0-9]{1,2})?[0-9]{9,10}$');
      if (!mobileNumberRegex.hasMatch(value)) {
        showErrorMessage("Mobile number format is incorrect.");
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
                TextButton(
                  onPressed: () {
                    Navigator.pop(context); // Close the error dialog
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

  Future<void> pickTime(
      BuildContext context, String field, String timeField) async {
    TimeOfDay? selectedStartTime = TimeOfDay.now(), selectedEndTime = TimeOfDay.now();
    String label = "";
    bool changes = true;
    Map<String, dynamic> optimizedData = widget.partnerData['data'];

    if (field == "businesshour") {
      label = "Business";
    } else if (field == "resthour") {
      // Show a confirmation dialog for adding rest time
      bool? addRestTime = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Add Rest Time?'),
          content: const Text('Do you want to add rest time?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Yes'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No'),
            ),
          ],
        ),
      );

      if (addRestTime == false) {
        changes = false;
        handleTimeAction(selectedStartTime.toString(), selectedEndTime.toString(), optimizedData, field, changes);
        return; // User chose not to add rest time
      }

      changes = true;
      label = "Rest";
    }

    await showDialog(
      context: context,
      builder: (context) => CustomTimePickerDialog(
        title: '$label Start Time',
        childrenText: 'Select your ${label.toLowerCase()} start time:',
        initialTime: TimeOfDay.now(),
        onSelected: (selectedTime) {
          selectedStartTime = selectedTime;
        },
      ),
    );

    if (!context.mounted || selectedStartTime == null) return;

    await showDialog(
      context: context,
      builder: (context) => CustomTimePickerDialog(
        title: '$label End Time',
        childrenText: 'Select your ${label.toLowerCase()} end time:',
        initialTime: selectedStartTime!,
        onSelected: (selectedTime) {
          selectedEndTime = selectedTime;
        },
      ),
    );

    if (selectedEndTime != null) {
      DateTime startDateTime =
          DateTime(2, 2, selectedStartTime!.hour, selectedStartTime!.minute);
      DateTime endDateTime =
          DateTime(2, 2, selectedEndTime!.hour, selectedEndTime!.minute);

      if (endDateTime.isAfter(startDateTime)) {
        String formattedStartTime =
            "${selectedStartTime!.hour.toString().padLeft(2, '0')}:${selectedStartTime!.minute.toString().padLeft(2, '0')}";

        String formattedEndTime =
            "${selectedEndTime!.hour.toString().padLeft(2, '0')}:${selectedEndTime!.minute.toString().padLeft(2, '0')}";

        String businessStartTimeString =
            optimizedData['businesshour'][0]['start_time'];

        String businessEndTimeString =
            optimizedData['businesshour'][0]['end_time'];

        if (field == "resthour") {
          DateTime businessStartTime =
              DateTime.parse('1970-01-01 $businessStartTimeString');
          DateTime businessEndTime =
              DateTime.parse('1970-01-01 $businessEndTimeString');

          DateTime restStartTime =
              DateTime.parse('1970-01-01 $formattedStartTime');
          DateTime restEndTime = DateTime.parse('1970-01-01 $formattedEndTime');

          if (restStartTime.isBefore(businessStartTime) ||
              restEndTime.isAfter(businessEndTime)) {
            // Show an error message or handle the case where the rest time is not within business time
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content:
                    Text('Error: Rest time should be within business time.'),
              ),
            );
            return;
          }
        }

        handleTimeAction(
            formattedStartTime, formattedEndTime, optimizedData, field, changes);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Edit Successful! \nYour $label time is set to $formattedStartTime ~ $formattedEndTime'),
          ),
        );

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

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> optimizedData = widget.partnerData['data'];
    print(optimizedData['resthour'][0]['is_break']);
    return Scaffold(
      appBar: AppBar(
        title: const Text("Your profile"),
        backgroundColor: primaryColorAlt,
      ),
      body: RefreshIndicator(
        onRefresh: refreshData,
        child: SingleChildScrollView(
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
                onPressed: () =>
                    editField('business email', 'shop_email', isEmail: true),
              ),

              CustomTextBox(
                text: optimizedData['address'],
                sectionName: "Your shop address",
                onPressed: () => editField('shop address', 'address'),
              ),

              CustomTextBox(
                text: "",
                sectionName: "Your shop tags",
                onPressed: () => editField('shop tags', 'tags'),
                child: buildTagsChips(optimizedData['tags']),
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
                sectionName: "Business Time",
                onPressed: () =>
                    pickTime(context, 'businesshour', 'start_time'),
              ),

              CustomTextBox(
                text: (optimizedData['resthour'][0]['is_break'] == 1)
                    ? "${optimizedData['resthour'][0]['start_time']} - ${optimizedData['resthour'][0]['end_time']}"
                    : "No Rest Time",
                sectionName: "Rest Time",
                onPressed: () => pickTime(context, 'resthour', 'start_time'),
              ),

              CustomTextBox(
                text: "",
                sectionName: "Open Days",
                onPressed: () async {
                  Map<String, bool>? selectedDays = await showDialog(
                    context: context,
                    builder: (context) => DaysAvailabilityDialog(
                      partnerData: optimizedData,
                    ),
                  );

                  if (selectedDays != null) {
                    handleDayAction(selectedDays, optimizedData);
                  }
                },
                child: Column(
                  children: [
                    buildDayAvailability(
                        'Days', optimizedData['days'][0]['is_monday'],
                        isHeader: true),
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
      ),
    );
  }

  Widget buildDayAvailability(String day, int availability,
      {bool isHeader = false}) {
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          children: [
            TableCell(
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Text(
                  isHeader ? 'Day' : day,
                  style: isHeader
                      ? const TextStyle(fontWeight: FontWeight.bold)
                      : null,
                ),
              ),
            ),
            TableCell(
              child: Align(
                alignment: Alignment.centerLeft,
                child: isHeader
                    ? Text((availability == 0) ? "Available" : "Available")
                    : Icon(availability == 1 ? Icons.check : Icons.close),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildTagsChips(String tags) {
    tagList = tags.split(',').map((tag) => tag.trim()).toList();

    return Wrap(
      spacing: 8.0,
      children: tagList
          .map(
            (tag) => Chip(
              label: Text(tag),
              onDeleted: () => _removeTag(tag),
            ),
          )
          .toList(),
    );
  }
}
