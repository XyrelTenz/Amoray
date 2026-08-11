import 'package:flutter_test/flutter_test.dart';
import 'package:go_router_modular/go_router_modular.dart';
import 'package:amoray/app_module.dart';
import 'package:amoray/app_widget.dart';
import 'package:amoray/src/core/routing/app_routes.dart';

void main() {
  testWidgets('app exposes Gallery, Add, and Music tabs', (
    WidgetTester tester,
  ) async {
    await Modular.configure(
      appModule: AppModule(),
      initialRoute: AppRoutes.galleryPath,
      debugLogDiagnostics: false,
      debugLogDiagnosticsGoRouter: false,
      debugLogEventBus: false,
    );

    await tester.pumpWidget(const AppWidget());
    await tester.pumpAndSettle();

    expect(find.text('Gallery'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Music'), findsOneWidget);

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add to Amoray'), findsOneWidget);
    expect(find.text('Photo'), findsOneWidget);
    expect(find.text('Video'), findsOneWidget);
    expect(find.text('Audio'), findsOneWidget);

    await tester.tap(find.text('Music'));
    await tester.pumpAndSettle();

    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Active playlist'), findsOneWidget);
  });
}
