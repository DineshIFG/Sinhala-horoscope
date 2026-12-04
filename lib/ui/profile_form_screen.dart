import 'package:flutter/material.dart';

import '../data/places.dart';
import '../data/profile.dart';
import '../data/profile_store.dart';

/// Add or edit a person's birth details.
class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key, this.initial});

  final Profile? initial;

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _name = TextEditingController();
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  Gender _gender = Gender.male;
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
    final p = widget.initial;
    if (p != null) {
      _name.text = p.name;
      _gender = p.gender;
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
      helpText: 'උපන් දිනය',
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 6, minute: 0),
      helpText: 'උපන් වේලාව',
    );
    if (t != null) setState(() => _time = t);
  }

  void _save() {
    setState(() => _error = null);
    if (_name.text.trim().isEmpty) return setState(() => _error = 'නම දමන්න.');
    if (_date == null) return setState(() => _error = 'උපන් දිනය තෝරන්න.');
    if (!_timeUnknown && _time == null) {
      return setState(() => _error = 'උපන් වේලාව තෝරන්න, නැත්නම් "වේලාව දන්නේ නැත" තෝරන්න.');
    }
    double lat, lon;
    String placeName, tzName;
    if (_manual) {
      final la = double.tryParse(_lat.text.trim());
      final lo = double.tryParse(_lon.text.trim());
      if (la == null || lo == null || la.abs() > 90 || lo.abs() > 180) {
        return setState(() => _error = 'Latitude / longitude නිවැරදිව දමන්න (උදා: 6.93, 79.85).');
      }
      lat = la;
      lon = lo;
      placeName = '${la.toStringAsFixed(3)}, ${lo.toStringAsFixed(3)}';
      tzName = _tz;
    } else {
      if (_place == null) return setState(() => _error = 'උපන් ස්ථානය තෝරන්න.');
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
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(widget.initial == null ? 'අලුත් හඳහනක්' : 'හඳහන වෙනස් කරන්න')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          _Label('නම'),
          TextField(
            key: const Key('name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'උදා: නිමල් පෙරේරා', prefixIcon: Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 16),
          _Label('ස්ත්‍රී / පුරුෂ (පොරොන්දම් සඳහා)'),
          SegmentedButton<Gender>(
            segments: const [
              ButtonSegment(value: Gender.male, label: Text('පුරුෂ'), icon: Icon(Icons.male)),
              ButtonSegment(value: Gender.female, label: Text('ස්ත්‍රී'), icon: Icon(Icons.female)),
            ],
            selected: {_gender},
            onSelectionChanged: (s) => setState(() => _gender = s.first),
          ),
          const SizedBox(height: 16),
          _Label('උපන් දිනය සහ වේලාව'),
          Row(children: [
            Expanded(
              child: _PickTile(
                key: const Key('date'),
                icon: Icons.calendar_month_outlined,
                text: _date == null ? 'දිනය' : '${_date!.year}-${_two(_date!.month)}-${_two(_date!.day)}',
                onTap: _pickDate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _PickTile(
                key: const Key('time'),
                icon: Icons.schedule,
                text: _timeUnknown
                    ? 'නොදනී'
                    : (_time == null ? 'වේලාව' : '${_two(_time!.hour)}:${_two(_time!.minute)}'),
                onTap: _timeUnknown ? null : _pickTime,
              ),
            ),
          ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _timeUnknown,
            onChanged: (v) => setState(() => _timeUnknown = v),
            title: const Text('උපන් වේලාව දන්නේ නැත'),
            subtitle: const Text('ලග්නය නොපෙන්වයි; චන්ද්‍ර කේන්දරය පමණි'),
          ),
          const SizedBox(height: 8),
          _Label('උපන් ස්ථානය'),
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
                decoration: const InputDecoration(
                  hintText: 'නගරය හොයන්න: Kandy / මහනුවර / Dubai',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _manual,
            onChanged: (v) => setState(() => _manual = v),
            title: const Text('ලැයිස්තුවේ නැති ස්ථානයක්'),
            subtitle: const Text('Latitude / longitude අතින් දමන්න'),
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
            label: const Text('සුරකින්න සහ හඳහන බලන්න'),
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
