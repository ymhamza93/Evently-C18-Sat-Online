import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_sat_online/core/resources/assets_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/ex/date_ex.dart';
import '../core/resources/colors_manager.dart';
import '../core/ui_utils/dialog_utils.dart';
import '../model/event_model.dart';

class EditEvent extends StatefulWidget {
  @override
  State<EditEvent> createState() => _EditEventState();
}
class _EditEventState extends State<EditEvent> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController titleController;
  late TextEditingController descriptionController;

  DateTime? selectedDate;
  bool isFirstTime = true;
  late EventModel event;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (isFirstTime) {
      event = ModalRoute.of(context)!.settings.arguments as EventModel;
      titleController = TextEditingController(text: event.title);
      descriptionController = TextEditingController(text: event.description);
      selectedDate = event.dateTime;
      isFirstTime = false;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Event")),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Image.asset(
                    (event.category?.image != null &&
                            event.category!.image.isNotEmpty)
                        ? event.category!.image
                        : ImageAssets.meeting,
                    height: 200.h,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 24.h),

                Text(
                  "Event Title",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: titleController,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(
                      Icons.edit,
                      color: ColorsManager.darkBlue,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Title cannot be empty" : null,
                ),
                SizedBox(height: 16.h),
                Text(
                  "Description",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                TextFormField(
                  controller: descriptionController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  validator: (value) =>
                      value!.isEmpty ? "Description cannot be empty" : null,
                ),
                SizedBox(height: 20.h),

                Text(
                  "Event Date & Time",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8.h),
                InkWell(
                  onTap: _pickDateAndTime,
                  child: Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: ColorsManager.darkBlue),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: ColorsManager.darkBlue,
                        ),
                        SizedBox(width: 12.w),
                        Text(
                          selectedDate != null
                              ? "${selectedDate!.getFormattedDate} | ${selectedDate!.getFormattedTime}"
                              : "Select Date",
                          style: TextStyle(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 32.h),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorsManager.darkBlue,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  onPressed: _updateEvent,
                  child: Text(
                    "Update Event",
                    style: TextStyle(fontSize: 18.sp, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _pickDateAndTime() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (date != null && mounted) {
      TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(selectedDate ?? DateTime.now()),
      );

      if (time != null) {
        setState(() {
          selectedDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  void _updateEvent() async {
    if (_formKey.currentState!.validate()) {
      DialogUtils.showLoading(context);
      try {
        await FirebaseFirestore.instance
            .collection('Events')
            .doc(event.id)
            .update({
              'title': titleController.text,
              'description': descriptionController.text,
              'dateTime': selectedDate,
            })
            .timeout(const Duration(seconds: 5));

        if (mounted) {
          DialogUtils.hideDialog(context);
          DialogUtils.showToastMessage(
            message: "Updated Successfully",
            bgColor: Colors.green,
          );
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      } catch (e) {
        if (mounted) {
          DialogUtils.hideDialog(context);
          DialogUtils.showToastMessage(
            message: "Update Failed: $e",
            bgColor: Colors.red,
          );
        }
      }
    }
  }
}
