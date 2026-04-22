import 'package:evently_sat_online/edit_delete_screen/edit_event.dart';
import 'package:evently_sat_online/edit_delete_screen/event_details.dart';
import 'package:evently_sat_online/features/auth/login/login_screen.dart';
import 'package:evently_sat_online/features/auth/register/register_screen.dart';
import 'package:evently_sat_online/features/create_event/create_event.dart';
import 'package:evently_sat_online/features/home/home_screen.dart';
import 'package:flutter/cupertino.dart';

class RoutesManager{
  static const String login = '/login';
  static const String register = '/register';
  static const String homeScreen = '/homeScreen';
  static const String createEvent = '/createEvent';
  static const String eventDetails = '/eventDetails';
  static const String editEvent = '/editEvent';

  static Route? router(RouteSettings settings){
    switch(settings.name){
      case login:{
        return CupertinoPageRoute(builder: (_)=>LoginScreen(),settings: settings);
      }
      case register:{
        return CupertinoPageRoute(builder: (_)=>RegisterScreen(),settings: settings);
      }
      case homeScreen:{
        return CupertinoPageRoute(builder: (_)=>HomeScreen(),settings: settings);
      }
      case createEvent:{
        return CupertinoPageRoute(builder: (_)=>CreateEvent(),settings: settings);
      }
      case eventDetails:
        return CupertinoPageRoute(builder: (_) =>  EventDetails(),settings: settings);

      case editEvent:
        return CupertinoPageRoute(builder: (_) => EditEvent(),settings: settings);
    }
  }
}

