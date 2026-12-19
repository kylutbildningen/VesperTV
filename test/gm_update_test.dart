// Uppdatering från hubben: svaret, jämförelsen med installerad version,
// "Senare" i ett dygn, nedladdningen med sha256-kontroll och rutan.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/gm/gm_hub.dart';
import 'package:nox_iptv/gm/gm_ui.dart';
import 'package:nox_iptv/gm/gm_update.dart';
import 'package:nox_iptv/l10n/gm/gm_l10n.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/services/app_update_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

final apk = Uint8List.fromList(List.generate(40000, (i) => i % 251));
final sum = sha256.convert(apk).toString();

Map<String, dynamic> answer({int code = 29900000, String? digest, int? size}) => {
      'code': code,
      'name': '1.0.76',
      'sha256': digest ?? sum,
      'size': size ?? apk.length,
      'url': '/ladda/vesper.apk',
      'news': {
        'sv': ['Alla säsonger', 'Appen uppdaterar sig själv'],
        'en': ['Every season', 'The app updates itself'],
        'es': ['Todas las temporadas', 'La app se actualiza sola'],
      },
    };

/// Hubben i testet: /app/enhet/version och /ladda/vesper.apk.
MockClient hub(Map<String, dynamic> Function() version,
        {List<int>? file, List<String>? asked}) =>
    MockClient((req) async {
      asked?.add(req.url.path);
      if (req.url.path == '/app/enhet/version') {
        return http.Response.bytes(utf8.encode(jsonEncode(version())), 200);
      }
      if (req.url.path == '/ladda/vesper.apk') {
        return http.Response.bytes(file ?? apk, 200);
      }
      return http.Response('', 404);
    });

class FakeInstall extends AppUpdateService {
  var allowed = true;
  var asked = 0;
  final installed = <String>[];
  @override
  Future<bool> canRequestInstalls() async => allowed;
  @override
  Future<void> requestInstallPermission() async => asked++;
  @override
  Future<void> installApk(String filePath) async => installed.add(filePath);
}

void main() {
  late Directory dir;

  setUp(() {
    L10n.code = 'sv';
    SharedPreferences.setMockInitialValues({});
    GmUpdate.reset();
    GmHub.testOrigin = 'http://hubben.test';
    GmUpdate.debugInstalled = 29800000;
    dir = Directory.systemTemp.createTempSync('gm_update_test');
    GmUpdate.debugDir = dir;
  });

  tearDown(() {
    GmUpdate.reset();
    GmHub.testOrigin = null;
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  test('hubbens svar läses, och ett trasigt svar annonserar ingenting', () {
    final info = GmUpdateInfo.parse(answer())!;
    expect(info.code, 29900000);
    expect(info.sha256, sum);
    expect(info.newsFor('es'), ['Todas las temporadas', 'La app se actualiza sola']);
    // Ett språk som saknas får engelska.
    expect(info.newsFor('fr').first, 'Every season');
    expect(GmUpdateInfo.parse({}), isNull);
    expect(GmUpdateInfo.parse(answer(digest: 'abc')), isNull);
    expect(GmUpdateInfo.parse(answer(size: 0)), isNull);
    // Bara hubbens egna nedladdningar: ingen annan adress.
    expect(
        GmUpdateInfo.parse({...answer(), 'url': 'http://annan.test/x.apk'}),
        isNull);
    expect(GmUpdateInfo.parse({...answer(), 'url': '/ladda/../x.apk'}), isNull);
  });

  test('versionen visas med byggets klockslag', () {
    final code = DateTime(2026, 12, 19, 21, 30).millisecondsSinceEpoch ~/ 60000;
    expect(gmVersionLabel('1.0.76', code), '1.0.76 (2026-12-19 21:30)');
    expect(gmVersionLabel('1.0.76', 1287), '1.0.76 (1287)');
  });

  test('bara en nyare version annonseras', () async {
    GmUpdate.debugClient = hub(() => answer());
    expect((await GmUpdate.check(force: true))?.code, 29900000);
    GmUpdate.debugInstalled = 29900000;
    expect(await GmUpdate.check(force: true), isNull);
    GmUpdate.debugInstalled = 29900001;
    expect(await GmUpdate.check(force: true), isNull);
  });

  test('hubben frågas en gång per dygn', () async {
    final asked = <String>[];
    GmUpdate.debugClient = hub(() => answer(), asked: asked);
    final t = DateTime(2026, 12, 19, 10);
    await GmUpdate.check(now: t);
    await GmUpdate.check(now: t.add(const Duration(hours: 23)));
    expect(asked.length, 1);
    await GmUpdate.check(now: t.add(const Duration(hours: 24, minutes: 1)));
    expect(asked.length, 2);
  });

  test('når appen inte hubben annonseras ingenting, och bara Sök säger till',
      () async {
    GmUpdate.debugClient = MockClient((_) async => http.Response('', 502));
    expect(await GmUpdate.check(), isNull);
    expect(GmUpdate.check(force: true), throwsException);
  });

  test('Senare döljer rutan i ett dygn', () async {
    final t = DateTime(2026, 12, 19, 20);
    expect(await GmUpdate.snoozed(now: t), isFalse);
    await GmUpdate.later(now: t);
    expect(await GmUpdate.snoozed(now: t.add(const Duration(hours: 23))), isTrue);
    expect(
        await GmUpdate.snoozed(now: t.add(const Duration(hours: 24, minutes: 1))),
        isFalse);
  });

  test('nedladdningen kontrolleras mot sha256 och visar förlopp', () async {
    GmUpdate.debugClient = hub(() => answer());
    final steps = <double>[];
    final file = await GmUpdate.download(GmUpdateInfo.parse(answer())!,
        progress: steps.add);
    expect(file.path, endsWith('vesper-gm-29900000.apk'));
    expect(sha256.convert(file.readAsBytesSync()).toString(), sum);
    expect(steps.last, 1);
  });

  test('en fil som inte stämmer tas bort och installeras inte', () async {
    final other = Uint8List.fromList(List.filled(apk.length, 7));
    GmUpdate.debugClient = hub(() => answer(), file: other);
    await expectLater(
        GmUpdate.download(GmUpdateInfo.parse(answer())!),
        throwsA(isA<GmUpdateError>()
            .having((e) => e.why, 'why', GmUpdateFailure.badFile)));
    expect(dir.listSync(), isEmpty);
    // För stor fil: avbryts och tas bort.
    GmUpdate.debugClient = hub(() => answer(), file: [...apk, 1, 2, 3]);
    await expectLater(GmUpdate.download(GmUpdateInfo.parse(answer())!),
        throwsA(isA<GmUpdateError>()));
    expect(dir.listSync(), isEmpty);
  });

  test('en äldre nedladdning städas bort', () async {
    File('${dir.path}/vesper-gm-1.apk').writeAsBytesSync([1, 2, 3]);
    GmUpdate.debugClient = hub(() => answer());
    await GmUpdate.download(GmUpdateInfo.parse(answer())!);
    expect(dir.listSync().map((f) => f.uri.pathSegments.last),
        ['vesper-gm-29900000.apk']);
  });

  test('texterna finns på tre språk', () {
    for (final (code, title, now, later) in [
      ('sv', 'Ny version finns', 'Uppdatera nu', 'Senare'),
      ('en', 'New version available', 'Update now', 'Later'),
      ('es', 'Hay una versión nueva', 'Actualizar ahora', 'Más tarde'),
    ]) {
      L10n.code = code;
      expect(gt('update.title'), title);
      expect(gt('update.now'), now);
      expect(gt('update.later'), later);
      for (final k in [
        'version', 'cancel', 'retry', 'downloading', 'verifying', 'failed',
        'badFile', 'permTitle', 'permText', 'permOpen', 'search', 'searching',
        'latest', 'found', 'checkFailed', 'installed', 'settingsSub',
      ]) {
        expect(gt('update.$k'), isNot('update.$k'));
      }
    }
  });

  group('rutan', () {
    /// Hemskärmen med rutan ovanpå, öppnad som i appen (GmUpdate.offer).
    Future<void> show(WidgetTester tester, FakeInstall svc) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      GmUpdate.debugService = svc;
      GmUpdate.available.value = GmUpdateInfo.parse(answer());
      late BuildContext home;
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) {
          home = context;
          return const ColoredBox(color: gmBg, child: Text('Hem'));
        }),
      ));
      unawaited(GmUpdate.offer(home));
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<void> key(WidgetTester tester, LogicalKeyboardKey k) async {
      await tester.sendKeyEvent(k);
      await tester.pump();
    }

    testWidgets('visar nyheterna på profilens språk och de två knapparna',
        (tester) async {
      L10n.code = 'es';
      await show(tester, FakeInstall());
      expect(find.text('Hay una versión nueva'), findsOneWidget);
      expect(find.text('Todas las temporadas'), findsOneWidget);
      expect(find.text('Actualizar ahora'), findsOneWidget);
      expect(find.text('Más tarde'), findsOneWidget);
    });

    /// Trycker knapp [i] i verklig tid (nedladdningen läser och skriver fil).
    Future<void> press(WidgetTester tester, int i,
        {bool Function()? until}) async {
      await tester.runAsync(() async {
        // ignore: avoid_dynamic_calls
        (tester.state(find.byType(GmUpdateDialog)) as dynamic).press(i);
        for (var n = 0; n < 60 && !(until?.call() ?? n > 2); n++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pump();
    }

    testWidgets('Senare sparas i ett dygn', (tester) async {
      await show(tester, FakeInstall());
      expect(find.byType(GmUpdateDialog), findsOneWidget);
      await press(tester, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(GmUpdateDialog), findsNothing);
      expect(await tester.runAsync(GmUpdate.snoozed), isTrue);
      // Uppskjuten: rutan kommer inte tillbaka på hemskärmen.
      unawaited(GmUpdate.offer(tester.element(find.text('Hem'))));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(GmUpdateDialog), findsNothing);
    });

    testWidgets('Uppdatera nu laddar ner, kontrollerar och öppnar installationen',
        (tester) async {
      GmUpdate.debugClient = hub(() => answer());
      final svc = FakeInstall();
      await show(tester, svc);
      await press(tester, 0, until: () => svc.installed.isNotEmpty);
      expect(svc.installed.single, endsWith('vesper-gm-29900000.apk'));
    });

    testWidgets('utan behörighet: förklaring först, sedan rätt inställning',
        (tester) async {
      GmUpdate.debugClient = hub(() => answer());
      final svc = FakeInstall()..allowed = false;
      await show(tester, svc);
      await press(tester, 0,
          until: () => File('${dir.path}/vesper-gm-29900000.apk').existsSync());
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
      expect(find.text('Tillåt installation'), findsOneWidget);
      expect(find.text('Öppna inställningen'), findsOneWidget);
      expect(svc.installed, isEmpty);
      await key(tester, LogicalKeyboardKey.select);
      expect(svc.asked, 1);
      // Tillbaka i appen med behörigheten på: installationen öppnas.
      svc.allowed = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump();
      expect(svc.installed.length, 1);
    });

    // Bilder till rapporten: GM_SHOT_DIR=<mapp> flutter test test/gm_update_test.dart
    testWidgets('bilder av rutan', (tester) async {
      final out = Platform.environment['GM_SHOT_DIR'];
      if (out == null) return;
      await tester.runAsync(() async {
        final font = FontLoader('Inter');
        for (final f in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
          font.addFont(File('assets/fonts/Inter-$f.ttf')
              .readAsBytes()
              .then((b) => ByteData.view(b.buffer)));
        }
        await font.load();
      });
      for (final code in ['sv', 'en', 'es']) {
        L10n.code = code;
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1;
        final boundary = GlobalKey();
        await tester.pumpWidget(MaterialApp(
          key: ValueKey(code),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: boundary,
            child: ColoredBox(
              color: gmBg,
              child: GmUpdateDialog(
                  info: GmUpdateInfo.parse({
                    ...answer(
                        code: DateTime(2026, 12, 19, 22, 10)
                                .millisecondsSinceEpoch ~/
                            60000),
                    'news': jsonDecode(
                        File('gm-nyheter.json').readAsStringSync()),
                  })!,
                  service: FakeInstall()),
            ),
          ),
        ));
        await tester.pump();
        await tester.runAsync(() async {
          final render = boundary.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
          final image = await render.toImage();
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$out/uppdateringsruta-$code.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }
      tester.view.reset();
    });
  });
}
