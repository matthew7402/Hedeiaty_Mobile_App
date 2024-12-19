import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import the intl package
import 'package:project/Gift_page.dart';
import 'package:project/Gifts.dart';
import 'dart:convert';

import 'Events.dart';
class EventsController{
  Future<List<Events>>  loadEvents(int id) async {
    List<Events> eventList = [];

    try {

      // Fetch events from the database using the static function in Events class
       eventList = await Events.getEvents(id);

      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading events: $e');
    }
    return eventList;
  }
  void addEvent(String name, DateTime date, String location, String description, int userID) async {
      Events.AddEvent(name, date.toString(), location, description, userID);


  }
  void editEvent( List<Events> eventList,int index, String name, DateTime date, String location, String description, int userID) async {
    eventList[index].Name=name;
    eventList[index].date=date;
    eventList[index].location=location;
    eventList[index].description=description;
    eventList[index].updateEvent();
  }
  void deleteEvent( List<Events> eventList,int index) {

    eventList[index].deleteEvent();
  }
}