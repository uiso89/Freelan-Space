import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:growth_circle/admin_website_tips.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  testWidgets('editor can publish a tip and viewer cannot edit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final rows = <Map<String, dynamic>>[];
    Map<String, dynamic>? saved;
    final calls = <String>[];
    final client = SupabaseClient(
      'https://example.test',
      'key',
      authOptions: const AuthClientOptions(autoRefreshToken: false),
      httpClient: MockClient((request) async {
        final path = request.url.path;
        calls.add(path);
        if (path.endsWith('/admin_website_instagram_tips')) {
          return http.Response(
            jsonEncode(rows),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/admin_mfa_required')) {
          return http.Response(
            'false',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/admin_save_website_instagram_tip')) {
          saved = jsonDecode(request.body) as Map<String, dynamic>;
          rows.add({
            'id': 'one',
            'title': saved!['p_title'],
            'body': saved!['p_body'],
            'published': saved!['p_published'],
          });
          return http.Response(
            '"one"',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        return http.Response('Not found', 404);
      }),
    );
    addTearDown(() {
      client.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(home: AdminWebsiteTipsPage(client: client, canEdit: true)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New tip'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'New feature',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Tip'),
      'How to use it',
    );
    await tester.tap(find.byType(SwitchListTile));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      saved?['p_published'],
      true,
      reason:
          'Calls: $calls; save error: ${find.text("Unable to save tip. Please try again.").evaluate().length}; validation: ${find.textContaining("Enter a title").evaluate().length}',
    );
    expect(find.text('New feature'), findsOneWidget);
    expect(find.textContaining('Published'), findsOneWidget);
    await tester.pumpWidget(
      MaterialApp(
        home: AdminWebsiteTipsPage(
          key: const ValueKey('viewer'),
          client: client,
          canEdit: false,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('New feature'), findsOneWidget);
    expect(find.text('New tip'), findsNothing);
    expect(find.byTooltip('Edit'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
  });
}
