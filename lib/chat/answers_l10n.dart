/// The questions page in the current language. Sinhala answers come from the
/// palapala itself (answers_si.dart); that text is Sinhala only, so English
/// and Tamil get the short answers here, picked by the same stars, lagna and
/// life period. TODO(have a Tamil speaker check the Tamil).
library;

import '../engine/constants.dart';
import '../i18n/lang.dart';
import '../palapala/analysis.dart';
import 'answers_si.dart' as si;

String get chatWelcomeL => tr(
    si.chatWelcome,
    'Hello {name}! Here are short, ready-written answers based on your chart. Pick a question below, or type one with a word like job, marriage, money or tomorrow.',
    'வணக்கம் {name}! உங்கள் ஜாதகப்படி முன்பே எழுதப்பட்ட சிறு பதில்கள் இங்கே. கீழே ஒரு கேள்வியைத் தேர்ந்தெடுங்கள், அல்லது வேலை, திருமணம், பணம், நாளை போன்ற சொல்லுடன் எழுதுங்கள்.');
String get chatGreetingL => tr(
    si.chatGreeting,
    'Hello! Ask about today, tomorrow, work, marriage, money, studies, health, this period or your nature. You can also pick a question below.',
    'வணக்கம்! இன்று, நாளை, வேலை, திருமணம், பணம், கல்வி, ஆரோக்கியம், இந்தக் காலம் அல்லது உங்கள் குணம் பற்றிக் கேளுங்கள்.');
String get chatHelpL => tr(
    si.chatHelp,
    'The page looks at the words you type and shows a short answer that fits your chart. Try "When is my marriage?" or pick a question below.',
    'நீங்கள் எழுதும் சொற்களைப் பார்த்து உங்கள் ஜாதகத்துக்கு ஏற்ற சிறு பதிலைக் காட்டும். கீழே ஒரு கேள்வியையும் தேர்ந்தெடுக்கலாம்.');
String get chatUnknownL => tr(
    si.chatUnknown,
    'Sorry, there is no answer for that question. Ask about today, tomorrow, work, marriage, money, studies, health or this period. You can also pick a question below.',
    'மன்னிக்கவும், அந்தக் கேள்விக்குப் பதில் இல்லை. இன்று, நாளை, வேலை, திருமணம், பணம், கல்வி, ஆரோக்கியம் பற்றிக் கேளுங்கள். கீழே ஒரு கேள்வியையும் தேர்ந்தெடுக்கலாம்.');
String get chatMoreL => tr(si.chatMore, 'See more', 'மேலும் பார்க்க');
String get chatHintL => tr(si.chatHint, 'Type your question...', 'உங்கள் கேள்வியை எழுதுங்கள்...');
String get chatNoDayL => tr(
    'දවස ගැන දැන් බලන්න බැරි වුණා. "අද" පිටුව බලන්න.', 'The day could not be worked out now. See the "Today" page.', 'நாளை இப்போது கணிக்க முடியவில்லை. "இன்று" பக்கத்தைப் பாருங்கள்.');

typedef _T2 = (String, String); // English, Tamil
String _t(_T2 x) => lang == Lang.ta ? x.$2 : x.$1;

/// Per area: weak (1-2 stars), middling (3), good (4-5).
const Map<LifeArea, List<_T2>> _area = {
  LifeArea.career: [
    ('Your work life asks for patience. Steady effort and learning a skill help more than quick changes.', 'வேலை வாழ்க்கையில் பொறுமை தேவை. அவசர மாற்றங்களை விட நிலையான முயற்சியும் திறன் வளர்ப்பும் உதவும்.'),
    ('Your work life is steady, with ups and downs. Results grow as you stay with one path.', 'வேலை வாழ்க்கை ஏற்ற இறக்கத்துடன் நிலையானது. ஒரே பாதையில் தொடர்ந்தால் பலன் வளரும்.'),
    ('Work is a strong side of your chart. You can move up and earn respect.', 'வேலை உங்கள் ஜாதகத்தின் வலுவான பக்கம். உயர்வும் மதிப்பும் பெறலாம்.'),
  ],
  LifeArea.marriage: [
    ('Love and marriage need extra understanding. Take time to know the person before you decide.', 'காதல், திருமணத்தில் கூடுதல் புரிதல் தேவை. முடிவுக்கு முன் ஒருவரை நன்கு அறிந்துகொள்ளுங்கள்.'),
    ('Marriage looks fair. Talking openly keeps it strong.', 'திருமண வாழ்க்கை சுமாராக நன்று. மனம்விட்டுப் பேசுவது அதை வலுவாக்கும்.'),
    ('Marriage is a good side of your chart, with support and affection.', 'திருமணம் உங்கள் ஜாதகத்தின் நல்ல பக்கம்; ஆதரவும் அன்பும் கிடைக்கும்.'),
  ],
  LifeArea.finance: [
    ('Money comes with effort and can go quickly. Save a fixed part and avoid risky loans.', 'பணம் முயற்சியால் வரும், விரைவில் செலவாகலாம். ஒரு பகுதியைச் சேமியுங்கள்; ஆபத்தான கடன் வேண்டாம்.'),
    ('Money is fair. Planning your spending makes the difference.', 'பண நிலை சுமார். செலவைத் திட்டமிடுவது மாற்றத்தைத் தரும்.'),
    ('Money is a strong side of your chart. Saving and wise investing suit you.', 'பணம் உங்கள் ஜாதகத்தின் வலுவான பக்கம். சேமிப்பும் சிந்தித்த முதலீடும் ஏற்றது.'),
  ],
  LifeArea.education: [
    ('Studies need regular practice. Small daily lessons work better than last-minute effort.', 'கல்விக்குத் தொடர் பயிற்சி தேவை. கடைசி நேர முயற்சியை விட தினசரிச் சிறு பாடம் நல்லது.'),
    ('Studies are fair. You do well in subjects you like.', 'கல்வி சுமாராக நன்று. பிடித்த பாடங்களில் சிறப்பீர்கள்.'),
    ('Learning is a strong side of your chart. Higher studies suit you.', 'கற்றல் உங்கள் ஜாதகத்தின் வலுவான பக்கம். உயர்கல்வி ஏற்றது.'),
  ],
  LifeArea.health: [
    ('Give your health more care: sleep, food and rest. See a doctor early if something feels wrong.', 'ஆரோக்கியத்தில் கூடுதல் கவனம்: தூக்கம், உணவு, ஓய்வு. ஏதேனும் குறை இருந்தால் விரைவில் மருத்துவரைப் பாருங்கள்.'),
    ('Health is fair. Regular habits keep you well.', 'ஆரோக்கியம் சுமாராக நன்று. ஒழுங்கான பழக்கங்கள் நலம் தரும்.'),
    ('Health is a good side of your chart. Keep it up with exercise.', 'ஆரோக்கியம் உங்கள் ஜாதகத்தின் நல்ல பக்கம். உடற்பயிற்சியால் தொடருங்கள்.'),
  ],
};

String areaAnswer(LifeArea a, int stars) => _t(_area[a]![stars <= 2 ? 0 : (stars == 3 ? 1 : 2)]);

/// "Next good time: 2027-03 to 2028-01" from a Sinhala period heading.
String nextPeriodAnswer(String heading, {required bool good}) {
  final when = heading.replaceAll(' සිට ', lang == Lang.ta ? ' – ' : ' to ').replaceAll(' දක්වා', '');
  return good
      ? _t(('A good time ahead: $when.', 'வரவிருக்கும் நல்ல காலம்: $when.'))
      : _t(('An important time ahead: $when.', 'வரவிருக்கும் முக்கிய காலம்: $when.'));
}

const Map<Graha, _T2> _period = {
  Graha.ravi: ('Your present life period belongs to the Sun: responsibility, respect and dealing with officials.', 'இப்போது சூரிய காலம்: பொறுப்பு, மதிப்பு, அதிகாரிகளுடன் தொடர்பு.'),
  Graha.chandra: ('Your present life period belongs to the Moon: home, mother, feelings and changes.', 'இப்போது சந்திர காலம்: வீடு, தாய், உணர்வுகள், மாற்றங்கள்.'),
  Graha.kuja: ('Your present life period belongs to Mars: energy and courage. Watch your temper and take care on the road.', 'இப்போது செவ்வாய் காலம்: சக்தி, தைரியம். கோபத்தையும் சாலைப் பயணத்தையும் கவனியுங்கள்.'),
  Graha.budha: ('Your present life period belongs to Mercury: learning, business and talking to people.', 'இப்போது புதன் காலம்: கல்வி, வியாபாரம், பேச்சு.'),
  Graha.guru: ('Your present life period belongs to Jupiter: growth, wisdom, children and help from elders.', 'இப்போது குரு காலம்: வளர்ச்சி, அறிவு, குழந்தைகள், பெரியோர் உதவி.'),
  Graha.shukra: ('Your present life period belongs to Venus: love, comfort and beautiful things. Keep spending in check.', 'இப்போது சுக்கிர காலம்: அன்பு, வசதி, அழகு. செலவைக் கட்டுப்படுத்துங்கள்.'),
  Graha.shani: ('Your present life period belongs to Saturn: hard work and patience. Rewards come slowly but last.', 'இப்போது சனி காலம்: உழைப்பு, பொறுமை. பலன் மெதுவாக வரும், நிலைக்கும்.'),
  Graha.rahu: ('Your present life period belongs to Rahu: sudden changes and new places. Think twice before risks.', 'இப்போது ராகு காலம்: திடீர் மாற்றங்கள், புதிய இடங்கள். ஆபத்துக்கு முன் யோசியுங்கள்.'),
  Graha.ketu: ('Your present life period belongs to Ketu: turning inward and letting go. Good for spiritual things.', 'இப்போது கேது காலம்: உள்நோக்கிய சிந்தனை. ஆன்மீகத்துக்கு நல்லது.'),
};

String periodAnswer(Graha g) => _t(_period[g]!);

const List<_T2> _nature = [
  ('You are quick, brave and like to go first. Slowing down before decisions helps.', 'நீங்கள் வேகமானவர், தைரியசாலி, முன்னணியில் இருக்க விரும்புபவர். முடிவுக்கு முன் நிதானம் உதவும்.'),
  ('You are calm, loyal and like comfort and security. Being open to change helps.', 'நீங்கள் அமைதியானவர், விசுவாசமானவர், பாதுகாப்பை விரும்புபவர். மாற்றத்தை ஏற்பது உதவும்.'),
  ('You are curious, talkative and learn fast. Finishing one thing at a time helps.', 'நீங்கள் ஆர்வமுள்ளவர், பேச்சாற்றல் உள்ளவர், விரைவில் கற்பவர். ஒவ்வொன்றாக முடிப்பது உதவும்.'),
  ('You are caring and close to family. Not taking things to heart helps.', 'நீங்கள் அக்கறையானவர், குடும்பப் பற்றுள்ளவர். எதையும் மனதில் வைக்காமல் இருப்பது உதவும்.'),
  ('You are confident, generous and a natural leader. Listening to others helps.', 'நீங்கள் நம்பிக்கையானவர், தாராளமானவர், தலைமைப் பண்பு உள்ளவர். மற்றவர்களைக் கேட்பது உதவும்.'),
  ('You are careful, tidy and good with details. Worrying less helps.', 'நீங்கள் கவனமானவர், ஒழுங்கானவர், நுணுக்கமானவர். கவலையைக் குறைப்பது உதவும்.'),
  ('You are fair, friendly and like peace. Deciding without delay helps.', 'நீங்கள் நியாயமானவர், நட்பானவர், அமைதியை விரும்புபவர். தாமதமின்றி முடிவெடுப்பது உதவும்.'),
  ('You are deep, determined and keep secrets well. Forgiving easily helps.', 'நீங்கள் ஆழமானவர், உறுதியானவர், ரகசியம் காப்பவர். எளிதில் மன்னிப்பது உதவும்.'),
  ('You are cheerful, honest and love freedom and travel. Keeping promises small helps.', 'நீங்கள் மகிழ்ச்சியானவர், நேர்மையானவர், சுதந்திரமும் பயணமும் விரும்புபவர். சிறிய வாக்குறுதிகள் போதும்.'),
  ('You are hard-working, practical and patient. Making time to rest helps.', 'நீங்கள் உழைப்பாளி, நடைமுறையானவர், பொறுமைசாலி. ஓய்வுக்கு நேரம் ஒதுக்குவது உதவும்.'),
  ('You are independent, full of ideas and like helping people. Sharing your feelings helps.', 'நீங்கள் சுதந்திரமானவர், புதிய யோசனைகள் உள்ளவர், உதவும் மனம் கொண்டவர். உணர்வுகளைப் பகிர்வது உதவும்.'),
  ('You are kind, imaginative and feel for others. Keeping clear limits helps.', 'நீங்கள் கனிவானவர், கற்பனை வளம் உள்ளவர், பிறர் துயர் உணர்பவர். தெளிவான எல்லைகள் உதவும்.'),
];

String natureAnswer(int rashi) => _t(_nature[rashi]);
