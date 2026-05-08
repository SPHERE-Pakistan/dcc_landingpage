import 'dart:io';
import 'dart:convert';

import 'package:data_command_center/service/AppException/appException.dart';
import 'package:data_command_center/utills/logUtils.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;




class ApiService {

  /// ---------------- GET REQUEST ----------------
  static Future<dynamic> getRequestData(
      String url,
      BuildContext context, {
        bool useToken = false,
        Map<String, String>? requestHeaders,
      }) async {

    try {



      Map<String, String> headers = {
        'Content-type': 'application/json',
        ...?requestHeaders,
      };


      if (kDebugMode) {
        printLog("URL: $url");
        printLog("HEADER: $headers");
      }

      final response = await http.get(Uri.parse(url), headers: headers);

      return _returnListResponse(response, context);

    } on SocketException {
      throw FetchDataException("No Internet Available");
    }
  }





  /// ---------------- HEADER BUILDER ----------------
  static Map<String, String> _buildHeaders(
      bool useToken,
      String? token,
      String contentType,
      ) {

    Map<String, String> headers = {
      'Content-type': contentType,
      'x-source': 'autoQiraApp',
    };

    if (useToken && token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }
}

/// ---------------- RESPONSE HANDLER ----------------
dynamic _returnListResponse(http.Response response, BuildContext context) {

  if (kDebugMode) {
    printLog("Response Code: ${response.statusCode}");
    printLog("Response Body: ${response.body}");
  }

  switch (response.statusCode) {

    case 200:
    case 201:
      return jsonDecode(response.body);

    case 401:
    // Distinguish between:
    //   A) Token expired  → {"error": "Token expired"} → logout + call signOut API
    //   B) Domain error   → {"error": "Current password is incorrect"} → throw to caller
      try {
        final errorBody = jsonDecode(response.body);
        if (errorBody is Map && errorBody.containsKey('error')) {
          final errorMsg = errorBody['error']?.toString() ?? '';

          // ── A) Token expired — logout silently ─────────────────────────
          if (errorMsg.toLowerCase().contains('token') ||
              errorMsg.toLowerCase().contains('expired') ||
              errorMsg.toLowerCase().contains('unauthorized') ||
              errorMsg.toLowerCase().contains('session')) {

            throw ApiException(response.body, 401);
          }

          // ── B) Domain-level 401 — pass error back to caller ────────────
          throw ApiException(response.body, 401);
        }
      } catch (e) {
        if (e is ApiException) rethrow;
        // JSON decode failed — treat as expired token

      }

      throw ApiException(response.body, 401);

    default:
      throw ApiException(response.body, response.statusCode);
  }
}
class FetchDataException implements Exception {
  final String message;

  FetchDataException([this.message = "Error During Communication"]);

  @override
  String toString() {
    return message;
  }
}




