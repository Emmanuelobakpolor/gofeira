import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';

import '../jobs/delivery_job.dart';
import '../models/rider_application.dart';

/// Where a rider's application stands.
enum RiderStatus {
  /// Account created; documents still to upload and submit.
  documents,

  /// Submitted and waiting on the verification team.
  underReview,

  /// Cleared to go online.
  approved,
}

/// Documents a rider uploads before review.
enum RiderDocument {
  identity(
    'National identity document',
    'ID photos',
    'Upload ID photos',
    'National identity card',
  ),
  licence('Driving licence', 'Licence', 'Upload licence', 'Driving licence');

  const RiderDocument(
    this.title,
    this.shortName,
    this.uploadLabel,
    this.checklistName,
  );

  /// Card heading on Upload documents.
  final String title;

  /// "ID photos added", "Licence added".
  final String shortName;

  /// Call to action before anything is uploaded.
  final String uploadLabel;

  /// Row on the review checklist.
  final String checklistName;
}

/// In-memory rider account and application state. Frontend only; nothing
/// is sent or persisted yet.
class RiderController extends ChangeNotifier {
  /// Stands in for the profile API after sign in.
  static const _mockRider = RiderApplication(
    fullName: 'Chidi Okafor',
    phone: '803 456 7801',
    email: 'chidi.okafor@example.com',
  );

  RiderApplication? _profile;
  String _riderId = '';
  RiderStatus _status = RiderStatus.documents;
  final Set<RiderDocument> _uploaded = {};
  bool _welcomed = false;
  bool _online = false;
  DateTime? _lastChecked;
  DeliveryJob? _offer;
  DeliveryJob? _activeJob;
  int _completedToday = 0;
  int _earnedToday = 0;
  Timer? _offerTimer;

  RiderApplication get profile => _profile ?? _mockRider;

  /// e.g. "DR-021".
  String get riderId => _riderId;
  RiderStatus get status => _status;

  /// Whether the approval screen has been seen.
  bool get welcomed => _welcomed;
  bool get online => _online;
  DateTime? get lastChecked => _lastChecked;

  /// A delivery waiting on the rider's answer.
  DeliveryJob? get offer => _offer;

  /// The delivery the rider has accepted and is working on.
  DeliveryJob? get activeJob => _activeJob;
  int get completedToday => _completedToday;
  int get earnedToday => _earnedToday;

  bool isUploaded(RiderDocument document) => _uploaded.contains(document);
  bool get documentsComplete => _uploaded.length == RiderDocument.values.length;

  /// Mock details shown once approved.
  String get hub => 'Lagos mainland · Ikeja hub';
  String get licenceExpiry => '14 June 2027';

  /// A new account from rider signup.
  void register(RiderApplication rider) {
    _profile = rider;
    _riderId = 'DR-0${10 + Random().nextInt(90)}';
    _status = RiderStatus.documents;
    _uploaded.clear();
    _welcomed = false;
    _online = false;
    notifyListeners();
  }

  /// Frontend only: any sign in lands on an approved account, unless this
  /// session already has an application in progress.
  void signIn() {
    if (_profile == null) {
      _profile = _mockRider;
      _riderId = 'DR-021';
      _status = RiderStatus.approved;
      _uploaded.addAll(RiderDocument.values);
      _welcomed = true;
    }
    notifyListeners();
  }

  void signOut() {
    _online = false;
    _clearOffer();
    notifyListeners();
  }

  void setUploaded(RiderDocument document) {
    if (_uploaded.add(document)) notifyListeners();
  }

  void submit() {
    if (!documentsComplete) return;
    _status = RiderStatus.underReview;
    _lastChecked = DateTime.now();
    notifyListeners();
  }

  /// Frontend only: the next check after submitting comes back approved.
  /// Returns whether the status changed.
  bool checkStatus() {
    _lastChecked = DateTime.now();
    final approved = _status == RiderStatus.underReview;
    if (approved) _status = RiderStatus.approved;
    notifyListeners();
    return approved;
  }

  void markWelcomed() {
    _welcomed = true;
    notifyListeners();
  }

  void setOnline(bool value) {
    if (_status != RiderStatus.approved || _online == value) return;
    _online = value;
    if (value) {
      _scheduleOffer();
    } else {
      _clearOffer();
    }
    notifyListeners();
  }

  /// Frontend only: an offer turns up a few seconds after going online.
  void _scheduleOffer() {
    _offerTimer?.cancel();
    if (!_online || _offer != null || _activeJob != null) return;
    _offerTimer = Timer(const Duration(seconds: 4), () {
      if (!_online || _activeJob != null) return;
      _offer = DeliveryJob.sample;
      notifyListeners();
    });
  }

  void _clearOffer() {
    _offerTimer?.cancel();
    _offer = null;
  }

  void acceptOffer() {
    final offer = _offer;
    if (offer == null) return;
    _activeJob = offer;
    _offer = null;
    notifyListeners();
  }

  void declineOffer() {
    _offer = null;
    _scheduleOffer();
    notifyListeners();
  }

  /// Handover confirmed: counts towards today's earnings.
  void completeJob() {
    final job = _activeJob;
    if (job == null) return;
    _completedToday++;
    _earnedToday += job.payout;
    _activeJob = null;
    _scheduleOffer();
    notifyListeners();
  }

  /// Order goes back to the hub; nothing is earned.
  void abandonJob() {
    _activeJob = null;
    _scheduleOffer();
    notifyListeners();
  }

  @override
  void dispose() {
    _offerTimer?.cancel();
    super.dispose();
  }
}

/// Makes the [RiderController] available to the rider screens.
class RiderScope extends InheritedNotifier<RiderController> {
  const RiderScope({
    super.key,
    required RiderController controller,
    required super.child,
  }) : super(notifier: controller);

  /// Rebuilds the caller when rider state changes.
  static RiderController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RiderScope>()!.notifier!;

  /// Reads the controller without subscribing, for use in callbacks.
  static RiderController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<RiderScope>()!.notifier!;
}
