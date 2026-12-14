/// Turns a FirebaseAuthException code into a message a guest understands.
String authErrorMessage(String code) {
  switch (code) {
    case 'email-already-in-use':
      return 'An account already exists for that email. Try signing in.';
    case 'invalid-email':
      return 'That email address is not valid.';
    case 'weak-password':
      return 'Choose a stronger password (at least 6 characters).';
    case 'user-not-found':
    case 'wrong-password':
    case 'invalid-credential':
      return 'Wrong email or password.';
    case 'too-many-requests':
      return 'Too many attempts. Please wait a minute and try again.';
    case 'network-request-failed':
      return 'No internet connection. Check your network and try again.';
    default:
      return 'Something went wrong ($code). Please try again.';
  }
}
