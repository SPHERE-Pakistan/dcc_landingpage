import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:get/get.dart';

class LoadingDialog extends StatelessWidget {
  final String? msg;

  const LoadingDialog({super.key, this.msg});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xff303a47),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
      content: Row(
        children: [
          const CircularProgressIndicator(
            backgroundColor: Color(0xff50dcd4),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              msg ?? "Loading...",
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class LoaderWidget {
  LoaderWidget._();

  // ── Show ──────────────────────────────────────────────────────────────────
  /// Shows the loading dialog safely regardless of current scheduler phase.
  static void showLoading({String? message}) {
    _runAfterFrame(() {
      if (!(Get.isDialogOpen ?? false)) {
        Get.dialog(
          LoadingDialog(msg: message),
          barrierDismissible: false,
        );
      }
    });
  }

  // ── Hide ──────────────────────────────────────────────────────────────────
  /// Hides the loading dialog safely. Always deferred to next frame so it
  /// never races with a [showLoading] that was also deferred.
  static void hideLoading() {
    _runAfterFrame(() {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    });
  }

  // ── Internal helper ───────────────────────────────────────────────────────
  /// Runs [fn] immediately when the scheduler is idle, or defers it to the
  /// next post-frame callback when a frame is in progress.
  static void _runAfterFrame(VoidCallback fn) {
    if (SchedulerBinding.instance.schedulerPhase == SchedulerPhase.idle) {
      fn();
    } else {
      SchedulerBinding.instance.addPostFrameCallback((_) => fn());
    }
  }
}