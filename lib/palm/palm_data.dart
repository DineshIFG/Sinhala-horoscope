/// Palm reading (හස්ත රේඛා): the learn-the-lines guide and the self-check
/// questions with their Sinhala palapala text. All words are in this one
/// file so a palmistry reader can check and change them easily.
///
/// Entertainment and guidance only: no line here may promise or warn about
/// health, length of life, money or marriage (see test/palm_test.dart).
library;

import '../engine/constants.dart';
import '../i18n/lang.dart';

/// What the hand drawing shows for a guide card, a question or an option.
enum PalmFocus { none, all, shape, life, head, heart, fate, mount, fingers, thumb }

/// A simple hand drawing: palm and finger shape, which line variants to
/// draw, and what to highlight. Null line = default shape (fate: not drawn).
class PalmDraw {
  const PalmDraw({
    this.longPalm = false,
    this.longFingers = false,
    this.life,
    this.head,
    this.heart,
    this.fate,
    this.mount,
    this.ringLonger,
    this.thumbFlexible,
    this.focus = PalmFocus.none,
    this.showFate = false,
    this.allMounts = false,
  });

  final bool longPalm, longFingers;

  /// life: wide / close / broken. head: straight / slope / short.
  /// heart: index / between / middle / straight. fate: clear / mid / faint / none.
  final String? life, head, heart, fate;

  /// guru / shani / ravi / budha / shukra / chandra.
  final String? mount;

  /// Null = ring and index fingers about the same.
  final bool? ringLonger;
  final bool? thumbFlexible;
  final PalmFocus focus;

  /// Draw the default fate line when [fate] is null.
  final bool showFate;

  /// Draw every mount (guide card).
  final bool allMounts;
}

class PalmOption {
  const PalmOption(this.id, this.si, this.en, this.ta, {required this.short, required this.full, this.graha, required this.draw});

  final String id;
  final String si, en, ta;

  /// One line, shown free.
  final String short;

  /// A short paragraph, in the full report (coins).
  final String full;

  /// Graha the option is tied to, for the "hand + lagna" cards.
  final Graha? graha;
  final PalmDraw draw;

  String get label => tr(si, en, ta);
}

class PalmQuestion {
  const PalmQuestion(this.id, this.partSi, this.partEn, this.partTa, this.askSi, this.askEn, this.askTa, this.options, {required this.draw});

  final String id;

  /// Name of the part of the hand (heading in the report).
  final String partSi, partEn, partTa;
  final String askSi, askEn, askTa;
  final List<PalmOption> options;

  /// Drawing above the question.
  final PalmDraw draw;

  String get part => tr(partSi, partEn, partTa);
  String get ask => tr(askSi, askEn, askTa);

  PalmOption? option(String? id) {
    for (final o in options) {
      if (o.id == id) return o;
    }
    return null;
  }
}

/// Answer id for "I can't tell": allowed on every question, left out of the result.
const palmUnsure = 'unsure';

String get palmUnsureLabel => tr('හරියටම කියන්න බැහැ', 'Can\'t tell', 'சொல்ல முடியவில்லை');

/// Shown on every palm page.
const palmDisclaimerSi =
    'මේක විනෝදයට සහ හිතන්න අදහසක් ගන්න විතරයි. සෞඛ්‍යය, මුදල්, නීතිය වගේ තීරණ වලට මේක පාවිච්චි කරන්න එපා.';
String get palmDisclaimer => tr(palmDisclaimerSi,
    'For fun and reflection only. Please don\'t use it for health, money or legal decisions.',
    'இது பொழுதுபோக்கு, சிந்தனைக்கு மட்டுமே. உடல்நலம், பணம், சட்ட முடிவுகளுக்குப் பயன்படுத்த வேண்டாம்.');

// ------------------------------------------------------------ guide

class PalmGuideCard {
  const PalmGuideCard(this.titleSi, this.titleEn, this.titleTa, this.body, this.draw, {this.images = const []});
  final String titleSi, titleEn, titleTa;

  /// Sinhala, like the rest of the palapala.
  final String body;
  final PalmDraw draw;

  /// Picture(s) of the line or mount, under assets/palm/. When empty the
  /// page shows the [draw] sketch instead.
  final List<String> images;

  String get title => tr(titleSi, titleEn, titleTa);
}

const palmGuide = [
  PalmGuideCard(
    'අත් රේඛා කියන්නේ මොනවද?', 'What is palm reading?', 'கைரேகை என்றால் என்ன?',
    'අත්ලේ තියෙන ප්‍රධාන ඉරි හතර, ඇඟිලි මුල් වල උස් තැන් (කඳු), ඇඟිලි සහ අතේ හැඩය බලලා කෙනෙක්ගේ ගතිගුණ ගැන කතා කරන පරණ ක්‍රමයක් මේක. '
        'ලංකාවේ මේකට සාමුද්‍රික ශාස්ත්‍රය කියලත් කියනවා. මේකෙන් අනාගතය ඔප්පු වෙන්නේ නැහැ. ඔයා ගැනම හිතන්න හොඳ අදහසක් ගන්න විතරයි.',
    PalmDraw(focus: PalmFocus.all, showFate: true), images: ['assets/art/palm_reading.webp'],
  ),
  PalmGuideCard(
    'කුමන අතද බලන්නේ?', 'Which hand?', 'எந்தக் கை?',
    'සාමාන්‍යයෙන් බලන්නේ ඔයා ලියන අත. ඒකෙන් ඔයා දැන් ගතකරන ජීවිතේ පෙන්නනවා කියලා කියනවා. '
        'අනිත් අතෙන් ඔයා උපතින්ම ගෙනාපු ගතිය පෙන්නනවා කියලා සමහරු කියනවා. හොඳ එළියක් තියෙන තැනක, අත්ල ටිකක් නවලා බැලුවම ඉරි පැහැදිලියි.',
    PalmDraw(),
  ),
  PalmGuideCard(
    'ජීවන රේඛාව', 'Life line', 'ஆயுள் ரேகை',
    'මාපටැඟිල්ල වටේට වට වෙලා මැණික් කටුව දිහාවට යන ඉර. මේකෙන් ඔයාගේ ශක්තිය, උනන්දුව සහ ජීවිතේ ලොකු වෙනස්කම් ගැන කතා කරනවා. '
        'මේකේ දිගෙන් කෙනෙක් කොච්චර කල් ජීවත් වෙනවද කියලා කියන්න බැහැ. ඒක පරණ වැරදි මතයක්.',
    PalmDraw(focus: PalmFocus.life), images: ['assets/palm/life_line.webp'],
  ),
  PalmGuideCard(
    'හිස රේඛාව', 'Head line', 'புத்தி ரேகை',
    'අත්ල මැදින් හරහට යන ඉර. ඔයා හිතන විදිය, ඉගෙන ගන්න විදිය, තීරණ ගන්න විදිය ගැන මේකෙන් කතා කරනවා. කෙළින්ද, පහළට නැවෙනවද, දිගද කොටද කියලා බලනවා.',
    PalmDraw(focus: PalmFocus.head), images: ['assets/palm/head_line.webp'],
  ),
  PalmGuideCard(
    'හදවත් රේඛාව', 'Heart line', 'இருதய ரேகை',
    'ඇඟිලි වලට පහළින්, අත්ලේ උඩින්ම යන ඉර. ආදරය, යාළුකම්, හැඟීම් පෙන්නන විදිය ගැන මේකෙන් කතා කරනවා. මේක ඉවර වෙන තැන (කුමන ඇඟිල්ල යටද) වැදගත්.',
    PalmDraw(focus: PalmFocus.heart), images: ['assets/palm/heart_line.webp'],
  ),
  PalmGuideCard(
    'භාග්‍ය රේඛාව', 'Fate line', 'விதி ரேகை',
    'මැණික් කටුව ළඟ ඉඳන් මැද ඇඟිල්ල දිහාවට උඩට යන ඉර. රැකියාව සහ ජීවිතේ යන පාර ගැන කතා කරනවා. '
        'හැමෝටම මේ ඉර නැහැ. නැති එක සාමාන්‍යයි, ඒකේ කිසි අවුලක් නැහැ.',
    PalmDraw(focus: PalmFocus.fate, showFate: true), images: ['assets/palm/fate_line.webp'],
  ),
  PalmGuideCard(
    'රවි රේඛාව', 'Sun line', 'சூரிய ரேகை',
    'මුදු ඇඟිල්ල දිහාවට උඩට යන කෙටි ඉර. සූර්ය රේඛාව කියලත් කියනවා. හැකියාව, නම්බුව සහ කරන වැඩෙන් ලැබෙන සතුට ගැන මේකෙන් කතා කරනවා. '
        'ගොඩක් අයට මේ ඉර නැහැ, නැත්නම් පොඩි කෑල්ලක් විතරයි. ඒකත් සාමාන්‍යයි.',
    PalmDraw(focus: PalmFocus.fate, showFate: true), images: ['assets/palm/sun_line.webp'],
  ),
  PalmGuideCard(
    'බුධ රේඛාව', 'Mercury line', 'புதன் ரேகை',
    'අත්ලේ පහළ ඉඳන් සුළැඟිල්ල දිහාවට ඇදගෙන යන ඉර. කතා කරන හැටි, ව්‍යාපාර හැකියාව සහ අලුත් අදහස් ගැන මේකෙන් කතා කරනවා. '
        'හැමෝටම මේ ඉර පේන්නේ නැහැ. නැති එක සාමාන්‍යයි.',
    PalmDraw(focus: PalmFocus.fate, showFate: true), images: ['assets/palm/mercury_line.webp'],
  ),
  PalmGuideCard(
    'විවාහ රේඛා', 'Marriage lines', 'திருமண ரேகை',
    'සුළැඟිල්ල යට, අත්ලේ පැත්තේ හරහට තියෙන පොඩි ඉරි එකක් හෝ කිහිපයක්. ආදරය සහ ළඟම සම්බන්ධකම් ගැන මේවායෙන් කතා කරනවා. '
        'ඉරි ගාණෙන් විවාහ ගාණ කියන්න බැහැ. ඔයාගේ හිතේ තියෙන බැඳීම් ගැන හිතන්න අදහසක් විතරයි.',
    PalmDraw(focus: PalmFocus.heart), images: ['assets/palm/marriage_lines.webp'],
  ),
  PalmGuideCard(
    'අත්ලේ කඳු', 'Mounts of the palm', 'கை மேடுகள்',
    'ඇඟිලි මුල් වල සහ මාපටැඟිල්ල මුලේ තියෙන මස් උස් තැන් වලට කඳු කියනවා. හැම එකකටම ග්‍රහයෙක්ගේ නමක් තියෙනවා: '
        'දබර ඇඟිල්ල යට ගුරු, මැද ඇඟිල්ල යට ශනි, මුදු ඇඟිල්ල යට රවි, සුළැඟිල්ල යට බුධ, මාපටැඟිල්ල මුල සිකුරු, සුළැඟිල්ල පැත්තේ පහළ චන්ද්‍ර. '
        'ඒ නිසා අත් රේඛා ඔයාගේ හඳහනත් එක්ක සසඳන්න ලේසියි.',
    PalmDraw(focus: PalmFocus.mount, allMounts: true), images: ['assets/palm/mount_jupiter.webp', 'assets/palm/mount_venus.webp'],
  ),
  PalmGuideCard(
    'ඇඟිලි සහ මාපටැඟිල්ල', 'Fingers and thumb', 'விரல்கள், கட்டைவிரல்',
    'දබර ඇඟිල්ලයි මුදු ඇඟිල්ලයි දෙකෙන් දිග කොයි එකද, මාපටැඟිල්ල පිටිපස්සට නැවෙනවද කියලා බලලා ගතිය ගැන කතා කරනවා. '
        'ඇඟිලි දෙක පේළියට තියලා, ඇඟිලි මුලේ ඉඳන් කෙළවරට මනින්න.',
    PalmDraw(focus: PalmFocus.fingers, ringLonger: true),
    images: ['assets/palm/opt_fingers_ring.webp', 'assets/palm/opt_thumb_flexible.webp'],
  ),
  PalmGuideCard(
    'අතේ හැඩය', 'Hand shape', 'கையின் வடிவம்',
    'අත්ල හතරැස්ද දිගද, ඇඟිලි කොටද දිගද බලලා අත් වර්ග හතරකට බෙදනවා: පොළොව, වාතය, ගින්න, ජලය. '
        'අත්ලේ පළල සහ උස (මැණික් කටුවේ ඉඳන් ඇඟිලි මුලට) සමාන නම් හතරැස්, උස වැඩි නම් දිග අත්ලක්.',
    PalmDraw(focus: PalmFocus.shape, longPalm: true, longFingers: true),
    images: [
      'assets/palm/opt_shape_earth.webp',
      'assets/palm/opt_shape_air.webp',
      'assets/palm/opt_shape_fire.webp',
      'assets/palm/opt_shape_water.webp',
    ],
  ),
];

// ------------------------------------------------------------ questions

const palmQuestions = [
  PalmQuestion(
    'shape', 'අතේ හැඩය', 'Hand shape', 'கையின் வடிவம்',
    'ඔයාගේ අත්ල සහ ඇඟිලි කොහොමද?', 'What are your palm and fingers like?', 'உங்கள் உள்ளங்கை, விரல்கள் எப்படி?',
    draw: PalmDraw(focus: PalmFocus.shape),
    [
      PalmOption('earth', 'හතරැස් අත්ල, කොට ඇඟිලි', 'Square palm, short fingers', 'சதுர உள்ளங்கை, குட்டை விரல்கள்',
          graha: Graha.shani,
          draw: PalmDraw(focus: PalmFocus.shape),
          short: 'පොළොව අත: වැඩ කරන, විශ්වාස කරන්න පුළුවන් කෙනෙක්.',
          full: 'පොළොව අත තියෙන අය සාමාන්‍යයෙන් ප්‍රායෝගිකයි, අතින් වැඩ කරන්න කැමතියි, දුන්න වචනය රකිනවා. '
              'අලුත් දේවල් වලට යන්නේ ටිකක් පරිස්සමෙන්. ඒක ඔයාගේ ශක්තියක්. ඉඳලා හිටලා අලුත් අදහසකට ඉඩ දුන්නොත් තවත් හොඳයි.'),
      PalmOption('air', 'හතරැස් අත්ල, දිග ඇඟිලි', 'Square palm, long fingers', 'சதுர உள்ளங்கை, நீண்ட விரல்கள்',
          graha: Graha.budha,
          draw: PalmDraw(focus: PalmFocus.shape, longFingers: true),
          short: 'වාතය අත: කතාවට, අදහස් වලට දක්ෂ කෙනෙක්.',
          full: 'වාතය අත තියෙන අය කුතුහලයෙන් පිරිලා, කතා කරන්න, ලියන්න, ඉගෙන ගන්න කැමතියි. හිතට අදහස් ගොඩක් එනවා. '
              'ඒවා එකින් එක ඉවර කරන පුරුද්දක් හදාගත්තොත් ගොඩක් දුර යන්න පුළුවන්.'),
      PalmOption('fire', 'දිග අත්ල, කොට ඇඟිලි', 'Long palm, short fingers', 'நீண்ட உள்ளங்கை, குட்டை விரல்கள்',
          graha: Graha.kuja,
          draw: PalmDraw(focus: PalmFocus.shape, longPalm: true),
          short: 'ගින්න අත: උනන්දුව සහ ධෛර්යය වැඩි කෙනෙක්.',
          full: 'ගින්න අත තියෙන අය ඉක්මනින් තීරණ ගන්නවා, ඉස්සරහට ඇවිත් වැඩ භාර ගන්නවා, අනිත් අයටත් උනන්දුව දෙනවා. '
              'ටිකක් ඉවසීම පුරුදු කළොත් පටන් ගන්න දේවල් ලස්සනට ඉවර කරන්න පුළුවන්.'),
      PalmOption('water', 'දිග අත්ල, දිග ඇඟිලි', 'Long palm, long fingers', 'நீண்ட உள்ளங்கை, நீண்ட விரல்கள்',
          graha: Graha.chandra,
          draw: PalmDraw(focus: PalmFocus.shape, longPalm: true, longFingers: true),
          short: 'ජලය අත: අනිත් අයගේ හිත තේරුම් ගන්න, කලාවට ලැදි කෙනෙක්.',
          full: 'ජලය අත තියෙන අය අනිත් අයගේ හිත ඉක්මනින් තේරුම් ගන්නවා, කලාවට, සංගීතයට ලැදියි, කරුණාවන්තයි. '
              'මහන්සි දැනෙන වෙලාවට ටිකක් තනියම ඉඳලා විවේක ගන්න එක ඔයාට හොඳයි.'),
    ],
  ),
  PalmQuestion(
    'life', 'ජීවන රේඛාව', 'Life line', 'ஆயுள் ரேகை',
    'ජීවන රේඛාව (මාපටැඟිල්ල වටේ ඉර) කොහොමද?', 'How does your life line (around the thumb) run?', 'ஆயுள் ரேகை (கட்டைவிரலைச் சுற்றி) எப்படி?',
    draw: PalmDraw(focus: PalmFocus.life),
    [
      PalmOption('wide', 'ලොකු වටයක් ගහලා යනවා', 'A wide curve', 'பெரிய வளைவு',
          graha: Graha.ravi,
          draw: PalmDraw(focus: PalmFocus.life, life: 'wide'),
          short: 'ශක්තිය සහ ජීවිතේ විඳින්න කැමැත්ත වැඩියි.',
          full: 'ජීවන රේඛාව අත්ල මැදට ලොකු වටයක් ගහලා යනවා නම්, ඔයාට වැඩ කරන්න ශක්තිය සහ ජීවිතේ විඳින්න කැමැත්ත වැඩියි කියලා කියනවා. '
              'යාළුවෝ, ගමන්, අලුත් අත්දැකීම් ඔයාට ලොකු සතුටක්.'),
      PalmOption('close', 'මාපටැඟිල්ලට ළඟින් යනවා', 'Close to the thumb', 'கட்டைவிரலுக்கு அருகில்',
          graha: Graha.shani,
          draw: PalmDraw(focus: PalmFocus.life, life: 'close'),
          short: 'හිතලා බලලා පියවර තියන කෙනෙක්.',
          full: 'රේඛාව මාපටැඟිල්ලට ළඟින් යනවා නම්, ඔයා හිතලා බලලා පියවර තියන, තමන්ගේ ශක්තිය පරිස්සමෙන් පාවිච්චි කරන කෙනෙක් කියලා කියනවා. '
              'හොඳ නින්දක්, හොඳ පුරුදු ඔයාව තවත් ශක්තිමත් කරනවා.'),
      PalmOption('broken', 'කැඩිලා, නැත්නම් දෙකට බෙදිලා', 'Broken or doubled', 'உடைந்த அல்லது இரட்டை',
          graha: Graha.rahu,
          draw: PalmDraw(focus: PalmFocus.life, life: 'broken'),
          short: 'ජීවිතේ වෙනස්කම් වලට හැඩගැහෙන කෙනෙක්.',
          full: 'රේඛාවේ කැඩීමක් හෝ දෙවෙනි ඉරක් තියෙනවා නම්, ජීවිතේ පාර වෙනස් වෙන අවස්ථා (ගෙදර, රැකියාව, රට) එන්න පුළුවන් කියලා කියනවා. '
              'ඒ හැම වෙනසකින්ම ඔයා අලුත් දෙයක් ඉගෙන ගන්නවා, ඒ නිසා ඔයා අනිත් අයට වඩා ඉක්මනින් හැඩගැහෙනවා.'),
    ],
  ),
  PalmQuestion(
    'head', 'හිස රේඛාව', 'Head line', 'புத்தி ரேகை',
    'හිස රේඛාව (අත්ල මැදින් හරහට යන ඉර) කොහොමද?', 'How does your head line (across the middle) run?', 'புத்தி ரேகை (நடுவில் குறுக்கே) எப்படி?',
    draw: PalmDraw(focus: PalmFocus.head),
    [
      PalmOption('straight', 'කෙළින්, දිගට', 'Straight and long', 'நேராக, நீளமாக',
          graha: Graha.budha,
          draw: PalmDraw(focus: PalmFocus.head, head: 'straight'),
          short: 'පැහැදිලිව, කරුණු එකින් එක බලලා හිතන කෙනෙක්.',
          full: 'හිස රේඛාව කෙළින් දිගට යනවා නම්, ඔයා කරුණු එකින් එක බලලා, සැලැස්මක් එක්ක වැඩ කරන කෙනෙක් කියලා කියනවා. '
              'ගණන්, තාක්ෂණය, ව්‍යාපාර වගේ දේවල් වලට මේ ගතිය ගොඩක් උදව් වෙනවා.'),
      PalmOption('slope', 'පහළට නැවිලා යනවා', 'Curves downward', 'கீழ்நோக்கி வளைகிறது',
          graha: Graha.chandra,
          draw: PalmDraw(focus: PalmFocus.head, head: 'slope'),
          short: 'නිර්මාණශීලී, අලුත් අදහස් ගොඩක් එන කෙනෙක්.',
          full: 'රේඛාව අත්ලේ පහළට නැවිලා යනවා නම්, ඔයාට පරිකල්පනය වැඩියි, කලාව, ලිවීම, අලුත් අදහස් වලට ලැදියි කියලා කියනවා. '
              'හිතට එන අදහස් ලියලා තියාගන්න පුරුද්දක් ඔයාට ගොඩක් වටිනවා.'),
      PalmOption('short', 'කොටයි', 'Short', 'குட்டை',
          graha: Graha.kuja,
          draw: PalmDraw(focus: PalmFocus.head, head: 'short'),
          short: 'ඉක්මනින් වැඩේට බහින කෙනෙක්.',
          full: 'හිස රේඛාව කොට නම්, ඔයා දිගට හිත හිත ඉන්නේ නැතුව ඉක්මනින් වැඩේට බහින කෙනෙක් කියලා කියනවා. '
              'ලොකු තීරණ වලදී විතරක් ටිකක් වෙලා අරන් හිතන එක හොඳයි.'),
    ],
  ),
  PalmQuestion(
    'heart', 'හදවත් රේඛාව', 'Heart line', 'இருதய ரேகை',
    'හදවත් රේඛාව (උඩින්ම යන ඉර) ඉවර වෙන්නේ කොහෙද?', 'Where does your heart line (the top line) end?', 'இருதய ரேகை (மேல் ரேகை) எங்கே முடிகிறது?',
    draw: PalmDraw(focus: PalmFocus.heart),
    [
      PalmOption('index', 'දබර ඇඟිල්ල යට, උඩට නැවිලා', 'Under the index finger, curving up', 'ஆள்காட்டி விரலின் கீழ், மேலே வளைந்து',
          graha: Graha.guru,
          draw: PalmDraw(focus: PalmFocus.heart, heart: 'index'),
          short: 'ආදරයේදී අවංක, හොඳ බලාපොරොත්තු තියෙන කෙනෙක්.',
          full: 'හදවත් රේඛාව දබර ඇඟිල්ල දිහාවට උඩට නැවිලා ඉවර වෙනවා නම්, ඔයා ආදරයේදී අවංකයි, '
              'හොඳ බලාපොරොත්තු එක්ක සම්බන්ධතා ගොඩනඟනවා, අනිත් අයට උදව් කරන්න කැමතියි කියලා කියනවා.'),
      PalmOption('between', 'දබර සහ මැද ඇඟිලි අතරට', 'Between index and middle fingers', 'ஆள்காட்டி, நடு விரல்களுக்கு இடையில்',
          graha: Graha.shukra,
          draw: PalmDraw(focus: PalmFocus.heart, heart: 'between'),
          short: 'හිතත් බුද්ධියත් දෙකම සමබරව පාවිච්චි කරන කෙනෙක්.',
          full: 'රේඛාව දබර සහ මැද ඇඟිලි අතරට ඉවර වෙනවා නම්, ඔයා ආදරයේදී හිතත් බුද්ධියත් දෙකම පාවිච්චි කරනවා, '
              'යාළුකම් වලට ලොකු වටිනාකමක් දෙනවා කියලා කියනවා.'),
      PalmOption('middle', 'මැද ඇඟිල්ල යට', 'Under the middle finger', 'நடு விரலின் கீழ்',
          graha: Graha.shani,
          draw: PalmDraw(focus: PalmFocus.heart, heart: 'middle'),
          short: 'හැඟීම් ඇතුළේ තියාගෙන, වැඩෙන් ආදරේ පෙන්නන කෙනෙක්.',
          full: 'රේඛාව මැද ඇඟිල්ල යටට ඉවර වෙනවා නම්, ඔයා හැඟීම් ඉක්මනින් එළියට පෙන්නන්නේ නැහැ, '
              'ඒත් ආදරේ කරන අයට වැඩෙන් උදව් කරනවා කියලා කියනවා. කැමති අයට ඒක වචනෙකින් කිව්වත් ඔවුන්ට ලොකු සතුටක්.'),
      PalmOption('straight', 'කෙළින් අත්ල හරහා', 'Straight across the palm', 'உள்ளங்கை முழுவதும் நேராக',
          graha: Graha.chandra,
          draw: PalmDraw(focus: PalmFocus.heart, heart: 'straight'),
          short: 'සන්සුන්ව, හිතලා ආදරේ කරන කෙනෙක්.',
          full: 'හදවත් රේඛාව කෙළින් දිගට යනවා නම්, ඔයා ආදරයේදීත් හිතලා, සන්සුන්ව වැඩ කරනවා, '
              'අනිත් අයගේ අදහස් හොඳින් තේරුම් ගන්නවා කියලා කියනවා.'),
    ],
  ),
  PalmQuestion(
    'fate', 'භාග්‍ය රේඛාව', 'Fate line', 'விதி ரேகை',
    'භාග්‍ය රේඛාව (මැද ඇඟිල්ල දිහාවට උඩට යන ඉර) කොහොමද?', 'What is your fate line (up towards the middle finger) like?', 'விதி ரேகை (நடு விரலை நோக்கி) எப்படி?',
    draw: PalmDraw(focus: PalmFocus.fate, showFate: true),
    [
      PalmOption('clear', 'පැහැදිලියි, පහළ ඉඳන් උඩටම', 'Clear, from bottom to top', 'தெளிவாக, கீழிருந்து மேல் வரை',
          graha: Graha.shani,
          draw: PalmDraw(focus: PalmFocus.fate, fate: 'clear'),
          short: 'ඉලක්කයක් එක්ක යන කෙනෙක්.',
          full: 'භාග්‍ය රේඛාව පැහැදිලිව පහළ ඉඳන් උඩටම යනවා නම්, ඔයා පොඩි කාලේ ඉඳන්ම ඉලක්කයක් එක්ක යන, '
              'රැකියාවේ ස්ථිර පාරක් හදාගන්න කෙනෙක් කියලා කියනවා.'),
      PalmOption('mid', 'අත්ල මැද ඉඳන් පටන් ගන්නවා', 'Starts in the middle of the palm', 'உள்ளங்கை நடுவில் தொடங்குகிறது',
          graha: Graha.guru,
          draw: PalmDraw(focus: PalmFocus.fate, fate: 'mid'),
          short: 'ටිකක් කාලයක් ගිහින් තමන්ගේ පාර හොයාගන්න කෙනෙක්.',
          full: 'රේඛාව අත්ල මැද ඉඳන් පටන් ගන්නවා නම්, ඔයාට ඇත්තටම ගැළපෙන වැඩේ හොයාගන්නේ ටිකක් කාලයක් ගියාමයි, '
              'ඒත් ඊට පස්සේ හොඳින් ඉස්සරහට යනවා කියලා කියනවා.'),
      PalmOption('faint', 'සිහින්, නැත්නම් කැඩි කැඩී', 'Faint or broken', 'மெல்லிய அல்லது உடைந்த',
          graha: Graha.budha,
          draw: PalmDraw(focus: PalmFocus.fate, fate: 'faint'),
          short: 'වැඩ කිහිපයක් අත්හදා බලන, නිදහසට කැමති කෙනෙක්.',
          full: 'රේඛාව සිහින් හෝ කැඩි කැඩී නම්, ඔයා එකම පාරේ හිර වෙන්නේ නැතුව වැඩ කිහිපයක් අත්හදා බලන කෙනෙක් කියලා කියනවා. '
              'ඒ අත්දැකීම් ඔයාට පස්සේ ලොකු වාසියක් වෙනවා.'),
      PalmOption('none', 'පේන්නේ නැහැ', 'I can\'t see one', 'தெரியவில்லை',
          graha: Graha.ravi,
          draw: PalmDraw(focus: PalmFocus.fate, fate: 'none'),
          short: 'තමන්ගේම පාර තමන්ම හදාගන්න කෙනෙක්.',
          full: 'භාග්‍ය රේඛාව නැති අය ගොඩක් ඉන්නවා, ඒක සාමාන්‍යයි. ඒ අය කාගෙවත් සැලැස්මකට නෙවෙයි, '
              'තමන්ගේම කැමැත්තට පාර හදාගන්නවා කියලා කියනවා.'),
    ],
  ),
  PalmQuestion(
    'mount', 'අත්ලේ කඳු', 'Mounts', 'மேடுகள்',
    'අත්ලේ වැඩියෙන්ම මහතට, උස්ව පේන්නේ කොතනද?', 'Which part of your palm is the most raised?', 'உள்ளங்கையில் எந்த இடம் அதிகம் உயர்ந்துள்ளது?',
    draw: PalmDraw(focus: PalmFocus.mount, allMounts: true),
    [
      PalmOption('guru', 'දබර ඇඟිල්ල මුල', 'Below the index finger', 'ஆள்காட்டி விரலின் கீழ்',
          graha: Graha.guru,
          draw: PalmDraw(focus: PalmFocus.mount, mount: 'guru'),
          short: 'ගුරු කන්ද: නායකත්වයට, උගන්වන්න කැමති කෙනෙක්.',
          full: 'ගුරු කන්ද උස් නම්, ඔයාට අනිත් අයට මඟ පෙන්නන්න, උගන්වන්න, කණ්ඩායමක් ඉස්සරහට ගෙනියන්න කැමැත්තක් තියෙනවා කියලා කියනවා. '
              'ලොකු හීන දකින්න ඔයා බය නැහැ.'),
      PalmOption('shani', 'මැද ඇඟිල්ල මුල', 'Below the middle finger', 'நடு விரலின் கீழ்',
          graha: Graha.shani,
          draw: PalmDraw(focus: PalmFocus.mount, mount: 'shani'),
          short: 'ශනි කන්ද: වගකීම් ගන්න, ගැඹුරින් හිතන කෙනෙක්.',
          full: 'ශනි කන්ද උස් නම්, ඔයා වගකීම් බාර ගන්න, ගැඹුරින් හිතන, කාලයත් එක්ක ඉවසලා වැඩ කරන කෙනෙක් කියලා කියනවා. '
              'ඔයාගේ උපදෙස් අනිත් අයට ගොඩක් වටිනවා.'),
      PalmOption('ravi', 'මුදු ඇඟිල්ල මුල', 'Below the ring finger', 'மோதிர விரலின் கீழ்',
          graha: Graha.ravi,
          draw: PalmDraw(focus: PalmFocus.mount, mount: 'ravi'),
          short: 'රවි කන්ද: කලාවට, අනිත් අය ඉස්සරහ දිලිසෙන්න කැමති කෙනෙක්.',
          full: 'රවි කන්ද උස් නම්, ඔයාට කලාව, ලස්සන දේවල් සහ අනිත් අය ඉස්සරහ තමන්ගේ හැකියාව පෙන්නන්න කැමැත්තක් තියෙනවා කියලා කියනවා. '
              'ඔයාගේ සතුට අනිත් අයටත් බෝ වෙනවා.'),
      PalmOption('budha', 'සුළැඟිල්ල මුල', 'Below the little finger', 'சுண்டு விரலின் கீழ்',
          graha: Graha.budha,
          draw: PalmDraw(focus: PalmFocus.mount, mount: 'budha'),
          short: 'බුධ කන්ද: කතාවට, ගනුදෙනුවට දක්ෂ කෙනෙක්.',
          full: 'බුධ කන්ද උස් නම්, ඔයා කතාවට, ලිවීමට, ගනුදෙනු කරන්න දක්ෂයි, ඉක්මනින් අලුත් දේ ඉගෙන ගන්නවා කියලා කියනවා.'),
      PalmOption('shukra', 'මාපටැඟිල්ල මුල', 'Base of the thumb', 'கட்டைவிரலின் அடி',
          graha: Graha.shukra,
          draw: PalmDraw(focus: PalmFocus.mount, mount: 'shukra'),
          short: 'සිකුරු කන්ද: ආදරණීය, ජීවිතේ විඳින කෙනෙක්.',
          full: 'සිකුරු කන්ද උස් නම්, ඔයා ආදරණීයයි, යාළුවන්ට, පවුලට කැමතියි, සංගීතය, කෑම, ලස්සන දේවල් විඳින්න දන්නවා කියලා කියනවා.'),
      PalmOption('chandra', 'සුළැඟිල්ල පැත්තේ, පහළ', 'Lower palm, little-finger side', 'சுண்டு விரல் பக்கம், கீழே',
          graha: Graha.chandra,
          draw: PalmDraw(focus: PalmFocus.mount, mount: 'chandra'),
          short: 'චන්ද්‍ර කන්ද: පරිකල්පනය, ගමන් වලට ලැදි කෙනෙක්.',
          full: 'චන්ද්‍ර කන්ද උස් නම්, ඔයාට පරිකල්පනය වැඩියි, කතා, හීන, ගමන් වලට ලැදියි, අනිත් අයගේ හිත ඉක්මනින් දැනෙනවා කියලා කියනවා.'),
    ],
  ),
  PalmQuestion(
    'fingers', 'ඇඟිලි', 'Fingers', 'விரல்கள்',
    'දබර ඇඟිල්ල සහ මුදු ඇඟිල්ල, දිග කොයි එකද?', 'Index or ring finger: which is longer?', 'ஆள்காட்டி அல்லது மோதிர விரல்: எது நீளம்?',
    draw: PalmDraw(focus: PalmFocus.fingers),
    [
      PalmOption('ring', 'මුදු ඇඟිල්ල දිගයි', 'Ring finger is longer', 'மோதிர விரல் நீளம்',
          graha: Graha.ravi,
          draw: PalmDraw(focus: PalmFocus.fingers, ringLonger: true),
          short: 'අලුත් දේ කරන්න බය නැති කෙනෙක්.',
          full: 'මුදු ඇඟිල්ල දිග නම්, ඔයා අලුත් දේවල් අත්හදා බලන්න, අවස්ථාවක් ගන්න බය නැති කෙනෙක් කියලා කියනවා. '
              'ඒ එක්කම ටිකක් සැලසුම් කළොත් ඔයාගේ උත්සාහය වැඩිපුර සාර්ථක වෙනවා.'),
      PalmOption('index', 'දබර ඇඟිල්ල දිගයි', 'Index finger is longer', 'ஆள்காட்டி விரல் நீளம்',
          graha: Graha.guru,
          draw: PalmDraw(focus: PalmFocus.fingers, ringLonger: false),
          short: 'තමන් ගැන විශ්වාසය තියෙන කෙනෙක්.',
          full: 'දබර ඇඟිල්ල දිග නම්, ඔයාට තමන් ගැන විශ්වාසයක් තියෙනවා, තීරණ ගන්නවා, කණ්ඩායමක ඉස්සරහට එන්න කැමතියි කියලා කියනවා.'),
      PalmOption('equal', 'දෙකම සමානයි', 'About the same', 'இரண்டும் சமம்',
          graha: Graha.budha,
          draw: PalmDraw(focus: PalmFocus.fingers),
          short: 'සමබර, සාමකාමී කෙනෙක්.',
          full: 'ඇඟිලි දෙක සමාන නම්, ඔයා සමබරයි, රණ්ඩු වලට වඩා සාමයට කැමතියි, දෙපැත්තම අහලා තීරණ ගන්නවා කියලා කියනවා.'),
    ],
  ),
  PalmQuestion(
    'thumb', 'මාපටැඟිල්ල', 'Thumb', 'கட்டைவிரல்',
    'මාපටැඟිල්ල පිටිපස්සට නැවෙනවද?', 'Does your thumb bend back?', 'கட்டைவிரல் பின்னால் வளைகிறதா?',
    draw: PalmDraw(focus: PalmFocus.thumb),
    [
      PalmOption('flexible', 'ලේසියෙන් නැවෙනවා', 'Bends back easily', 'எளிதில் வளைகிறது',
          graha: Graha.shukra,
          draw: PalmDraw(focus: PalmFocus.thumb, thumbFlexible: true),
          short: 'ලිහිල්, අලුත් තත්ත්ව වලට ඉක්මනින් හැඩගැහෙන කෙනෙක්.',
          full: 'මාපටැඟිල්ල ලේසියෙන් පිටිපස්සට නැවෙනවා නම්, ඔයා ලිහිල්, දීලා කරලා යන, අලුත් තත්ත්ව වලට ඉක්මනින් හැඩගැහෙන කෙනෙක් කියලා කියනවා.'),
      PalmOption('stiff', 'තදයි, එච්චර නැවෙන්නේ නැහැ', 'Firm, hardly bends', 'உறுதியானது, அதிகம் வளையாது',
          graha: Graha.shani,
          draw: PalmDraw(focus: PalmFocus.thumb, thumbFlexible: false),
          short: 'අදිටන් ගත්තොත් අත්හරින්නේ නැති කෙනෙක්.',
          full: 'මාපටැඟිල්ල තද නම්, ඔයා අදිටනක් ගත්තොත් ඒක ඉවර කරනකම් අත්හරින්නේ නැහැ, විශ්වාස කරන්න පුළුවන් කෙනෙක් කියලා කියනවා.'),
    ],
  ),
];

/// Answers that have a picture, as 'question_option'. The file is
/// assets/palm/opt_<question>_<option>.webp. Others show the drawn sketch.
const palmOptionPictures = {
  'shape_earth', 'shape_air', 'shape_fire', 'shape_water',
  'life_wide', 'life_close', 'life_broken',
  'head_straight', 'head_slope', 'head_short',
  'heart_index', 'heart_between', 'heart_middle', 'heart_straight',
  'fate_clear', 'fate_mid', 'fate_faint', 'fate_none',
  'mount_guru', 'mount_shani', 'mount_ravi', 'mount_budha', 'mount_shukra', 'mount_chandra',
  'fingers_ring', 'fingers_index', 'fingers_equal',
  'thumb_flexible', 'thumb_stiff',
};

/// Picture for an answer, or null when there is none.
String? palmOptionImage(String questionId, String optionId) {
  final k = '${questionId}_$optionId';
  return palmOptionPictures.contains(k) ? 'assets/palm/opt_$k.webp' : null;
}

PalmQuestion? palmQuestion(String id) {
  for (final q in palmQuestions) {
    if (q.id == id) return q;
  }
  return null;
}
