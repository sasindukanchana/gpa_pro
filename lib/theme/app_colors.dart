import 'package:flutter/material.dart';

//background colors
const primaryBackgroundColor = Color(0xFF141416);
const headerBackgroundColor = Color(0xFF3B2F8F);
const cardBackgroundColor = Color(0xFF1C1F2E);
const gpaPanelBackgroundColor = Color(0xFF23252B);
const errorBackgroundColor = Color(0xFF3A1F24);
const successfullBackgroundColor = Color.fromARGB(255, 38, 74, 28);

//input field colors
const inputFillColor = Color(0xFF1F2A44);
const inputBorderColor = Color(0xFF34406A);

//button colors
const primaryButtonColor = Color(0xFF4A38C4);

//text colors
const titleTextColor = Color(0xFFFFFFFF);
const bodyTextColor = Color(0xFFD5D7E6);
const hintText = Color(0xFF8A90B0);
const headerTextColor = Color(0xFFFFFFFF);
const errorTextColor = Color(0xFFFF6B6B);
const firstGpaTextColor = Color(0xFF8CFF6B);
const secondUpperGpaTextColor = Color(0xFF4DE3F5);
const secondLowerGpaTextColor = Color(0xFFFFD166);
const generalGpaTextColor = Color(0xFFFF9F43);

//button styles
final ButtonStyle primaryButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: primaryButtonColor,
  foregroundColor: titleTextColor,
  minimumSize: Size(300, 55),
);

final ButtonStyle secondaryButtonStyle = ElevatedButton.styleFrom(
  backgroundColor: Colors.transparent,
  foregroundColor: primaryButtonColor,
  side: BorderSide(color: primaryButtonColor, width: 2),
  minimumSize: Size(300, 55),
);

const TextStyle textFieldTextStyle = TextStyle(
  color: bodyTextColor,
  fontSize: 16,
);

InputDecoration inputFieldDecoration({
  required String lable,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: lable,
    labelStyle: TextStyle(color: hintText),
    prefixIcon: Icon(icon, color: hintText),
    filled: true,
    fillColor: inputFillColor,
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide(color: inputBorderColor),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.0),
      borderSide: BorderSide(color: primaryButtonColor),
    ),
  );
}

final tileDecoration = BoxDecoration(
  color: cardBackgroundColor,
  borderRadius: BorderRadius.circular(10),
  boxShadow: const [
    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
  ],
);

final secondTileDecoration = BoxDecoration(
  color: gpaPanelBackgroundColor,
  borderRadius: BorderRadius.circular(10),
  boxShadow: const [
    BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
  ],
);
