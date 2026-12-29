import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';

/// The rating box and the store page of the phone.
abstract interface class ReviewRepository {
  /// Whether there is a store page to send the person to.
  bool get canOpenStore;

  /// Asks the phone for its own rating box, and answers whether that was
  /// possible. The phone decides whether it shows, and never says.
  Future<bool> ask();

  Future<void> openStore();
}

class PhoneReview implements ReviewRepository {
  const PhoneReview({this.appStoreId = ''});

  /// The number of the app in App Store Connect, under General, App
  /// Information, Apple ID. Put it here once the app has one: until then an
  /// iPhone has no store page to open.
  final String appStoreId;

  @override
  bool get canOpenStore =>
      defaultTargetPlatform == TargetPlatform.android || appStoreId.isNotEmpty;

  @override
  Future<bool> ask() async {
    try {
      if (!await InAppReview.instance.isAvailable()) return false;
      await InAppReview.instance.requestReview();
      return true;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> openStore() async {
    try {
      await InAppReview.instance.openStoreListing(appStoreId: appStoreId);
    } on Exception {
      // No store on this phone. There is nothing useful to say.
    }
  }
}
