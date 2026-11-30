import 'package:material_ui/material_ui.dart';

import '../data/places.dart';
import '../engine/ephemeris.dart';
import '../engine/horoscope.dart';
import 'result_screen.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});

  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  final _name = TextEditingController();
  final _lat = TextEditingController();
  final _lon = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  bool _timeUnknown = false;
  bool _otherPlace = false;
  Place? _place;
  String _tz = 'Asia/Colombo';
  String? _error;

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  void initState() {
    super.initState();
    // Optional prefill from the URL (web), e.g.
    // ?name=Nimal&d=1990-05-15&t=10:30&p=Colombo  (t=x for unknown time)
    final q = Uri.base.queryParameters;
    final d = DateTime.tryParse(q['d'] ?? '');
    if (d == null) return;
    _date = d;
    _name.text = q['name'] ?? '';
    final t = q['t'] ?? '';
    if (t == 'x') {
      _timeUnknown = true;
    } else {
      final parts = t.split(':');
      if (parts.length == 2) {
        _time = TimeOfDay(
            hour: int.tryParse(parts[0]) ?? 0, minute: int.tryParse(parts[1]) ?? 0);
      }
    }
    final p = (q['p'] ?? '').toLowerCase();
    for (final pl in sriLankaPlaces) {
      if (pl.name.toLowerCase() == p) _place = pl;
    }
    if (_place != null && (_time != null || _timeUnknown)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _calculate());
    }
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime(1995, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      helpText: 'උපන් දිනය',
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

  void _calculate() {
    setState(() => _error = null);
    if (_date == null) return setState(() => _error = 'උපන් දිනය තෝරන්න.');
    if (!_timeUnknown && _time == null) {
      return setState(() => _error = 'උපන් වේලාව තෝරන්න, නැත්නම් "වේලාව දන්නේ නැත" තෝරන්න.');
    }
    double lat, lon;
    String placeName, tzName;
    if (_otherPlace) {
      final la = double.tryParse(_lat.text.trim());
      final lo = double.tryParse(_lon.text.trim());
      if (la == null || lo == null || la.abs() > 90 || lo.abs() > 180) {
        return setState(() => _error = 'Latitude / longitude නිවැරදිව දමන්න (උදා: 6.93, 79.85).');
      }
      lat = la;
      lon = lo;
      placeName = '$la, $lo';
      tzName = _tz;
    } else {
      if (_place == null) return setState(() => _error = 'උපන් ස්ථානය තෝරන්න.');
      lat = _place!.lat;
      lon = _place!.lon;
      placeName = _place!.label;
      tzName = _place!.timeZone;
    }
    final t = _timeUnknown ? const TimeOfDay(hour: 12, minute: 0) : _time!;
    final input = BirthInput(
      name: _name.text.trim(),
      year: _date!.year,
      month: _date!.month,
      day: _date!.day,
      hour: t.hour,
      minute: t.minute,
      lat: lat,
      lon: lon,
      placeName: placeName,
      timeZone: tzName,
      timeKnown: !_timeUnknown,
    );
    try {
      final h = calculateHoroscope(input, SwephEphemeris());
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultScreen(horoscope: h)),
      );
    } catch (e) {
      setState(() => _error = 'ගණනය කිරීමේ දෝෂයක්: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('හඳහන')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('උපන් විස්තර ඇතුළත් කරන්න', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          TextField(
            controller: _name,
            decoration: const InputDecoration(
              labelText: 'නම (අවශ්‍ය නම්)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('date'),
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today),
            label: Text(_date == null
                ? 'උපන් දිනය තෝරන්න'
                : 'උපන් දිනය: ${_date!.year}-${_two(_date!.month)}-${_two(_date!.day)}'),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('time'),
            onPressed: _timeUnknown ? null : _pickTime,
            icon: const Icon(Icons.access_time),
            label: Text(_time == null
                ? 'උපන් වේලාව තෝරන්න'
                : 'උපන් වේලාව: ${_two(_time!.hour)}:${_two(_time!.minute)}'),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _timeUnknown,
            onChanged: (v) => setState(() => _timeUnknown = v ?? false),
            title: const Text('උපන් වේලාව දන්නේ නැත'),
            subtitle: const Text('ලග්නය නොපෙන්වයි; චන්ද්‍ර කේන්දරය පමණි'),
          ),
          const SizedBox(height: 8),
          if (!_otherPlace)
            Autocomplete<Place>(
              initialValue: TextEditingValue(text: _place?.label ?? ''),
              displayStringForOption: (p) => p.label,
              optionsBuilder: (v) {
                final q = v.text.toLowerCase().trim();
                if (q.isEmpty) return sriLankaPlaces;
                return sriLankaPlaces.where((p) =>
                    p.name.toLowerCase().contains(q) || p.si.contains(q));
              },
              onSelected: (p) => setState(() => _place = p),
              fieldViewBuilder: (context, ctrl, focus, onSubmit) => TextField(
                key: const Key('place'),
                controller: ctrl,
                focusNode: focus,
                decoration: const InputDecoration(
                  labelText: 'උපන් ස්ථානය (නගරය)',
                  hintText: 'උදා: Kandy / මහනුවර',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _otherPlace,
            onChanged: (v) => setState(() => _otherPlace = v),
            title: const Text('ලැයිස්තුවේ නැති ස්ථානයක් / විදේශයක්'),
          ),
          if (_otherPlace) ...[
            Row(children: [
              Expanded(
                child: TextField(
                  controller: _lat,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(
                      labelText: 'Latitude', hintText: '6.93', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _lon,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(
                      labelText: 'Longitude', hintText: '79.85', border: OutlineInputBorder()),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _tz,
              decoration: const InputDecoration(
                  labelText: 'Time zone', border: OutlineInputBorder()),
              items: [
                for (final z in otherTimeZones)
                  DropdownMenuItem(value: z, child: Text(z)),
              ],
              onChanged: (v) => setState(() => _tz = v ?? _tz),
            ),
          ],
          const SizedBox(height: 16),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ),
          FilledButton(
            key: const Key('calculate'),
            onPressed: _calculate,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('හඳහන ගණනය කරන්න'),
            ),
          ),
        ],
      ),
    );
  }
}
