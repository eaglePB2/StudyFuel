import 'package:flutter/material.dart';

class DaysAvailabilityDialog extends StatefulWidget {
  final Map<String, dynamic> partnerData;

  const DaysAvailabilityDialog({super.key, required this.partnerData});

  @override
  _DaysAvailabilityDialogState createState() => _DaysAvailabilityDialogState();
}

class _DaysAvailabilityDialogState extends State<DaysAvailabilityDialog> {
  bool monday = false;
  bool tuesday = false;
  bool wednesday = false;
  bool thursday = false;
  bool friday = false;
  bool saturday = false;
  bool sunday = false;

  @override
  void initState() {
    super.initState();
    
    // Set the initial values based on your data
    Map<String, dynamic> optimizedData = widget.partnerData;
    monday = optimizedData['days'][0]['is_monday'] == 1 ? true : false;
    tuesday = optimizedData['days'][0]['is_tuesday'] == 1 ? true : false;
    wednesday = optimizedData['days'][0]['is_wednesday'] == 1 ? true : false;
    thursday = optimizedData['days'][0]['is_thursday'] == 1 ? true : false;
    friday = optimizedData['days'][0]['is_friday'] == 1 ? true : false;
    saturday = optimizedData['days'][0]['is_saturday'] == 1 ? true : false;
    sunday = optimizedData['days'][0]['is_sunday'] == 1 ? true : false;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey[900],
      title: const Text(
        "Edit Days Availability",
        style: TextStyle(color: Colors.white),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          buildDayCheckbox('Monday', monday, "is_monday", (value) => monday = value),
          buildDayCheckbox('Tuesday', tuesday, 'is_tuesday', (value) => tuesday = value),
          buildDayCheckbox('Wednesday', wednesday, 'is_wednesday', (value) => wednesday = value),
          buildDayCheckbox('Thursday', thursday, 'is_thursday', (value) => thursday = value),
          buildDayCheckbox('Friday', friday, 'is_friday', (value) => friday = value),
          buildDayCheckbox('Saturday', saturday, 'is_saturday', (value) => saturday = value),
          buildDayCheckbox('Sunday', sunday, 'is_sunday', (value) => sunday = value),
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
            Map<String, bool> selectedDays = {
              'monday': monday,
              'tuesday': tuesday,
              'wednesday': wednesday,
              'thursday': thursday,
              'friday': friday,
              'saturday': saturday,
              'sunday': sunday,
            };
            // Save the selected days here
            Navigator.pop(context, selectedDays);
          },
          child: const Text(
            "Save",
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
  
  Widget buildDayCheckbox(
      String day, bool value, String key, ValueChanged<bool> onChanged) {
    return CheckboxListTile(
      title: Text(
        day,
        style: const TextStyle(
          color: Colors.white,
        ),
      ),
      value: value,
      onChanged: (bool? value) {
        onChanged(value!);
        setState(() {
          // Update the state when the checkbox is changed
        });
      },
      controlAffinity: ListTileControlAffinity.leading,
      tileColor: Colors.grey[800],
      checkColor: Colors.white,
    );
  }
}
