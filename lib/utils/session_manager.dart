import 'package:flutter/material.dart';

class CurrentUser {
  static final ValueNotifier<String> name = ValueNotifier<String>('Talha Tahir');
  static final ValueNotifier<String> email = ValueNotifier<String>('talhatahir@gmail.com');

  static void setUser(String newName, String newEmail) {
    name.value = newName.isNotEmpty ? newName : 'Nexa User';
    email.value = newEmail.isNotEmpty ? newEmail : 'user@gmail.com';
  }
}
