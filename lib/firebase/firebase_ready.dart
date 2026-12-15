import 'dart:async';

/// Completes after Firebase.initializeApp + App Check activate (or failure/timeout).
/// Started in the background from [main]; does not block the first frame.
/// Callers that need Firebase (AI, auth, sync) should await this.
final Completer<void> firebaseReadyCompleter = Completer<void>();
final Future<void> firebaseReady = firebaseReadyCompleter.future;
