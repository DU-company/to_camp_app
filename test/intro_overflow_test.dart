import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_camp/core/theme/light_theme.dart';
import 'package:to_camp/presentation/camping/base/widgets/intro_box.dart';

void main() {
  testWidgets('설명 길이와 사용 폭, 글자 배율에 따라 펼치기 버튼을 표시한다', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Future<void> show(
      String intro, {
      double width = 300,
      double scale = 1,
    }) => tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(
                size: const Size(800, 600),
                textScaler: TextScaler.linear(scale),
              ),
              child: SizedBox(
                width: width,
                child: IntroBox(
                  intro: intro,
                  lineIntro: '',
                  theme: LightTheme(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final more = find.byTooltip('설명 더보기');
    for (final text in [
      '  ',
      '한 줄',
      List.filled(5, '줄').join('\n'),
    ]) {
      await show(text);
      expect(more, findsNothing);
    }
    final text = List.filled(15, '캠핑장').join(' ');
    await show(text, width: 600);
    expect(more, findsNothing);
    await show(text, width: 100);
    expect(more, findsOneWidget);
    await tester.tap(more);
    await tester.pump();
    expect(tester.widget<Text>(find.text(text)).maxLines, isNull);
    await tester.tap(find.byTooltip('설명 접기'));
    await tester.pump();
    expect(tester.widget<Text>(find.text(text)).maxLines, 5);
    await show(text, width: 300, scale: 2);
    expect(more, findsOneWidget);
  });
}
