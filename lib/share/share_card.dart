/// Picture cards to share on WhatsApp / Facebook: today's palapala, a
/// porondam result. Every card carries the app's name and invite link, so a
/// share brings new users.
library;

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../i18n/lang.dart';
import '../report/pdf_report.dart' show renderWidgetToPng;
import '../ui/theme.dart';
import 'referral.dart';
import '../app_info.dart';

/// Card width in logical pixels (drawn at 3x: 1080 px wide).
const double shareCardWidth = 360;

class ShareCard extends StatelessWidget {
  const ShareCard({super.key, required this.kicker, required this.title, required this.body, this.stars, this.lines = const [], this.tall = false});

  /// 9:16, the shape of a WhatsApp Status.
  final bool tall;

  ShareCard asTall() => ShareCard(kicker: kicker, title: title, body: body, stars: stars, lines: lines, tall: true);

  /// Small line above the title (date, "porondam").
  final String kicker;
  final String title;
  final String body;
  final int? stars;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: shareCardWidth,
      constraints: tall ? const BoxConstraints(minHeight: shareCardWidth * 16 / 9) : null,
      padding: tall ? const EdgeInsets.fromLTRB(28, 56, 28, 56) : const EdgeInsets.fromLTRB(22, 24, 22, 18),
      decoration: BoxDecoration(gradient: headerGradient(Theme.of(context).colorScheme)),
      child: DefaultTextStyle(
        style: const TextStyle(fontFamily: 'NotoSansSinhala', color: Colors.white, fontSize: 14, height: 1.5),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(kicker, style: const TextStyle(color: brandGold, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3)),
          if (stars != null) ...[
            const SizedBox(height: 6),
            Text('★' * stars! + '☆' * (5 - stars!), style: const TextStyle(color: brandGold, fontSize: 22, letterSpacing: 2)),
          ],
          const SizedBox(height: 10),
          Text(body),
          for (final l in lines) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l, style: const TextStyle(fontSize: 12.5))),
          const SizedBox(height: 16),
          Container(height: 1, color: Colors.white24),
          const SizedBox(height: 10),
          Row(children: [
            const Text(appName, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                  onIPhone
                      ? tr('නොමිලේ App Store එකෙන්', 'Free on the App Store', 'App Store-ல் இலவசம்')
                      : tr('නොමිලේ Play Store එකෙන්', 'Free on Google Play', 'Google Play-ல் இலவசம்'),
                  textAlign: TextAlign.right, style: const TextStyle(fontSize: 11, color: Colors.white70)),
            ),
          ]),
        ]),
      ),
    );
  }
}

/// Where the share sheet points from. iPad needs this (without it the
/// share sheet throws); phones ignore it.
Rect shareOrigin(BuildContext context) {
  final box = context.findRenderObject();
  if (box is RenderBox && box.hasSize && box.size.width > 0 && box.size.height > 0) {
    return box.localToGlobal(Offset.zero) & box.size;
  }
  final size = MediaQuery.maybeSizeOf(context) ?? const Size(400, 800);
  return Rect.fromCenter(center: size.center(Offset.zero), width: 2, height: 2);
}

/// Text that goes with a shared card or invite.
String shareText(String what) => tr(
      '$what\nඔයාගේ ලග්න පලාපල, පොරොන්දම් හා නැකත් නොමිලේ බලන්න: ${Referral.instance.link}',
      '$what\nSee your own forecast, matching and good times free: ${Referral.instance.link}',
      '$what\nஉங்கள் பலன், பொருத்தம், நல்ல நேரம் இலவசமாக: ${Referral.instance.link}',
    );

/// Draws [card] and opens the share sheet. Gives the share coins.
Future<void> shareCard(BuildContext context, ShareCard card, {required String fileName, required String text}) async {
  final messenger = ScaffoldMessenger.of(context);
  final origin = shareOrigin(context);
  final tall = await _askShape(context);
  if (tall == null) return;
  if (tall) card = card.asTall();
  try {
    final png = await renderWidgetToPng(card, width: shareCardWidth, pixelRatio: 3);
    final r = await SharePlus.instance.share(ShareParams(
      files: [XFile.fromData(png, mimeType: 'image/png', name: fileName)],
      fileNameOverrides: [fileName],
      text: shareText(text),
      sharePositionOrigin: origin,
    ));
    if (r.status != ShareResultStatus.dismissed) await _thank(messenger);
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(tr('Share කරන්න බැරි වුණා: $e', 'Could not share: $e', 'பகிர முடியவில்லை: $e'))));
  }
}

/// Message picture or full-screen Status picture (null: closed).
Future<bool?> _askShape(BuildContext context) => showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            key: const Key('share_message'),
            leading: const Icon(Icons.chat_outlined),
            title: Text(tr('පණිවිඩයක් විදියට යවන්න', 'Send as a message', 'செய்தியாக அனுப்பு')),
            onTap: () => Navigator.pop(c, false),
          ),
          ListTile(
            key: const Key('share_status'),
            leading: const Icon(Icons.smartphone),
            title: Text(tr('WhatsApp Status එකට දාන්න', 'Put on WhatsApp Status', 'WhatsApp Status-இல் போடு')),
            subtitle: Text(tr('මුළු තිරයටම ලොකු පින්තූරයක්', 'A full-screen picture', 'முழுத்திரைப் படம்')),
            onTap: () => Navigator.pop(c, true),
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );

/// Shares just the invite link (Settings, home).
Future<void> shareInvite(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final r = await SharePlus.instance.share(ShareParams(
    sharePositionOrigin: shareOrigin(context),
    text: shareText(tr('මම $appName පාවිච්චි කරනවා.', 'I use $appName.', 'நான் $appName பயன்படுத்துகிறேன்.')),
  ));
  if (r.status != ShareResultStatus.dismissed) await _thank(messenger);
}

Future<void> _thank(ScaffoldMessengerState messenger) async {
  final got = await Referral.instance.rewardShare();
  if (got > 0) {
    messenger.showSnackBar(SnackBar(
        content: Text(tr('Share කළාට ස්තුතියි! කාසි $got ක් ලැබුණා.', 'Thanks for sharing! You got $got coins.', 'பகிர்ந்ததற்கு நன்றி! $got நாணயங்கள் கிடைத்தன.'))));
  }
}
