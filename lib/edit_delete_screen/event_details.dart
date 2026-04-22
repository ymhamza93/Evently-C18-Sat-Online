import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:evently_sat_online/core/resources/assets_manager.dart';
import 'package:evently_sat_online/core/resources/colors_manager.dart';
import 'package:evently_sat_online/core/routes_manager/routes_manager.dart';
import 'package:evently_sat_online/l10n/app_localizations.dart';
import 'package:evently_sat_online/model/event_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../core/ex/date_ex.dart';
import '../core/ui_utils/dialog_utils.dart';

class EventDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var event = ModalRoute.of(context)!.settings.arguments as EventModel;
    var appLocalizations = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(appLocalizations.event_details),
        actions: [
          IconButton(
            onPressed: () => Navigator.pushNamed(
              context,
              RoutesManager.editEvent,
              arguments: event,
            ),
            icon: Icon(Icons.edit, color: ColorsManager.darkBlue),
          ),
          IconButton(
            onPressed: () => _confirmDelete(context, event.id!),
            icon: Icon(Icons.delete, color: Colors.red),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: REdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                (event.category?.image != null && event.category!.image.isNotEmpty)
                    ? event.category!.image
                    : ImageAssets.meeting,
                height: 200.h,
                fit: BoxFit.cover,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              event.title ?? "",
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF10439F),
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Color(0xFF10439F), width: 1),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.w),
                    decoration: BoxDecoration(
                      color: ColorsManager.white,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(
                      Icons.calendar_month,
                      color: ColorsManager.darkBlue,
                      size: 28.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.dateTime?.getFormattedDate ?? "",
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        event.dateTime?.getFormattedTime ?? "",
                        style: TextStyle(fontSize: 14.sp),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 24.h),

            Text(
              appLocalizations.description,
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: Color(0xFF10439F), width: 1),
              ),
              child: Text(
                event.description ?? "",
                style: TextStyle(fontSize: 16.sp, height: 1.5),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String eventId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text("Delete Event"),
        content: Text("Are you sure you want to delete this event?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              _deleteEventLogic(context, eventId);
            },
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _deleteEventLogic(BuildContext context, String eventId) async {
    DialogUtils.showLoading(context);
    try {
      await FirebaseFirestore.instance
          .collection('Events')
          .doc(eventId)
          .delete();

      if (context.mounted) DialogUtils.hideDialog(context);
      DialogUtils.showToastMessage(
        message: "Event deleted",
        bgColor: Colors.green,
      );

      if (context.mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (context.mounted) DialogUtils.hideDialog(context);
      DialogUtils.showToastMessage(message: "Error: $e", bgColor: Colors.red);
    }
  }
}
