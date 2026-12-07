import 'dart:convert';
import 'dart:io';

import 'package:barosalaada/core/assets/app_assets.dart';
import 'package:barosalaada/core/theme/app_theme.dart';
import 'package:barosalaada/features/learning/illustration_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/assets/asset_validator.dart';
import '../../tool/assets/inventory.dart';
import '../../tool/content/content_bundle.dart';
import '../../tool/content/validator.dart';

final Directory _root = Directory.current;

Map<String, Object?> _manifest() => asMap(
  jsonDecode(File('${_root.path}/$kAssetManifestPath').readAsStringSync()),
);

Set<String> _codes(AssetValidator v) =>
    (v..run()).errors.map((ContentIssue i) => i.code).toSet();

AssetSpec _copy(
  AssetSpec a, {
  String? id,
  List<String>? contentIds,
  String? verdict,
}) => AssetSpec(
  id: id ?? a.id,
  path: a.path,
  module: a.module,
  category: a.category,
  role: a.role,
  contentIds: contentIds ?? a.contentIds,
  so: a.so,
  en: a.en,
  ar: a.ar,
  specId: a.specId,
  pairWith: a.pairWith,
  verdict: verdict ?? a.verdict,
  scene: a.scene,
  ships: a.ships,
  note: a.note,
);

void main() {
  group('asset manifest', () {
    test('real assets and manifest have no validation errors', () {
      final AssetValidator v = AssetValidator(
        _root,
        kAssets,
        manifest: _manifest(),
      )..run();
      expect(v.errors.map((ContentIssue i) => '$i'), isEmpty);
    });

    test('manifest lists every inventory asset once, with real file sizes', () {
      final List<Map<String, Object?>> entries = asList(_manifest()['assets'])
          .map(asMap)
          .toList();
      expect(entries.length, kAssets.length);
      for (final Map<String, Object?> e in entries) {
        final File f = File('${_root.path}/${e['filePath']}');
        expect(f.existsSync(), e['generationStatus'] == 'generated');
        if (f.existsSync()) expect(e['fileSizeBytes'], f.lengthSync());
        expect(e['approvalStatus'], 'not_approved');
        expect(e['mirrorInRtl'], isFalse);
      }
    });

    test('only arrow/marker icons are bundled, and all of them are', () {
      final List<String> registered = pubspecAssets(
        File('${_root.path}/pubspec.yaml').readAsStringSync(),
      );
      final Set<String> bundled = kAssets
          .where((AssetSpec a) => isRegistered(a.path, registered))
          .map((AssetSpec a) => a.path)
          .toSet();
      expect(bundled, AppAssets.all.toSet());
      for (final AssetSpec a in kAssets) {
        if (isRegistered(a.path, registered)) expect(a.category, 'ui_icon');
      }
    });
  });

  group('asset validator catches', () {
    test('a duplicate asset id', () {
      final List<AssetSpec> list = <AssetSpec>[
        ...kAssets,
        _copy(kAssets.first),
      ];
      expect(
        _codes(AssetValidator(_root, list, manifest: _manifest())),
        contains('duplicate_id'),
      );
    });

    test('a broken content reference', () {
      final List<AssetSpec> list = kAssets
          .map(
            (AssetSpec a) => a.id == 'img.wudu.wash_face'
                ? _copy(a, contentIds: <String>['wudu.step.does_not_exist'])
                : a,
          )
          .toList();
      expect(
        _codes(AssetValidator(_root, list, manifest: _manifest())),
        contains('broken_reference'),
      );
    });

    test('a comparison marker that contradicts the verified verdict', () {
      final List<AssetSpec> list = kAssets
          .map(
            (AssetSpec a) => a.id == 'img.wudu.mistake_water_incorrect'
                ? _copy(a, verdict: 'invalidating')
                : a,
          )
          .toList();
      expect(
        _codes(AssetValidator(_root, list, manifest: _manifest())),
        contains('verdict_mismatch'),
      );
    });

    test('unapproved religious illustrations registered for production', () {
      final AssetValidator v = AssetValidator(
        _root,
        kAssets,
        manifest: _manifest(),
        pubspec: 'flutter:\n  assets:\n    - assets/images/prayer_times/\n',
      );
      expect(_codes(v), contains('unapproved_in_production'));
    });

    test('an AI recorded as approver', () {
      final Map<String, Object?> m = _manifest();
      final Map<String, Object?> e = asMap(asList(m['assets']).first);
      e['approvalStatus'] = 'approved';
      e['visualReviewStatus'] = 'approved';
      e['religiousReviewStatus'] = 'approved';
      e['review'] = <String, Object?>{
        'approvedBy': 'Claude AI',
        'approvalDate': '2026-12-07',
      };
      expect(
        _codes(AssetValidator(_root, kAssets, manifest: m)),
        contains('ai_approval'),
      );
    });

    test('a missing manifest', () {
      expect(_codes(AssetValidator(_root, kAssets)), contains('manifest'));
    });
  });

  group('rendering', () {
    testWidgets('every generated SVG parses with flutter_svg', (
      WidgetTester tester,
    ) async {
      final List<AssetSpec> svgs = kAssets
          .where((AssetSpec a) => a.isSvg)
          .toList();
      expect(svgs, hasLength(33));
      await tester.runAsync(() async {
        for (final AssetSpec a in svgs) {
          final String svg = File('${_root.path}/${a.path}').readAsStringSync();
          final PictureInfo info = await vg.loadPicture(
            SvgStringLoader(svg),
            null,
          );
          expect(info.size.width, a.width.toDouble(), reason: a.id);
          info.picture.dispose();
        }
      });
    });

    for (final Brightness b in Brightness.values) {
      for (final TextDirection dir in TextDirection.values) {
        for (final double width in <double>[320, 1200]) {
          testWidgets(
            'bundled icons render in IllustrationView ($b, $dir, ${width.toInt()} px)',
            (WidgetTester tester) async {
              tester.view.physicalSize = Size(width, 900);
              tester.view.devicePixelRatio = 1;
              addTearDown(tester.view.reset);
              await tester.pumpWidget(
                MaterialApp(
                  theme: b == Brightness.light
                      ? AppTheme.light()
                      : AppTheme.dark(),
                  home: Directionality(
                    textDirection: dir,
                    child: Scaffold(
                      body: ListView(
                        children: <Widget>[
                          for (final String path in AppAssets.all)
                            IllustrationView(
                              semanticLabel: path,
                              maxHeight: 160,
                              child: SvgPicture.asset(path),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 200)),
              );
              await tester.pumpAndSettle();
              expect(tester.takeException(), isNull);
              expect(find.byType(SvgPicture), findsWidgets);
              // Artwork is never mirrored: it sits in an LTR Directionality.
              final Directionality inner = tester.widget<Directionality>(
                find
                    .ancestor(
                      of: find.byType(SvgPicture).first,
                      matching: find.byType(Directionality),
                    )
                    .first,
              );
              expect(inner.textDirection, TextDirection.ltr);
            },
          );
        }
      }
    }
  });
}
