import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_illustration_name.freezed.dart';

/// The theme key of one illustration: a constant per standard Figma
/// illustration, or a name built from a project's own kebab-case key.
@valueModel
class StratumIllustrationName with _$StratumIllustrationName {
  const new(this.key);

  final String key;

  static const badGateway = StratumIllustrationName('bad-gateway');
  static const comeBackLater = StratumIllustrationName('come-back-later');
  static const comingSoon = StratumIllustrationName('coming-soon');
  static const deleteConfirmation = StratumIllustrationName(
    'delete-confirmation',
  );
  static const delivery = StratumIllustrationName('delivery');
  static const done = StratumIllustrationName('done');
  static const downloading = StratumIllustrationName('downloading');
  static const fatalError = StratumIllustrationName('fatal-error');
  static const listIsEmpty = StratumIllustrationName('list-is-empty');
  static const loggedOut = StratumIllustrationName('logged-out');
  static const messageSent = StratumIllustrationName('message-sent');
  static const noComments = StratumIllustrationName('no-comments');
  static const noConnection = StratumIllustrationName('no-connection');
  static const noMessages = StratumIllustrationName('no-messages');
  static const orderCompleted = StratumIllustrationName('order-completed');
  static const pageNotFound = StratumIllustrationName('page-not-found');
  static const pageUnderConstruction = StratumIllustrationName(
    'page-under-construction',
  );
  static const paymentProcessed = StratumIllustrationName('payment-processed');
  static const searching = StratumIllustrationName('searching');
  static const signIn = StratumIllustrationName('sign-in');
  static const signUp = StratumIllustrationName('sign-up');
  static const success = StratumIllustrationName('success');
  static const unsubscribed = StratumIllustrationName('unsubscribed');
  static const upgrade = StratumIllustrationName('upgrade');
  static const uploading = StratumIllustrationName('uploading');
  static const waiting = StratumIllustrationName('waiting');
  static const welcome = StratumIllustrationName('welcome');
}
