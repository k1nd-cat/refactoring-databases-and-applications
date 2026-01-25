import 'package:flutter/material.dart';

ThemeData get appTheme => ThemeData(
      appBarTheme: const AppBarTheme(
        backgroundColor: Color.fromRGBO(45, 45, 50, 1),
        titleTextStyle:
            TextStyle(color: Color.fromRGBO(230, 230, 230, 1), fontSize: 20),
      ),
      scaffoldBackgroundColor: const Color.fromRGBO(30, 30, 35, 1),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(
          color: Color.fromRGBO(230, 230, 230, 1),
        ),
        bodyMedium: TextStyle(
          color: Color.fromRGBO(230, 230, 230, 1),
        ),
        bodySmall: TextStyle(
          color: Color.fromRGBO(230, 230, 230, 1),
        ),
        titleLarge: TextStyle(
          color: Color.fromRGBO(230, 230, 230, 1),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color.fromRGBO(200, 180, 220, 1),
          side: const BorderSide(
              color: Color.fromRGBO(200, 180, 220, 1), width: 1),
          minimumSize: const Size(300, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          foregroundColor: const Color.fromRGBO(30, 30, 35, 1),
          minimumSize: const Size(300, 54),
          backgroundColor: const Color.fromRGBO(200, 180, 220, 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color.fromRGBO(200, 180, 220, 0.8),
          disabledForegroundColor: const Color.fromRGBO(200, 180, 220, 0.4),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        errorStyle: const TextStyle(color: Color.fromRGBO(220, 100, 100, 1.0)),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromRGBO(200, 180, 220, 1), width: 1.0),
          borderRadius: BorderRadius.circular(3.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromRGBO(200, 180, 220, 1), width: 1.0),
          borderRadius: BorderRadius.circular(3.0),
        ),
        errorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromRGBO(220, 100, 100, 1.0), width: 1.0),
          borderRadius: BorderRadius.circular(3.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: const BorderSide(
              color: Color.fromRGBO(220, 100, 100, 1.0), width: 1.0),
          borderRadius: BorderRadius.circular(3.0),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color.fromRGBO(30, 30, 35, 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        elevation: 16.0,
        titleTextStyle: const TextStyle(
          color: Color.fromRGBO(230, 230, 230, 1),
          fontSize: 20.0,
          fontWeight: FontWeight.normal,
        ),
        contentTextStyle: const TextStyle(
          color: Color.fromRGBO(230, 230, 230, 1),
        ),
      ),
    );

