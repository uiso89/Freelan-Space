import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growth_circle/admin_main.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  for (final desktop in [true, false]) {
    testWidgets(
      'admin security is reachable in ${desktop ? 'desktop' : 'compact'} navigation',
      (tester) async {
        tester.view.physicalSize = desktop
            ? const Size(1440, 900)
            : const Size(800, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final client = SupabaseClient(
          'https://example.test',
          'synthetic',
          authOptions: const AuthClientOptions(autoRefreshToken: false),
          httpClient: MockClient(
            (request) async => http.Response(
              request.url.path.endsWith('admin_workspace_role')
                  ? '"viewer"'
                  : request.url.path.endsWith('admin_mfa_required')
                  ? 'true'
                  : '[]',
              200,
              request: request,
              headers: {'content-type': 'application/json'},
            ),
          ),
        );
        final gateway = SupabaseAdminGateway(client);
        await tester.pumpWidget(
          MaterialApp(
            home: desktop
                ? AdminDesktopConsole(
                    gateway: gateway,
                    onLogout: () async {},
                    onLanguage: () {},
                  )
                : AdminDashboard(
                    gateway: gateway,
                    onLogout: () async {},
                    onLanguage: () {},
                  ),
          ),
        );
        await tester.pumpAndSettle();
        if (desktop) {
          final sidebar = find.descendant(
            of: find.byKey(const Key('admin_sidebar')),
            matching: find.byType(Scrollable),
          );
          final group = find.widgetWithText(ListTile, 'App management');
          await tester.scrollUntilVisible(group, 120, scrollable: sidebar);
          await tester.tap(group);
          await tester.pumpAndSettle();
          final entry = find.widgetWithText(ListTile, 'Admin security');
          await tester.scrollUntilVisible(entry, 120, scrollable: sidebar);
          await tester.tap(entry);
        } else {
          await tester.tap(find.byTooltip('Workspace'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Admin security').last);
        }
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('admin_mfa_required')), findsOneWidget);
        expect(
          tester
              .widget<SwitchListTile>(
                find.byKey(const Key('admin_mfa_required')),
              )
              .value,
          isTrue,
        );
        expect(find.text('Campaign reports'), findsNothing);
        await tester.pumpWidget(const SizedBox.shrink());
      client.dispose();
      },
    );
  }
}
