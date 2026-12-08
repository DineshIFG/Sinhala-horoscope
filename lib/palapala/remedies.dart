/// Piliyam (remedies) for asuba things: a hard graha period, a weak day, a
/// failed porondam, a ganda moola birth. Simple, traditional customs plus
/// practical care. Sinhala uses Sri Lankan Buddhist customs (pooja, bodhi
/// pooja, pirith, dana, sil); Tamil uses common Hindu temple customs.
///
/// TODO(confirm with an astrologer): these are common customs written in
/// plain words, not a prescription. Gems and costly rituals are left out on
/// purpose: the app should not push people to spend money. Tamil text needs
/// a Tamil speaker's check.
library;

import '../engine/constants.dart';
import '../i18n/lang.dart';

/// (Sinhala, English, Tamil).
typedef L3 = (String, String, String);

String _l(L3 x) => tr(x.$1, x.$2, x.$3);

class Remedy {
  const Remedy({required this.titleL, required this.dayL, required this.stepsL, required this.careL});

  final L3 titleL, dayL, careL;
  final List<L3> stepsL;

  String get title => _l(titleL);

  /// Best day for it.
  String get day => _l(dayL);
  List<String> get steps => [for (final s in stepsL) _l(s)];

  /// Everyday care for the period (what to be careful about).
  String get care => _l(careL);

  /// One line, for notifications.
  String get short => '$day: ${steps.first}';
}

const Map<Graha, Remedy> _graha = {
  Graha.ravi: Remedy(
    titleL: ('රවි (ඉර) සඳහා පිළියම්', 'Remedies for the Sun', 'சூரியனுக்கான பரிகாரம்'),
    dayL: ('ඉරිදා', 'Sunday', 'ஞாயிறு'),
    stepsL: [
      ('උදේ ඉර පායන වෙලාවේ පහනක් දල්වා බුදුන් වඳින්න.', 'Light a lamp at sunrise and pray.', 'சூரிய உதயத்தில் விளக்கேற்றி சூரிய வழிபாடு செய்யுங்கள்.'),
      ('රතු පාට මල් පූජා කරන්න.', 'Offer red flowers.', 'கோயிலில் சிவப்பு மலர்கள் சமர்ப்பியுங்கள்.'),
      ('තාත්තාට හා වැඩිහිටියන්ට ගරු කර, ඔවුන්ට උදව් කරන්න.', 'Respect and help your father and elders.', 'தந்தையையும் பெரியோரையும் மதித்து உதவுங்கள்.'),
    ],
    careL: ('මාන්නය හා රජයේ / නිලධාරීන් සමඟ ගැටුම් වළක්වා ගන්න. ඇස් හා හදවත ගැන සැලකිලිමත් වන්න.',
        'Avoid pride and clashes with officials. Take care of your eyes and heart.',
        'அகந்தையையும் அதிகாரிகளுடன் மோதலையும் தவிருங்கள். கண், இதயம் கவனம்.'),
  ),
  Graha.chandra: Remedy(
    titleL: ('චන්ද්‍ර (හඳ) සඳහා පිළියම්', 'Remedies for the Moon', 'சந்திரனுக்கான பரிகாரம்'),
    dayL: ('සඳුදා / පොහොය', 'Monday / full moon', 'திங்கள் / பௌர்ணமி'),
    stepsL: [
      ('සුදු මල් පූජා කර, පොහොය දිනයක සිල් සමාදන් වන්න.', 'Offer white flowers and keep the precepts on a full moon day.', 'வெள்ளை மலர்களால் அம்மனை வழிபட்டு, பௌர்ணமி விரதம் இருங்கள்.'),
      ('කිරි හෝ කිරිබත් දානයක් දෙන්න.', 'Give milk or milk rice as alms.', 'பால் அல்லது பால் சோறு தானம் செய்யுங்கள்.'),
      ('අම්මාට හා කාන්තාවන්ට ගෞරව කර උදව් කරන්න.', 'Respect and help your mother and women.', 'தாயையும் பெண்களையும் மதித்து உதவுங்கள்.'),
    ],
    careL: ('සිත කලබල වෙන නිසා හොඳට නිදාගන්න. ලොකු තීරණ හදිසියේ ගන්න එපා.',
        'The mind may be unsettled: sleep well and don\'t rush big decisions.',
        'மனம் அலைபாயும்: நன்றாக உறங்குங்கள், பெரிய முடிவுகளை அவசரமாக எடுக்காதீர்கள்.'),
  ),
  Graha.kuja: Remedy(
    titleL: ('කුජ (අඟහරු) සඳහා පිළියම්', 'Remedies for Mars', 'செவ்வாய்க்கான பரிகாரம்'),
    dayL: ('අඟහරුවාදා', 'Tuesday', 'செவ்வாய்'),
    stepsL: [
      ('රතු මල් හා පහනක් කතරගම දෙවියන්ට පූජා කරන්න.', 'Offer red flowers and a lamp to God Kataragama (Murugan).', 'முருகனுக்கு சிவப்பு மலர்களும் விளக்கும் சமர்ப்பியுங்கள்.'),
      ('පුළුවන් නම් ලේ දන් දෙන්න.', 'Donate blood if you can.', 'முடிந்தால் இரத்த தானம் செய்யுங்கள்.'),
      ('ගෙදර අය සමඟ රණ්ඩු නොවී, තරහ පාලනය කරගන්න.', 'Keep your temper and avoid quarrels at home.', 'வீட்டில் சண்டை தவிர்த்து கோபத்தை அடக்குங்கள்.'),
    ],
    careL: ('වාහන පදවන විට, ගිනි, විදුලිය හා තියුණු ආයුධ සමඟ වැඩ කරන විට ප්‍රවේශම් වන්න.',
        'Be careful driving and around fire, electricity and sharp tools.',
        'வாகனம் ஓட்டும்போதும் தீ, மின்சாரம், கூர்மையான கருவிகளிலும் கவனம்.'),
  ),
  Graha.budha: Remedy(
    titleL: ('බුධ සඳහා පිළියම්', 'Remedies for Mercury', 'புதனுக்கான பரிகாரம்'),
    dayL: ('බදාදා', 'Wednesday', 'புதன்'),
    stepsL: [
      ('කොළ පාට මල් පූජා කරන්න.', 'Offer green leaves or flowers.', 'பெருமாளுக்கு துளசி / பச்சை இலைகள் சமர்ப்பியுங்கள்.'),
      ('දුප්පත් ළමයින්ට පොත් පත් හෝ පාසල් උපකරණ දෙන්න.', 'Give books or school things to poor children.', 'ஏழைக் குழந்தைகளுக்குப் புத்தகங்கள், பள்ளிப் பொருட்கள் கொடுங்கள்.'),
      ('මුං ඇට වලින් දානයක් දෙන්න.', 'Give green gram as alms.', 'பாசிப்பயறு தானம் செய்யுங்கள்.'),
    ],
    careL: ('ලියකියවිලි හා ගිවිසුම් හොඳින් කියවා අත්සන් කරන්න. කතාවේදී ප්‍රවේශම් වන්න.',
        'Read papers and contracts well before signing. Watch your words.',
        'ஆவணங்கள், ஒப்பந்தங்களை நன்றாகப் படித்து கையெழுத்திடுங்கள். பேச்சில் கவனம்.'),
  ),
  Graha.guru: Remedy(
    titleL: ('ගුරු සඳහා පිළියම්', 'Remedies for Jupiter', 'குருவுக்கான பரிகாரம்'),
    dayL: ('බ්‍රහස්පතින්දා', 'Thursday', 'வியாழன்'),
    stepsL: [
      ('කහ පාට මල් පූජා කර බෝධි පූජාවක් කරන්න.', 'Offer yellow flowers and do a Bodhi pooja.', 'மஞ்சள் மலர்களால் தட்சிணாமூர்த்தியை வழிபடுங்கள்.'),
      ('භික්ෂූන් වහන්සේලාට හෝ ගුරුවරුන්ට දානයක් / උපකාරයක් කරන්න.', 'Give alms or help to monks or teachers.', 'குருமார்களுக்கும் ஆசிரியர்களுக்கும் உதவுங்கள்.'),
      ('ධර්ම දේශනා අහන්න, පොත් කියවන්න.', 'Listen to sermons and read good books.', 'ஆன்மீக சொற்பொழிவுகள் கேளுங்கள், நல்ல நூல்கள் படியுங்கள்.'),
    ],
    careL: ('ණය දීම හා ගැනීම, ලොකු ආයෝජන ගැන හොඳින් සලකා බලන්න.',
        'Think carefully before lending, borrowing or big investments.',
        'கடன், பெரிய முதலீடுகளில் நன்றாக யோசியுங்கள்.'),
  ),
  Graha.shukra: Remedy(
    titleL: ('සිකුරු සඳහා පිළියම්', 'Remedies for Venus', 'சுக்கிரனுக்கான பரிகாரம்'),
    dayL: ('සිකුරාදා', 'Friday', 'வெள்ளி'),
    stepsL: [
      ('සුදු මල් හා සුවඳ දුම් පත්තිනි දේවියට පූජා කරන්න.', 'Offer white flowers and incense to Goddess Pattini.', 'வெள்ளை மலர்களால் மகாலட்சுமியை வழிபடுங்கள்.'),
      ('කාන්තාවන්ට හා අසරණ පවුල්වලට උදව් කරන්න.', 'Help women and families in need.', 'பெண்களுக்கும் வறிய குடும்பங்களுக்கும் உதவுங்கள்.'),
      ('ගෙදර පිරිසිදුව, ලස්සනට තියාගන්න.', 'Keep your home clean and pleasant.', 'வீட்டைச் சுத்தமாகவும் அழகாகவும் வைத்திருங்கள்.'),
    ],
    careL: ('වියදම් හා විනෝදය සීමා කරන්න. පවුලේ, ආදර සබඳතාවල ප්‍රශ්න ඉවසීමෙන් විසඳාගන්න.',
        'Limit spending and pleasures. Solve family and love problems with patience.',
        'செலவுகளைக் கட்டுப்படுத்துங்கள். குடும்ப, காதல் பிரச்சினைகளைப் பொறுமையாகத் தீர்த்துக்கொள்ளுங்கள்.'),
  ),
  Graha.shani: Remedy(
    titleL: ('ශනි සඳහා පිළියම්', 'Remedies for Saturn', 'சனிக்கான பரிகாரம்'),
    dayL: ('සෙනසුරාදා', 'Saturday', 'சனி'),
    stepsL: [
      ('සෙනසුරාදා තල තෙල් පහනක් (නිල් පාට පොටක් සමඟ) දල්වා බුදුන් වඳින්න.', 'On Saturday light a sesame oil lamp and pray.', 'சனிக்கிழமை நல்லெண்ணெய் (எள்) தீபம் ஏற்றி சனி பகவானை வழிபடுங்கள்.'),
      ('ශනි දෙවියන්ට පින් දී බෝධි පූජාවක් කරන්න.', 'Do a Bodhi pooja and share merit with God Shani.', 'நவக்கிரக சன்னதியில் அர்ச்சனை செய்யுங்கள்; காகத்துக்கு உணவு வையுங்கள்.'),
      ('වැඩිහිටියන්ට, ආබාධිත අයට හා කම්කරුවන්ට දන් දෙන්න, උදව් කරන්න.', 'Give to and help the elderly, the disabled and workers.', 'முதியோர், மாற்றுத்திறனாளிகள், உழைப்பாளிகளுக்கு உதவுங்கள்.'),
    ],
    careL: ('වැඩ ප්‍රමාද වුණත් ඉවසන්න. ණය අඩු කරගන්න. කකුල්, දණහිස් හා පිට කොන්ද ගැන සැලකිලිමත් වන්න.',
        'Be patient with delays. Cut down debt. Look after your legs, knees and back.',
        'தாமதங்களில் பொறுமை. கடனைக் குறையுங்கள். கால், முழங்கால், முதுகு கவனம்.'),
  ),
  Graha.rahu: Remedy(
    titleL: ('රාහු සඳහා පිළියම්', 'Remedies for Rahu', 'ராகுவுக்கான பரிகாரம்'),
    dayL: ('සෙනසුරාදා', 'Saturday', 'செவ்வாய் / ஞாயிறு ராகு காலம்'),
    stepsL: [
      ('පිරිත් සජ්ඣායනා කරන්න, නැත්නම් අහන්න.', 'Chant or listen to pirith.', 'ராகு காலத்தில் துர்க்கை அம்மனுக்கு விளக்கேற்றுங்கள்.'),
      ('නිල් හෝ තද පාට මල් පූජා කර බෝධි පූජාවක් කරන්න.', 'Offer blue or dark flowers and do a Bodhi pooja.', 'நீல மலர்களால் வழிபடுங்கள்.'),
      ('රෝගීන්ට හා අසරණ අයට කෑම, බෙහෙත් දෙන්න.', 'Give food and medicine to the sick and needy.', 'நோயாளிகளுக்கும் ஏழைகளுக்கும் உணவு, மருந்து கொடுங்கள்.'),
    ],
    careL: ('රාහු කාලයේ අලුත් වැඩ පටන් ගන්න එපා. රැවටීම්, අවදානම් ආයෝජන හා නරක ඇසුරෙන් ඈත් වන්න.',
        'Don\'t start new work in Rahu kalam. Stay away from cheats, risky investments and bad company.',
        'ராகு காலத்தில் புதிய வேலை தொடங்காதீர்கள். ஏமாற்று, ஆபத்தான முதலீடு, தீய நட்பு தவிருங்கள்.'),
  ),
  Graha.ketu: Remedy(
    titleL: ('කේතු සඳහා පිළියම්', 'Remedies for Ketu', 'கேதுவுக்கான பரிகாரம்'),
    dayL: ('අඟහරුවාදා', 'Tuesday', 'செவ்வாய்'),
    stepsL: [
      ('ගණ දෙවියන්ට පූජාවක් කර, බාධා දුරු වෙන්න කියා පින් දෙන්න.', 'Make an offering to God Ganesha to clear obstacles.', 'தடைகள் நீங்க விநாயகரை வழிபடுங்கள்.'),
      ('බල්ලන්ට හා අසරණ සතුන්ට කෑම දෙන්න.', 'Feed dogs and stray animals.', 'நாய்களுக்கும் ஆதரவற்ற விலங்குகளுக்கும் உணவளியுங்கள்.'),
      ('භාවනා කරන්න, සිල් සමාදන් වන්න.', 'Meditate and keep the precepts.', 'தியானம் செய்யுங்கள்.'),
    ],
    careL: ('හදිසි තීරණ හා ගමන් වලදී ප්‍රවේශම් වන්න. සිතේ නොසන්සුන්කම භාවනාවෙන් අඩු කරගන්න.',
        'Be careful with sudden decisions and journeys. Calm the mind with meditation.',
        'திடீர் முடிவுகள், பயணங்களில் கவனம். தியானத்தால் மனதை அமைதிப்படுத்துங்கள்.'),
  ),
};

Remedy grahaRemedy(Graha g) => _graha[g]!;

/// Weekday (1 Monday .. 7 Sunday) -> its graha.
const Map<int, Graha> weekdayGraha = {
  1: Graha.chandra,
  2: Graha.kuja,
  3: Graha.budha,
  4: Graha.guru,
  5: Graha.shukra,
  6: Graha.shani,
  7: Graha.ravi,
};

/// For a day with few stars: simple things to do today.
String get weakDayAdvice => tr(
    'අද වැදගත් වැඩ පටන් ගන්න කලින් බුදුන් වැඳ පහනක් දල්වන්න. රාහු කාලයේ අලුත් දේවල් පටන් ගන්න එපා. ඉවසීමෙන් කටයුතු කරන්න.',
    'Light a lamp and pray before starting important work today. Don\'t start new things in Rahu kalam. Be patient.',
    'முக்கிய வேலைக்கு முன் விளக்கேற்றி வழிபடுங்கள். ராகு காலத்தில் புதியவை தொடங்காதீர்கள். பொறுமையாக இருங்கள்.');

const L3 _common = (
  'විවාහයට පෙර දෙදෙනාගේම නමින් බෝධි පූජා 7ක් හා පිරිත් සජ්ඣායනාවක් කිරීම සිරිතයි.',
  'Before the wedding, it is customary to do 7 Bodhi poojas and a pirith chanting in both names.',
  'திருமணத்துக்கு முன் இருவர் பெயரிலும் நவக்கிரக அர்ச்சனை செய்வது வழக்கம்.'
);
const L3 _beforeWedding = ('විවාහයට පෙර', 'Before the wedding', 'திருமணத்துக்கு முன்');

/// Piliyam for a failed porondam. [key] is the porondam's key.
Remedy porondamRemedy(String key) => switch (key) {
      'rajju' => const Remedy(
          titleL: ('රජ්ජු දෝෂයට පිළියම්', 'Remedies for rajju dosha', 'ரஜ்ஜு தோஷ பரிகாரம்'),
          dayL: _beforeWedding,
          stepsL: [
            _common,
            ('පළපුරුදු ජ්‍යොතිෂවේදියෙකු ලවා විවාහ නැකත විශේෂයෙන් හොඳට සාදා ගන්න.', 'Have an experienced astrologer set the wedding time with special care.', 'அனுபவமுள்ள ஜோதிடரிடம் திருமண முகூர்த்தத்தை கவனமாகக் குறிக்கவும்.'),
          ],
          careL: ('රජ්ජු පොරොන්දම බොහෝ දෙනා ඉතා වැදගත් ලෙස සලකයි. තීරණයට පෙර ජ්‍යොතිෂවේදියෙකුට පෙන්වන්න.',
              'Many treat rajju as very important. Show an astrologer before deciding.',
              'ரஜ்ஜு பொருத்தம் மிக முக்கியம் என்று பலர் கருதுவர். முடிவுக்கு முன் ஜோதிடரிடம் காட்டுங்கள்.'),
        ),
      'nadi' => const Remedy(
          titleL: ('නාඩි දෝෂයට පිළියම්', 'Remedies for nadi dosha', 'நாடி தோஷ பரிகாரம்'),
          dayL: _beforeWedding,
          stepsL: [
            ('දෙදෙනාගේම නමින් සෞඛ්‍යය සඳහා බෝධි පූජාවක් හා ගිලන්පස දානයක් දෙන්න.', 'Do a Bodhi pooja for health in both names and give alms.', 'இருவர் ஆரோக்கியத்துக்காக கோயிலில் அர்ச்சனை செய்து தானம் கொடுங்கள்.'),
            ('විවාහයට පෙර දෙදෙනාම වෛද්‍ය පරීක්ෂණයක් (ලේ වර්ගය ඇතුළුව) කරගන්න.', 'Both should have a medical check-up (including blood group) before the wedding.', 'திருமணத்துக்கு முன் இருவரும் மருத்துவப் பரிசோதனை (இரத்த வகை உட்பட) செய்யுங்கள்.'),
          ],
          careL: ('නාඩි පොරොන්දම දරුවන්ගේ හා සෞඛ්‍යයේ පැත්ත පෙන්වයි. ජ්‍යොතිෂවේදියෙකුට පෙන්වන්න.',
              'Nadi is about health and children. Show an astrologer.',
              'நாடி ஆரோக்கியம், குழந்தைப்பேறு பற்றியது. ஜோதிடரிடம் காட்டுங்கள்.'),
        ),
      'papa' => const Remedy(
          titleL: ('පාප සාම්‍යයට පිළියම්', 'Remedies for papa samya', 'பாப சாம்ய பரிகாரம்'),
          dayL: ('කුජ / ශනි දවස', 'Tuesday / Saturday', 'செவ்வாய் / சனி'),
          stepsL: [
            ('අඟහරුවාදා කතරගම දෙවියන්ට, සෙනසුරාදා ශනි දෙවියන්ට පින් දී පහන් පූජා කරන්න.', 'Light lamps for Kataragama on Tuesday and for Shani on Saturday.', 'செவ்வாயன்று முருகனுக்கும் சனியன்று சனி பகவானுக்கும் விளக்கேற்றுங்கள்.'),
            _common,
          ],
          careL: ('පාප ග්‍රහ (කුජ, ශනි, රාහු, කේතු) බලය දෙදෙනාට අසමාන නම් ජ්‍යොතිෂවේදියෙකු සමඟ කතා කරන්න.',
              'If the hard planets weigh differently in the two charts, talk to an astrologer.',
              'இருவரின் பாப கிரக பலம் சமமில்லை என்றால் ஜோதிடரிடம் பேசுங்கள்.'),
        ),
      _ => const Remedy(
          titleL: ('පොරොන්දම් අඩුවට පිළියම්', 'Remedies for weak matching', 'பொருத்தக் குறைவுக்குப் பரிகாரம்'),
          dayL: _beforeWedding,
          stepsL: [
            _common,
            ('දෙපාර්ශවයේම දෙමාපියන්ගේ ආශිර්වාදය ලබාගෙන, හොඳ නැකතක විවාහය කරන්න.', 'Take both families\' blessings and marry at a good time.', 'இரு குடும்பத்தின் ஆசியுடன் நல்ல முகூர்த்தத்தில் திருமணம் செய்யுங்கள்.'),
          ],
          careL: ('පොරොන්දම් අඩු වුණත් එකිනෙකා තේරුම් ගැනීමෙන් හොඳ විවාහයක් ගොඩනගාගන්න පුළුවන්.',
              'Even with fewer matches, understanding each other builds a good marriage.',
              'பொருத்தம் குறைந்தாலும் ஒருவரையொருவர் புரிந்துகொண்டால் நல்ல திருமண வாழ்க்கை அமையும்.'),
        ),
    };

/// Ganda moola (gandanta): birth in the last pada of Aslisa, Jyeshta,
/// Revathi or the first pada of Aswida, Maa, Moola.
bool isGandaMoola(int nakath, int pada) =>
    ({8, 17, 26}.contains(nakath) && pada == 4) || ({0, 9, 18}.contains(nakath) && pada == 1);

const Remedy gandaMoolaRemedy = Remedy(
  titleL: ('ගණ්ඩ මූල (ගණ්ඩාන්ත) උපතට පිළියම්', 'Remedies for a ganda moola birth', 'கண்ட மூல பிறப்புக்குப் பரிகாரம்'),
  dayL: (
    'දරුවා උපන් නැකත නැවත එන දවස (දින 27 කින් පමණ)',
    'When the birth star comes round again (about 27 days later)',
    'குழந்தையின் ஜன்ம நட்சத்திரம் மீண்டும் வரும் நாள் (சுமார் 27 நாட்களில்)'
  ),
  stepsL: [
    ('දරුවාගේ නමින් බෝධි පූජාවක් හා පිරිත් සජ්ඣායනාවක් කරන්න.', 'Do a Bodhi pooja and pirith chanting in the baby\'s name.', 'குழந்தையின் பெயரில் கோயிலில் அர்ச்சனை செய்யுங்கள்.'),
    ('දෙමාපියන් සිල් සමාදන් වී, දානයක් දී දරුවාට පින් දෙන්න.', 'Parents keep the precepts, give alms and share the merit with the baby.', 'பெற்றோர் விரதம் இருந்து தானம் செய்யுங்கள்.'),
    ('අවශ්‍ය නම් පළපුරුදු ජ්‍යොතිෂවේදියෙකු ලවා ගණ්ඩ ශාන්තියක් කරගන්න.', 'If needed, have an astrologer do a ganda shanti.', 'தேவைப்பட்டால் ஜோதிடர் மூலம் நட்சத்திர சாந்தி செய்யுங்கள்.'),
  ],
  careL: (
    'මෙය බය වෙන්න දෙයක් නොවේ. ගොඩක් දරුවන් මේ කාලයේ උපදිනවා. සිරිත් ලෙස පිළියම් කළාම ඇති.',
    'Nothing to fear: many babies are born at this time. The customary remedy is enough.',
    'பயப்பட வேண்டாம்: பல குழந்தைகள் இந்நேரத்தில் பிறக்கின்றனர். வழக்கமான பரிகாரம் போதும்.'
  ),
);
