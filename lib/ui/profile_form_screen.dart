import 'package:flutter/material.dart';

import '../data/places.dart';
import '../data/profile.dart';
import '../data/profile_store.dart';
import '../data/relation.dart';
import '../i18n/lang.dart';

/// Add or edit a person's birth details.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key, this.initial, this.initialRelation});

  final Profile? initial;

  /// Pre-selected "who is this" for a new chart (me, family ...).
  final Relation? initialRelation;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _name = TextEditingController();
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  Gender _gender = Gender.male;
  Relation? _relation;
  bool _notify = true;
  DateTime? _date;
  TimeOfDay? _time;
  bool _timeUnknown = false;
  bool _manual = false;
  Place? _place;
  String _tz = 'Asia/Colombo';
  String? _error;
  List<Place> _places = sriLankaPlaces;

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  void initState() {
    super.initState();
    loadPlaces().then((p) {
      if (mounted) setState(() => _places = p);
    });
    _relation = widget.initialRelation;
    final p = widget.initial;
    if (p != null) {
      _name.text = p.name;
      _gender = p.gender;
      _relation = p.relation;
      _notify = p.notify;
      _date = DateTime(p.year, p.month, p.day);
      _timeUnknown = !p.timeKnown;
      if (p.timeKnown) _time = TimeOfDay(hour: p.hour!, minute: p.minute!);
      _place = Place(p.placeName, '', p.lat, p.lon, p.timeZone);
      _lat.text = '${p.lat}';
      _lon.text = '${p.lon}';
      _tz = p.timeZone;
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: tr('උපන් දිනය', 'Birth date', 'பிறந்த தேதி'),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 6, minute: 0),
      helpText: tr('උපන් වෙලාව', 'Birth time', 'பிறந்த நேரம்'),
    );
    if (t != null) setState(() => _time = t);
  }

  void _save() {
    setState(() => _error = null);
    if (_name.text.trim().isEmpty) return setState(() => _error = tr('නම දාන්න.', 'Enter a name.', 'பெயரை உள்ளிடவும்.'));
    if (_date == null) return setState(() => _error = tr('උපන් දිනය තෝරන්න.', 'Pick the birth date.', 'பிறந்த தேதியைத் தேர்ந்தெடுக்கவும்.'));
    if (!_timeUnknown && _time == null) {
      return setState(() => _error = tr('උපන් වෙලාව තෝරන්න, නැත්නම් "උපන් වෙලාව දන්නේ නැහැ" තෝරන්න.', 'Pick the birth time, or choose "Birth time not known".', 'பிறந்த நேரத்தைத் தேர்ந்தெடுக்கவும், அல்லது "பிறந்த நேரம் தெரியாது" என்பதைத் தேர்ந்தெடுக்கவும்.'));
    }
    double lat, lon;
    String placeName, tzName;
    if (_manual) {
      final la = double.tryParse(_lat.text.trim());
      final lo = double.tryParse(_lon.text.trim());
      if (la == null || lo == null || la.abs() > 90 || lo.abs() > 180) {
        return setState(() => _error = tr('Latitude / longitude නිවැරදිව දමන්න (උදා: 6.93, 79.85).', 'Enter a valid latitude / longitude (e.g. 6.93, 79.85).', 'சரியான அட்சரேகை / தீர்க்கரேகை உள்ளிடவும் (எ.கா: 6.93, 79.85).'));
      }
      lat = la;
      lon = lo;
      placeName = '${la.toStringAsFixed(3)}, ${lo.toStringAsFixed(3)}';
      tzName = _tz;
    } else {
      if (_place == null) return setState(() => _error = tr('උපන් ගම / නගරය තෝරන්න.', 'Pick the birth place.', 'பிறந்த இடத்தைத் தேர்ந்தெடுக்கவும்.'));
      lat = _place!.lat;
      lon = _place!.lon;
      placeName = _place!.label;
      tzName = _place!.timeZone;
    }
    Navigator.of(context).pop(Profile(
      id: widget.initial?.id ?? newProfileId(),
      name: _name.text.trim(),
      gender: _gender,
      year: _date!.year,
      month: _date!.month,
      day: _date!.day,
      hour: _timeUnknown ? null : _time!.hour,
      minute: _timeUnknown ? null : _time!.minute,
      placeName: placeName,
      lat: lat,
      lon: lon,
      timeZone: tzName,
      createdAt: widget.initial?.createdAt ?? DateTime.now(),
      relation: _relation,
      notify: _notify,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? tr('අලුත් හඳහනක්', 'New chart', 'புதிய ஜாதகம்') : tr('හඳහන වෙනස් කරන්න', 'Edit chart', 'ஜாதகத்தைத் திருத்து'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Label(tr('නම', 'Name', 'பெயர்')),
          TextField(
            key: const Key('name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(hintText: tr('උදා: නිමල් පෙරේරා', 'e.g. Nimal Perera', 'எ.கா: நிமல் பெரேரா'), prefixIcon: const Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 16),
          _Label(tr('ගැහැණු / පිරිමි (පොරොන්දම් බලන්න ඕනේ)', 'Female / male (for matching)', 'பெண் / ஆண் (பொருத்தத்திற்கு)')),
          SegmentedButton<Gender>(
            segments: [
              ButtonSegment(value: Gender.male, label: Text(tr('පිරිමි', 'Male', 'ஆண்')), icon: const Icon(Icons.male)),
              ButtonSegment(value: Gender.female, label: Text(tr('ගැහැණු', 'Female', 'பெண்')), icon: const Icon(Icons.female)),
            ],
            selected: {_gender},
            onSelectionChanged: (s) => setState(() => _gender = s.first),
          ),
          const SizedBox(height: 16),
          _Label(tr('මේ කවුද?', 'Who is this?', 'இவர் யார்?')),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final r in Relation.values)
              ChoiceChip(
                key: Key('rel-${r.name}'),
                label: Text(r.loc),
                selected: _relation == r,
                onSelected: (on) => setState(() => _relation = on ? r : null),
              ),
          ]),
          SwitchListTile(
            key: const Key('notify'),
            contentPadding: EdgeInsets.zero,
            value: _notify,
            onChanged: (v) => setState(() => _notify = v),
            title: Text(tr('හැමදාම උදේ මෙයාගේ අද දවස ගැන පණිවිඩයක් (notification)', 'Daily morning forecast notification', 'தினமும் காலை பலன் அறிவிப்பு')),
          ),
          const SizedBox(height: 16),
          _Label(tr('උපන් දිනය සහ වෙලාව', 'Birth date and time', 'பிறந்த தேதி மற்றும் நேரம்')),
          Row(children: [
            Expanded(
              child: _PickTile(
                key: const Key('date'),
                icon: Icons.calendar_month_outlined,
                text: _date == null ? tr('දිනය', 'Date', 'தேதி') : '${_date!.year}-${_two(_date!.month)}-${_two(_date!.day)}',
                onTap: _pickDate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PickTile(
                key: const Key('time'),
                icon: Icons.schedule,
                text: _timeUnknown
                    ? tr('දන්නේ නැහැ', 'Unknown', 'தெரியாது')
                    : (_time == null ? tr('වෙලාව', 'Time', 'நேரம்') : '${_two(_time!.hour)}:${_two(_time!.minute)}'),
                onTap: _timeUnknown ? null : _pickTime,
              ),
            ),
          ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _timeUnknown,
            onChanged: (v) => setState(() => _timeUnknown = v),
            title: Text(tr('උපන් වෙලාව දන්නේ නැහැ', 'Birth time not known', 'பிறந்த நேரம் தெரியாது')),
            subtitle: Text(tr('එතකොට ලග්නය බලන්න බැහැ. හඳ තිබුණු රාශිය අනුව විතරක් පෙන්වනවා.', 'No lagna then; shown from the Moon sign only', 'லக்னம் காட்டப்படாது; சந்திர ஜாதகம் மட்டும்')),
          ),
          const SizedBox(height: 8),
          _Label(tr('උපන් ගම / නගරය', 'Birth place', 'பிறந்த இடம்')),
          if (!_manual)
            Autocomplete<Place>(
              key: ValueKey(_places.length),
              initialValue: TextEditingValue(text: _place?.label ?? ''),
              displayStringForOption: (p) => p.label,
              optionsBuilder: (v) => _places.where((p) => p.matches(v.text)).take(40),
              onSelected: (p) => setState(() => _place = p),
              optionsViewBuilder: (context, onSelected, options) => Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(14),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280, maxWidth: 520),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      children: [
                        for (final p in options)
                          ListTile(
                            dense: true,
                            leading: Icon(p.country == 'LK' ? Icons.place_outlined : Icons.public,
                                color: scheme.primary),
                            title: Text(p.label),
                            subtitle: Text(p.timeZone),
                            onTap: () => onSelected(p),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextField(
                key: const Key('place'),
                controller: ctrl,
                focusNode: focus,
                decoration: InputDecoration(
                  hintText: tr('නගරය හොයන්න: Kandy / මහනුවර / Dubai', 'Search a city: Kandy / Colombo / Dubai', 'நகரத்தைத் தேடு: Kandy / Jaffna / Dubai'),
                  prefixIcon: const Icon(Icons.search),
                ),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _manual,
            onChanged: (v) => setState(() => _manual = v),
            title: Text(tr('ලැයිස්තුවේ නැති තැනක්', 'A place not in the list', 'பட்டியலில் இல்லாத இடம்')),
            subtitle: Text(tr('Latitude / longitude අතින් දමන්න', 'Enter latitude / longitude by hand', 'அட்சரேகை / தீர்க்கரேகையைக் கையால் உள்ளிடவும்')),
          ),
          if (_manual) ...[
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _lat,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(labelText: 'Latitude', hintText: '6.93'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _lon,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(labelText: 'Longitude', hintText: '79.85'),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: otherTimeZones.contains(_tz) ? _tz : 'Asia/Colombo',
              decoration: const InputDecoration(labelText: 'Time zone'),
              items: [for (final z in otherTimeZones) DropdownMenuItem(value: z, child: Text(z))],
              onChanged: (v) => setState(() => _tz = v ?? _tz),
            ),
          ],
          const SizedBox(height: 20),
          if (_error != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_error!, style: TextStyle(color: scheme.onErrorContainer)),
            ),
          FilledButton.icon(
            key: const Key('calculate'),
            onPressed: _save,
            icon: const Icon(Icons.auto_awesome),
            label: Text(tr('Save කරලා හඳහන බලන්න', 'Save and see the chart', 'சேமித்து ஜாதகத்தைப் பார்')),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, left: 4),
        child: Text(text,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                )),
      );
}

class _PickTile extends StatelessWidget {
  const _PickTile({super.key, required this.icon, required this.text, this.onTap});
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: onTap == null ? scheme.surfaceContainerHighest : Theme.of(context).inputDecorationTheme.fillColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: Row(children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ]),
        ),
      ),
    );
  }
}
