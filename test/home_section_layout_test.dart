import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:to_camp/core/models/pagination_state.dart';
import 'package:to_camp/data/models/camping_model.dart';
import 'package:to_camp/presentation/home/widgets/home_app_bar.dart';
import 'package:to_camp/presentation/home/widgets/mini_card/mini_card_list_view.dart';

void main() {
  for (final (width, bannerHeight) in [
    (320.0, 350.0),
    (600.0, 400.0),
    (1000.0, 500.0),
  ]) {
    testWidgets('홈 배너와 더 보기 터치 영역 · 폭 ${width.toInt()}', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.reset);

      const title = '이런 캠핑장은 어때요?';
      var taps = 0;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: CustomScrollView(
                slivers: [
                  const HomeAppBar(),
                  SliverToBoxAdapter(
                    child: MiniCardListView(
                      label1: title,
                      label2: '더 보기',
                      state: PaginationSuccess<CampingModel>(
                        items: [],
                        hasMore: false,
                      ),
                      emptyString: '',
                      onReadMore: () => taps++,
                      onRefresh: () {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<SliverAppBar>(find.byType(SliverAppBar))
            .expandedHeight,
        bannerHeight,
      );
      expect(tester.getTopLeft(find.text(title)).dx, 12);

      final label = tester.getRect(find.text('더 보기'));
      for (final dy in [-23.5, 23.5]) {
        await tester.tapAt(label.center + Offset(0, dy));
      }
      expect(taps, 2);
      expect(tester.takeException(), isNull);
    });
  }
}
