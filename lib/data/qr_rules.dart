import 'database.dart';

/// Counted in the stall's untung: you said business, or you haven't said
/// and it looks like business.
bool isBusiness(QrPayment q) =>
    q.decision == 'business' || (q.decision == null && q.guess == 'business');

/// Waiting for the seller to say business or personal.
bool needsCheck(QrPayment q) => q.decision == null && q.guess != 'business';
