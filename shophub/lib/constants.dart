// File: shophub/lib/constants.dart
/// ShopHub Flutter App - Constants
/// Colors, API URLs, strings

import 'package:flutter/material.dart';

const Color primaryPurple = Color(0xFF6A1B9A);
const Color primaryPurpleDark = Color(0xFF4A148C);
const Color accentPurple = Color(0xFFAA00FF);

const String apiBaseUrlDev = 'http://localhost:8000'; // For web (Chrome)
const String apiBaseUrlAndroid = 'http://192.168.1.11:8000'; // Replace with your PC IP

// Change this manually for testing on different platforms
const String apiBaseUrl = apiBaseUrlDev; // Use apiBaseUrlAndroid when testing on phone