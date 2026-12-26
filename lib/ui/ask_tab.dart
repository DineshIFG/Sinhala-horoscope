import 'package:flutter/material.dart';

import '../chat/answers.dart';
import '../chat/answers_l10n.dart';
import '../chat/chat_day.dart';
import '../chat/chat_store.dart';
import '../chat/intents.dart';
import '../i18n/lang.dart';
import '../palapala/palapala.dart';

/// Offline chat: the user asks about one part of their chart and gets a
/// short answer built from [sections].
class AskTab extends StatefulWidget {
  const AskTab({super.key, required this.sections, required this.name, required this.onMore, this.beforeFirstAsk, this.day, this.profileId});

  final List<PalapalaSection> sections;
  final String name;

  /// Opens the full palapala for a group.
  final void Function(PalapalaGroup) onMore;

  /// Runs once before the first answer (the daily free-chart / coin check
  /// when the questions page is opened from home). False = no answer.
  final Future<bool> Function()? beforeFirstAsk;

  /// For questions about today, tomorrow and good days (null: not offered).
  final ChatDay Function()? day;

  /// Saves the conversation for this person (null: not saved).
  final String? profileId;

  @override
  State<AskTab> createState() => _AskTabState();
}

class _AskTabState extends State<AskTab> with AutomaticKeepAliveClientMixin {
  // Keep the conversation when the user hops to another tab and back.
  @override
  bool get wantKeepAlive => true;

  late final List<ChatMessage> _messages = [_welcome];

  ChatMessage get _welcome => ChatMessage(chatWelcomeL.replaceAll('{name}', widget.name.isEmpty ? '' : widget.name).replaceAll(' !', '!'));

  /// The topic answered last, for the "ask next" buttons.
  ChatIntent? _last;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final id = widget.profileId;
    if (id == null) return;
    final old = await ChatStore.load(id);
    // Asked something already while loading: leave the page as it is.
    if (!mounted || old.isEmpty || _messages.length > 1) return;
    setState(() => _messages.addAll(old));
    _toEnd();
  }

  Future<void> _clear() async {
    setState(() {
      _messages
        ..clear()
        ..add(_welcome);
      _last = null;
    });
    if (widget.profileId case final id?) await ChatStore.clear(id);
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) {
          _scroll.animateTo(_scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
        }
      });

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
    final a = answerFor(intent, widget.sections, day: widget.day?.call());
    setState(() {
      _messages
        ..add(ChatMessage(text, fromUser: true))
        ..add(ChatMessage(a.text, more: a.more));
      _last = intent;
    });
    if (widget.profileId case final id?) ChatStore.save(id, _messages.sublist(1));
    _toEnd();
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
    bool offered(ChatIntent i) => i.question.isNotEmpty && (!i.daily || widget.day != null);
    final questions = [
      ...ChatIntent.values.where((i) => i.daily && offered(i)).toList().reversed, // today first
      ...ChatIntent.values.where((i) => !i.daily && offered(i)),
    ];
    final next = _last == null ? const <ChatIntent>[] : _last!.followUps.where(offered).toList();
    return Column(children: [
      Expanded(
        child: ListView.builder(
          controller: _scroll,
          padding: const EdgeInsets.all(12),
          itemCount: _messages.length + 1,
          itemBuilder: (context, n) {
            if (n == _messages.length) {
              if (_messages.length == 1) return const SizedBox.shrink();
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                for (final q in next)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: OutlinedButton(
                      key: ValueKey('next_${q.name}'),
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 38)),
                      onPressed: () => _ask(q.question, q),
                      child: Text(q.question),
                    ),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const Key('chat_clear'),
                    onPressed: _clear,
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: Text(tr('මේ ප්‍රශ්න මකන්න', 'Clear these questions', 'இந்தக் கேள்விகளை அழி')),
                  ),
                ),
              ]);
            }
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
                        label: Text(chatMoreL),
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
                hintText: chatHintL,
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
