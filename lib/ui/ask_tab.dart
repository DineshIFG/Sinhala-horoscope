import 'package:flutter/material.dart';

import '../chat/answers.dart';
import '../chat/answers_si.dart';
import '../chat/intents.dart';
import '../palapala/palapala.dart';

class _Message {
  const _Message(this.text, {this.fromUser = false, this.more});
  final String text;
  final bool fromUser;
  final PalapalaGroup? more;
}

/// Offline chat: the user asks about one part of their chart and gets a
/// short answer built from [sections].
class AskTab extends StatefulWidget {
  const AskTab({super.key, required this.sections, required this.name, required this.onMore, this.beforeFirstAsk});

  final List<PalapalaSection> sections;
  final String name;

  /// Opens the full palapala for a group.
  final void Function(PalapalaGroup) onMore;

  /// Runs once before the first answer (the daily free-chart / coin check
  /// when the questions page is opened from home). False = no answer.
  final Future<bool> Function()? beforeFirstAsk;

  @override
  State<AskTab> createState() => _AskTabState();
}

class _AskTabState extends State<AskTab> with AutomaticKeepAliveClientMixin {
  // Keep the conversation when the user hops to another tab and back.
  @override
  bool get wantKeepAlive => true;

  late final List<_Message> _messages = [
    _Message(chatWelcome.replaceAll('{name}', widget.name.isEmpty ? '' : widget.name).replaceAll(' !', '!')),
  ];
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _allowed = false;

  Future<void> _ask(String text, ChatIntent? intent) async {
    if (!_allowed && widget.beforeFirstAsk != null) {
      if (!await widget.beforeFirstAsk!() || !mounted) return;
    }
    _allowed = true;
    final a = answerFor(intent, widget.sections);
    setState(() {
      _messages
        ..add(_Message(text, fromUser: true))
        ..add(_Message(a.text, more: a.more));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    _ask(text, detectIntent(text));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final scheme = Theme.of(context).colorScheme;
    final questions = [for (final i in ChatIntent.values) if (i.question.isNotEmpty) i];
    return Column(children: [
      Expanded(
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(12),
          itemCount: _messages.length,
          itemBuilder: (context, n) {
            final m = _messages[n];
            return Align(
              alignment: m.fromUser ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                key: const ValueKey('bubble'),
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  color: m.fromUser ? scheme.primaryContainer : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(14),
                    topRight: const Radius.circular(14),
                    bottomLeft: Radius.circular(m.fromUser ? 14 : 4),
                    bottomRight: Radius.circular(m.fromUser ? 4 : 14),
                  ),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.text, style: const TextStyle(height: 1.5)),
                  if (m.more != null)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton.icon(
                        onPressed: () => widget.onMore(m.more!),
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text(chatMore),
                      ),
                    ),
                ]),
              ),
            );
          },
        ),
      ),
      SizedBox(
        height: 44,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final q in questions)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ActionChip(
                  label: Text(q.question),
                  onPressed: () => _ask(q.question, q),
                ),
              ),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 6, 10),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _input,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: chatHint,
                isDense: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
              ),
            ),
          ),
          IconButton(
            key: const Key('ask-send'),
            onPressed: _send,
            icon: Icon(Icons.send_rounded, color: scheme.primary),
          ),
        ]),
      ),
    ]);
  }
}
