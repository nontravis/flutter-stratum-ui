import 'package:flutter_test/flutter_test.dart';

/// Matches an [AssertionError] whose message contains [prop].
///
/// Pins an empty-text assert to the prop it names, so a build that throws for
/// another reason fails the test.
Matcher isAssertionNaming(String prop) => isA<AssertionError>().having(
  (error) => error.message.toString(),
  'message',
  contains(prop),
);

/// Matches a callback that throws an [AssertionError] naming [prop].
Matcher throwsAssertionNaming(String prop) => throwsA(isAssertionNaming(prop));
