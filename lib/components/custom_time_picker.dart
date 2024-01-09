import 'package:flutter/material.dart';

class CustomTimePickerDialog extends StatefulWidget {
  final ValueChanged<TimeOfDay>? onSelected;
  final String title;
  final String childrenText;
  final TimeOfDay initialTime;

  const CustomTimePickerDialog({
    super.key,
    this.onSelected,
    required this.title,
    required this.childrenText,
    required this.initialTime,
  });

  @override
  _CustomTimePickerDialogState createState() =>
      _CustomTimePickerDialogState(initialTime);
}

class _CustomTimePickerDialogState extends State<CustomTimePickerDialog> {
  late TimeOfDay selectedTime;

  _CustomTimePickerDialogState(TimeOfDay initialTime) {
    selectedTime = initialTime;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.childrenText),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () async {
                    TimeOfDay? pickedTime = await showTimePicker(
                      context: context,
                      initialTime: selectedTime,
                    );
                    if (pickedTime != null && pickedTime != selectedTime) {
                      setState(() {
                        selectedTime = pickedTime;
                      });
                    }
                  },
                  child: const Text('Pick Time'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Selected Time: ${selectedTime.format(context)}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            widget.onSelected?.call(selectedTime);
          },
          child: const Text('OK'),
        ),
      ],
    );
  }
}
