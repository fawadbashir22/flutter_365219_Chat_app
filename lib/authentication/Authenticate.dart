import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../Screens/HomeScreen.dart';
import 'LoginScren.dart';

class Authenticate extends StatelessWidget {
  Authenticate({super.key});
  final _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    if (_auth.currentUser != null) {
      return Homescreen();
    } else {
      return Loginscren();
    }
  }
}
