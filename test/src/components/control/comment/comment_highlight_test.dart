import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_data.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_level.dart';
import 'package:flutter_stratum_ui/src/components/common/model/comment/stratum_comment_sort.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comment.dart';
import 'package:flutter_stratum_ui/src/components/control/comment/comments_block.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const double _hostWidth = 560;

final DateTime _time = DateTime(2026, 2, 19, 7, 37);

StratumCommentData _data(String id, {bool highlighted = false}) =>
    StratumCommentData(
      id: id,
      author: 'Author $id',
      body: 'A comment by $id.',
      time: _time,
      highlighted: highlighted,
    );

Widget _draw(
  BuildContext context,
  StratumCommentData comment,
  StratumCommentLevel level,
  String? replyToAuthor,
) => StratumComment(comment: comment, level: level);

Widget _block(
  List<StratumCommentData> comments, {
  Widget Function(
    BuildContext,
    StratumCommentSort?,
    ValueChanged<StratumCommentSort>,
  )?
  sortControlBuilder,
  ValueChanged<StratumCommentSort>? onSortChanged,
}) => SizedBox(
  width: _hostWidth,
  child: StratumCommentsBlock(
    comments: comments,
    form: const SizedBox(height: 48),
    commentBuilder: _draw,
    sortControlBuilder: sortControlBuilder,
    onSortChanged: onSortChanged,
  ),
);

Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

Widget _sortButton(
  BuildContext context,
  StratumCommentSort? current,
  ValueChanged<StratumCommentSort> onPick,
) => StratumButton(
  label: 'Sorted by ${current?.name ?? 'none'}',
  onPressed: () => onPick(StratumCommentSort.oldest),
);

void main() {
  group('highlighted comment in a thread', () {
    testWidgets('no label shows while the app marks no comment', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_block([_data('a'), _data('b')])));
      expect(find.text('Highlighted'), findsNothing);
    });

    testWidgets('the label shows on the marked comment only', (tester) async {
      await tester.pumpWidget(
        themedHost(_block([_data('a'), _data('b', highlighted: true)])),
      );
      expect(find.text('Highlighted'), findsOneWidget);
      final label = tester.getTopLeft(find.text('Highlighted'));
      expect(
        label.dy,
        greaterThan(tester.getTopLeft(find.text('Author b')).dy),
      );
    });

    testWidgets('the label still shows under high contrast', (tester) async {
      await tester.pumpWidget(
        _highContrastHost(_block([_data('a'), _data('b', highlighted: true)])),
      );
      expect(find.text('Highlighted'), findsOneWidget);
    });

    testWidgets('a highlighted comment paints the highlight fill and a plain '
        'one does not', (tester) async {
      final fill = fakeTheme.color.background.subtle.brand;
      final filled = find.byWidgetPredicate(
        (widget) =>
            widget is ContainerLayout && widget.style?.backgroundColor == fill,
      );
      await tester.pumpWidget(themedHost(_block([_data('a'), _data('b')])));
      final plain = tester.widgetList(filled).length;
      await tester.pumpWidget(
        themedHost(_block([_data('a'), _data('b', highlighted: true)])),
      );
      expect(tester.widgetList(filled).length, plain + 1);
    });

    for (final direction in TextDirection.values) {
      testWidgets(
        'the highlight fill keeps the avatar where a plain comment puts it '
        'in ${direction.name}',
        (tester) async {
          Future<Rect> avatar({required bool highlighted}) async {
            await tester.pumpWidget(
              themedHost(
                SizedBox(
                  width: _hostWidth,
                  child: StratumComment(
                    comment: _data('a', highlighted: highlighted),
                    level: StratumCommentLevel.second,
                  ),
                ),
                textDirection: direction,
              ),
            );
            return tester.getRect(find.byType(StratumCircleAvatar));
          }

          final plain = await avatar(highlighted: false);
          expect(await avatar(highlighted: true), plain);
        },
      );
    }

    testWidgets('highlightLabel replaces the built-in text', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _hostWidth,
            child: StratumComment(
              comment: _data('a', highlighted: true),
              highlightLabel: 'Pinned',
            ),
          ),
        ),
      );
      expect(find.text('Highlighted'), findsNothing);
      expect(find.text('Pinned'), findsOneWidget);
    });
  });

  group('sort control slot', () {
    testWidgets('shows no sort control without a sort callback', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_block([_data('a')], sortControlBuilder: _sortButton)),
      );
      expect(find.textContaining('Sorted by'), findsNothing);
    });

    testWidgets('holds the control the app draws and reports each pick as a '
        'StratumCommentSort', (tester) async {
      final picks = <StratumCommentSort>[];
      await tester.pumpWidget(
        themedHost(
          _block(
            [_data('a')],
            sortControlBuilder: _sortButton,
            onSortChanged: picks.add,
          ),
        ),
      );
      await tester.tap(find.text('Sorted by none'));
      expect(picks, [StratumCommentSort.oldest]);
    });
  });
}
