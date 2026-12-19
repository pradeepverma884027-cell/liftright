import 'dart:convert';
import 'dart:typed_data';

import 'package:liftright_core/liftright_core.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

/// R-05: session report generated on the device, shared only by the user.
Future<Uint8List> buildSessionPdf(SessionSummary s) async {
  final doc = pw.Document(
    title: 'LiftRight session ${s.startedAt.toIso8601String()}',
  );
  final ex = s.exposureSec;
  final total =
      (ex['neutral'] ?? 0) + (ex['moderate'] ?? 0) + (ex['awkward'] ?? 0);
  String pct(double? v) =>
      total == 0 ? '0%' : '${(100 * (v ?? 0) / total).round()}%';
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      build: (ctx) => [
        pw.Text(
          'LiftRight session report',
          style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(
          '${s.startedAt.toLocal()} to ${s.endedAt.toLocal()} · ${s.mode.name} mode',
        ),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          data: [
            [
              'Reps',
              'Within thresholds',
              'Forward bend',
              'Twist',
              'Side bend',
              'Speed',
              'Stoop',
            ],
            [
              '${s.repCount}',
              '${s.percentWithin.round()}%',
              '${s.flagged(Channel.flexion)}',
              '${s.flagged(Channel.twist)}',
              '${s.flagged(Channel.lateral)}',
              '${s.flagged(Channel.speed)}',
              '${s.flagged(Channel.stoop)}',
            ],
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Text(
          'Camera: ${s.view.name} view. Thresholds: forward bend ${s.thresholds['flexion']}°, twist ${s.thresholds['twist']}°, '
          'side ${s.thresholds['lateral']}°, speed ${s.thresholds['speed']}°/s',
        ),
        pw.Text(
          'Trunk exposure (ISO 11226 bands): neutral ${pct(ex['neutral'])}, '
          'moderate ${pct(ex['moderate'])}, awkward ${pct(ex['awkward'])}',
        ),
        if (s.dataQualityFlags.isNotEmpty)
          pw.Text('Data quality flags: ${s.dataQualityFlags.join(', ')}'),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          headers: [
            '#',
            'Bend°',
            'Twist°',
            'Side°',
            'Knee°',
            '°/s',
            'Duration s',
            'Flags',
          ],
          data: [
            for (final r in s.reps)
              [
                '${r.index}',
                r.peak.flexion.toStringAsFixed(0),
                r.peak.twist.toStringAsFixed(0),
                r.peak.lateral?.toStringAsFixed(0) ?? '-',
                r.peak.kneeFlexion?.toStringAsFixed(0) ?? '-',
                r.peak.speed.toStringAsFixed(0),
                (r.durationMs / 1000).toStringAsFixed(1),
                r.flags.isEmpty
                    ? 'within'
                    : r.flags.map((f) => f.name).join(', '),
              ],
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Text(
          'LiftRight measures movement against user-set thresholds. It does not diagnose, predict injury '
          'or rate a lift as safe. Shared by the user.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
        ),
      ],
    ),
  );
  return doc.save();
}

Future<void> shareSessionPdf(SessionSummary s) async {
  final bytes = await buildSessionPdf(s);
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          bytes,
          mimeType: 'application/pdf',
          name: 'liftright-${s.id.substring(0, 8)}.pdf',
        ),
      ],
      text: 'LiftRight session report',
    ),
  );
}

Future<void> shareJson(String json, String name) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [
        XFile.fromData(
          Uint8List.fromList(utf8.encode(json)),
          mimeType: 'application/json',
          name: name,
        ),
      ],
    ),
  );
}
