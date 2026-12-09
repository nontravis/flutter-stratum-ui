import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const standard = <String, StratumIllustrationName>{
    'bad-gateway': StratumIllustrationName.badGateway,
    'come-back-later': StratumIllustrationName.comeBackLater,
    'coming-soon': StratumIllustrationName.comingSoon,
    'delete-confirmation': StratumIllustrationName.deleteConfirmation,
    'delivery': StratumIllustrationName.delivery,
    'done': StratumIllustrationName.done,
    'downloading': StratumIllustrationName.downloading,
    'fatal-error': StratumIllustrationName.fatalError,
    'list-is-empty': StratumIllustrationName.listIsEmpty,
    'logged-out': StratumIllustrationName.loggedOut,
    'message-sent': StratumIllustrationName.messageSent,
    'no-comments': StratumIllustrationName.noComments,
    'no-connection': StratumIllustrationName.noConnection,
    'no-messages': StratumIllustrationName.noMessages,
    'order-completed': StratumIllustrationName.orderCompleted,
    'page-not-found': StratumIllustrationName.pageNotFound,
    'page-under-construction': StratumIllustrationName.pageUnderConstruction,
    'payment-processed': StratumIllustrationName.paymentProcessed,
    'searching': StratumIllustrationName.searching,
    'sign-in': StratumIllustrationName.signIn,
    'sign-up': StratumIllustrationName.signUp,
    'success': StratumIllustrationName.success,
    'unsubscribed': StratumIllustrationName.unsubscribed,
    'upgrade': StratumIllustrationName.upgrade,
    'uploading': StratumIllustrationName.uploading,
    'waiting': StratumIllustrationName.waiting,
    'welcome': StratumIllustrationName.welcome,
  };

  test('each standard constant reads its kebab-case theme key', () {
    expect(standard, hasLength(27));
    standard.forEach((key, name) => expect(name.key, key));
  });

  test(
    'a name built from any other key equals another built from the same key',
    () {
      expect(
        const StratumIllustrationName('empty-cart'),
        const StratumIllustrationName('empty-cart'),
      );
      expect(const StratumIllustrationName('empty-cart').key, 'empty-cart');
    },
  );
}
