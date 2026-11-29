import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/deeplinks/deeplink.dart';
import 'package:shopping_list/localization.dart';

void main() {
  test('share link carries only the list id', () {
    final link = Deeplink.createLink('abc123');

    expect(Deeplink.isListLink(link), isTrue);
    expect(link.queryParameters, {idKey: 'abc123'});
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('loads ${locale.languageCode} translations', (tester) async {
      late AppLocalizations l;
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l = AppLocalizations.of(context);
              return const SizedBox();
            },
          ),
        ),
      );

      expect(l.invitedInToLists('Milk'), contains('Milk'));
      expect(l.loginToAddList, isNotEmpty);
      expect(l.sortAuto, isNotEmpty);
    });
  }
}
