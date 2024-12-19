import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import the intl package
import 'package:project/Gift_page.dart';
import 'package:project/Gifts.dart';
import 'dart:convert';

import 'Gifts.dart';
class GiftsController{
  Future<List<Gifts>>  loadGifts(int id) async {
    List<Gifts> GiftList = [];

    try {

      // Fetch events from the database using the static function in Events class
      GiftList = await Gifts.getGifts(id);

      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading Gifts: $e');
    }
    return GiftList;
  }Future<List<Gifts>>  loadGiftsFriends(int id) async {
    List<Gifts> allGiftList = [];
    List<Gifts> giftList = [];

    try {

      // Fetch events from the database using the static function in Events class
      allGiftList = await Gifts.getGifts(id);
      giftList = allGiftList.where((gift) => gift.published == true).toList();


      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading Gifts: $e');
    }
    return giftList;
  }
  Future<List<Gifts>>  loadpledgedGifts(int id) async {
    List<Gifts> allGiftList = [];
    List<Gifts> GiftList = [];

    try {

      // Fetch events from the database using the static function in Events class
      allGiftList = await Gifts.getPledgedGifts(id);
      GiftList = allGiftList.where((gift) => gift.published == true).toList();
      //eventList.add(Events(1, "Birthday Party", DateTime(2024, 12, 5), "New York", "Celebrate with friends and family", widget.f.id));
    } catch (e) {
      // Handle errors appropriately
      print('Error loading Gifts: $e');
    }
    return GiftList;
  }
  void addGift(String name, String description, String category, int price, bool isPledged, bool ispublished,String? imageBase64,id) async{
    Gifts.AddGift(name, description, category, price, false, false,id, 0,imageBase64!);


  }
  void editEvent( List<Gifts> giftList,int index, String name, String description, String category, int price, bool isPledged,bool ispublished ,String? imageBase64) async {
    giftList[index]
      ..Name = name
      ..description = description
      ..Category = category
      ..price = price
      ..status = isPledged
      ..published= ispublished
      ..img = imageBase64!;

    await giftList[index].updateGift();
  }
  void deleteGift( List<Gifts> GiftList,int index) {

    GiftList[index].deleteGift();
  }
}