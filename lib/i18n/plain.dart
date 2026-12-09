/// Astrology words explained in everyday language. Labels that use one of
/// these words show a small (?) that opens the explanation.
library;

import 'package:flutter/material.dart';

import 'lang.dart';

/// key -> (Sinhala, English, Tamil) explanation.
const Map<String, (String, String, String)> glossary = {
  'lagna': ('ලග්නය කියන්නේ ඔයා උපන් මොහොතේ නැගෙනහිර අහසේ උදා වෙමින් තිබුණු රාශියයි. ඔයාගේ ගතිගුණ හා ජීවිතයේ මූලික හැඩය එයින් පෙන්වනවා.',
      'The lagna is the sign rising in the east at the moment of birth. It shows your nature and the basic shape of your life.',
      'லக்னம் என்பது பிறந்த நேரத்தில் கிழக்கில் உதித்துக் கொண்டிருந்த ராசி. உங்கள் இயல்பைக் காட்டும்.'),
  'rashi': ('රාශිය (හඳ රාශිය) කියන්නේ ඔයා උපන් වෙලාවේ හඳ තිබුණු රාශියයි. පත්තරේ "රාශි පලාපල" බලන්නේ මේකෙන්.',
      'Your Moon sign is the sign the Moon was in when you were born.',
      'சந்திர ராசி என்பது நீங்கள் பிறந்தபோது சந்திரன் இருந்த ராசி.'),
  'nakath': ('උපන් නැකත කියන්නේ ඔයා උපදින කොට හඳ ගමන් කරමින් හිටපු තරු කොටසයි. අහස කොටස් 27 කට බෙදලා තියෙනවා.',
      'Your birth nakshatra is the star group the Moon was passing at your birth (the sky is split into 27).',
      'ஜன்ம நட்சத்திரம்: பிறந்தபோது சந்திரன் கடந்த நட்சத்திரக் கூட்டம் (வானம் 27 பகுதிகள்).'),
  'tithi': ('තිථිය කියන්නේ හඳේ දවසයි: අමාවකේ සිට පොහොය දක්වා දවස් 15 යි, පොහොයේ සිට අමාවක දක්වා තවත් 15 යි.',
      'The tithi is the lunar day: 15 from new moon to full moon, and 15 back.',
      'திதி என்பது சந்திர நாள்: அமாவாசை முதல் பௌர்ணமி வரை 15, மீண்டும் 15.'),
  'yoga': ('දවසේ යෝගය ඉර හා හඳ එකට ගත්තම ලැබෙන කොටසක්. සමහර යෝග අලුත් වැඩ පටන් ගන්න හොඳ නැහැ.',
      'The day\'s yoga comes from the Sun and Moon together. Some yogas are not good for starting new work.',
      'நாள் யோகம் சூரியன், சந்திரன் இணைந்து வருவது. சில யோகங்கள் புதிய வேலைக்கு நல்லதல்ல.'),
  'karana': ('කරණය කියන්නේ තිථියෙන් භාගයක්. "විෂ්ටි" කරණය අසුබයි.',
      'A karana is half a tithi. The "Vishti" karana is inauspicious.',
      'கரணம் என்பது திதியின் பாதி. "விஷ்டி" கரணம் அசுபம்.'),
  'hora': ('හෝරාව කියන්නේ දවසේ පැයක් වගේ කොටසක්. හැම හෝරාවක්ම එක ග්‍රහයෙකුට අයිතියි. ගුරු, සිකුරු, බුධ, හඳ හෝරා හොඳයි.',
      'A hora is an hour-like part of the day, each ruled by a planet. Jupiter, Venus, Mercury and Moon horas are good.',
      'ஹோரை என்பது நாளின் ஒரு மணி நேரப் பகுதி. குரு, சுக்கிரன், புதன், சந்திர ஹோரைகள் நல்லவை.'),
  'rahu': ('රාහු කාලය දවසේ පැය 1½ ක අසුබ කාලයක්. ඒ වෙලාවේ අලුත් වැඩ පටන් ගන්නේ නැහැ.',
      'Rahu kalam is a 1½ hour inauspicious time each day. New work is not started in it.',
      'ராகு காலம் தினமும் 1½ மணி நேர அசுப காலம். புதிய வேலை தொடங்குவதில்லை.'),
  'dasha': ('දශාව කියන්නේ ජීවිතයේ කාල කොටසක්. හැම කොටසක්ම එක ග්‍රහයෙක් පාලනය කරනවා. මහ දශාව අවුරුදු ගණනක්, ඒක ඇතුළේ කුඩා "අන්තර් දශා" තියෙනවා.',
      'A dasha is a period of life ruled by one planet. A maha dasha lasts years and has shorter sub-periods inside it.',
      'தசை என்பது ஒரு கிரகம் ஆளும் வாழ்க்கைக் காலம். மகா தசைக்குள் சிறிய புக்திகள் உண்டு.'),
  'shesha': ('උපදිනකොට දැනටමත් ගත වෙමින් තිබුණු දශාවේ ඉතිරි කාලය.',
      'How much of the running dasha was left at birth.',
      'பிறக்கும்போது நடந்து கொண்டிருந்த தசையில் மீதமிருந்த காலம்.'),
  'ishta': ('ඉෂ්ට කාලය කියන්නේ ඉර උදා වෙලා උපත වෙනකම් ගිය කාලය, පැරණි පැය (පැය 1 = පැය 2½) වලින්.',
      'Ishta kala is the time from sunrise to birth, in traditional units.',
      'இஷ்ட காலம்: சூரிய உதயம் முதல் பிறப்பு வரை உள்ள நேரம், பாரம்பரிய அளவில்.'),
  'ayanamsha': ('ජ්‍යොතිෂයේ රාශි ගණන් කරන ක්‍රමයේ ගැළපීමක් (ලාහිරි). සාමාන්‍ය කෙනෙකුට මේක ගැන හිතන්න ඕනෑ නැහැ.',
      'A correction used to count the signs (Lahiri). You don\'t need to worry about it.',
      'ராசிகளைக் கணக்கிடப் பயன்படும் திருத்தம் (லாஹிரி).'),
  'bhava': ('කොටුව (භාවය) කියන්නේ කේන්දරයේ කොටු 12න් එකක්. හැම කොටුවක්ම ජීවිතයේ එක පැත්තක් (පවුල, රැකියාව, විවාහය ...) පෙන්වනවා.',
      'A house is one of the 12 boxes of the chart; each shows one part of life (family, work, marriage ...).',
      'பாவம் என்பது ஜாதகக் கட்டத்தின் 12 கட்டங்களில் ஒன்று.'),
  'strength': ('ශක්තිමත්ම (උච්ච) = ග්‍රහයා හොඳම තැන. තමන්ගේ ගෙදර (ස්වක්ෂේත්‍ර) = ශක්තිමත්. දුර්වල (නීච) = බලය අඩු. ආපස්සට (වක්‍ර) = පොළොවේ ඉඳන් බලනකොට ආපස්සට යනවා වගේ පේන කාලය.',
      'Exalted = strongest place. Own sign = strong. Debilitated = weak. Retrograde = seems to move backwards.',
      'உச்சம் = மிக வலிமை. ஆட்சி = வலிமை. நீசம் = பலவீனம். வக்ரம் = பின்னோக்கிச் செல்வது போல.'),
  'navamsha': ('නවාංශකය කියන්නේ හැම රාශියක්ම කොටස් 9 කට බෙදලා හදන දෙවෙනි කේන්දරයක්. විවාහය හා ග්‍රහ බලය බලන්න පාවිච්චි කරනවා.',
      'The navamsha is a second chart made by splitting each sign into 9. Used for marriage and planet strength.',
      'நவாம்சம்: ஒவ்வொரு ராசியையும் 9 ஆகப் பிரித்து வரும் இரண்டாம் கட்டம்.'),
  'apala': ('අපල කාලය කියන්නේ ශනි, රාහු වගේ ග්‍රහයන් ඔයාගේ රාශියට අමාරු තැනක ගමන් කරන කාලය. සාඩේසාති = ශනි අපලය අවුරුදු 7½ ක්.',
      'A hard period is when planets like Saturn or Rahu pass a difficult place for your sign. Sade sati = 7½ years of Saturn.',
      'கஷ்ட காலம்: சனி, ராகு போன்றவை உங்கள் ராசிக்கு கடினமான இடத்தில் செல்லும் காலம்.'),
  'papa': ('පාප සාම්‍යය කියන්නේ දෙදෙනාගේ කේන්දරවල කුජ, ශනි, රාහු, කේතු වගේ ග්‍රහයන්ගේ අමාරු බලය සමානද කියලා බලන එක.',
      'Papa samya checks that the hard planets (Mars, Saturn, Rahu, Ketu) weigh about the same in both charts.',
      'பாப சாம்யம்: இருவர் ஜாதகத்திலும் பாப கிரக பலம் சமமா என்று பார்ப்பது.'),
  'tara': ('දවසේ නැකත ඔයාගේ උපන් නැකතට ගැළපෙනවද කියලා බලන ක්‍රමය (තාරා බලය). හඳ ඔයාගේ රාශියට හොඳ තැනකද කියලා බලන එක චන්ද්‍ර බලය.',
      'Checks whether the day\'s nakshatra suits your birth nakshatra (tara bala) and the Moon is in a good place for your sign (chandra bala).',
      'தாரா பலம், சந்திர பலம்: அன்றைய நட்சத்திரம் உங்கள் நட்சத்திரத்துக்குப் பொருந்துமா என்று பார்ப்பது.'),
};

String explain(String key) {
  final e = glossary[key]!;
  return tr(e.$1, e.$2, e.$3);
}

void showExplain(BuildContext context, String key, String title) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (c) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(c).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(explain(key), style: const TextStyle(height: 1.6)),
        ]),
      ),
    );

/// A label with a small (?) that explains the word.
class TermLabel extends StatelessWidget {
  const TermLabel(this.text, this.term, {super.key, this.style});
  final String text;
  final String term;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => InkWell(
        key: Key('term-$term'),
        borderRadius: BorderRadius.circular(6),
        onTap: () => showExplain(context, term, text),
        child: Text.rich(TextSpan(children: [
          TextSpan(text: text, style: style),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.only(left: 3),
              child: Icon(Icons.help_outline, size: 14, color: Theme.of(context).colorScheme.outline),
            ),
          ),
        ])),
      );
}
