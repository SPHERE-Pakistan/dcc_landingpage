import 'dart:convert';

import 'package:data_command_center/constant/endpoint.dart';
import 'package:data_command_center/controller/forms_controller.dart';
import 'package:data_command_center/models/formsResponseModel.dart';
import 'package:data_command_center/service/ApiResponse/apiResponse.dart';
import 'package:data_command_center/service/ApiServices/apiServices.dart';
import 'package:data_command_center/service/AppException/appException.dart';
import 'package:data_command_center/utills/logUtils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Thrown by [FormsService] so callers display a clean user-facing message.
class FormServiceException implements Exception {
  final String message;
  const FormServiceException(this.message);
  @override
  String toString() => message;
}

class FormsService {
  static final FormsService instance = FormsService._internal();
  factory FormsService() => instance;
  FormsService._internal();

  FormsController get _controller => Get.find<FormsController>();

  // ── Error decoder ──────────────────────────────────────────────────────────
  String _decodeError(dynamic e) {
    if (e is ApiException) {
      try {
        final decoded = jsonDecode(e.message) as Map<String, dynamic>;
        return decoded['error'] ?? decoded['message'] ?? 'Something went wrong';
      } catch (_) {
        return e.message;
      }
    }
    return e.toString();
  }

  // ── GET FORM BY ID ─────────────────────────────────────────────────────────
  /// Fetches a form by [id], updates [FormsController], and returns the
  /// parsed [FormsResponseModel].
  ///
  /// Throws [FormServiceException] on any network or parse error so the UI
  /// can show a clean message without depending on BuildContext.
  Future<FormsResponseModel> getFormsById(String id) async {
    try {
      final url = '${ApiEndPoint.baseUrl}$id';
      printLog('FormsService.getFormsById → $url');

      final dynamic raw = await ApiService.getRequestData(
        url,
        _FakeContext.instance,
      );

      final model =
      FormsResponseModel.fromJson(raw as Map<String, dynamic>);
      _controller.setAllForms = model;
      return model;
    } on ApiException catch (e) {
      final msg = _decodeError(e);
      printLog('FormsService.getFormsById ApiException: $msg');
      throw FormServiceException(msg);
    } catch (e) {
      printLog('FormsService.getFormsById Error: $e');
      throw FormServiceException(e.toString());
    }
  }

  // ── With BuildContext (backward-compat) ────────────────────────────────────
  Future<ApiResponse<dynamic>> getFormsByIdWithContext(
      String id,
      BuildContext context,
      ) async {
    try {
      final result = await ApiService.getRequestData(
        '${ApiEndPoint.baseUrl}$id',
        context,
      );
      final model =
      FormsResponseModel.fromJson(result as Map<String, dynamic>);
      _controller.setAllForms = model;
      return ApiResponse.completed(result);
    } on ApiException catch (e) {
      return ApiResponse.error(_decodeError(e));
    } catch (e) {
      return ApiResponse.error(e.toString());
    }
  }
}

/// Minimal BuildContext stub so ApiService can be called without a widget tree.
/// ApiService uses BuildContext only in error display paths which all throw
/// ApiException — so this stub is never actually used for UI calls.
class _FakeContext extends BuildContext {
  static final _FakeContext instance = _FakeContext._();
  _FakeContext._();
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}