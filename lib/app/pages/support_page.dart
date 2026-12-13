import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../theme.dart';
import '../../widgets/common.dart';
import '../data.dart';
import '../push.dart';
import '../session.dart';
import '../support.dart';
import '../ui.dart';

String get _email =>
    FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase() ?? '';

/// Help: a bot answers the usual questions; for anything else the customer
/// talks to someone at the shop, and the chat goes on in "Your chats".
class SupportPage extends StatefulWidget {
  const SupportPage(
      {super.key, required this.shop, this.order, this.inTab = false});
  final String shop;

  /// Shown as the Help tab: no back button.
  final bool inTab;

  /// The order the customer needs help with, if any.
  final AppOrder? order;

  @override
  State<SupportPage> createState() => _SupportPageState();
}

class _SupportPageState extends State<SupportPage> {
  late final _me = Api.customer(_email);
  late final _shop = Api.shop(widget.shop);
  late final _tickets = SupportApi.tickets(widget.shop, _email);
  final _text = TextEditingController();
  final _scroll = ScrollController();
  final List<ChatMessage> _chat = [];
  bool _offerAgent = false;
  bool _opening = false;

  @override
  void initState() {
    super.initState();
    final o = widget.order;
    _chat.add(ChatMessage(
        o == null
            ? 'Hi! I can answer the usual questions. Pick one below or type yours.'
            : 'Hi! Need help with order #${o.ref}? Pick a question below or type yours.',
        'bot'));
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _ask(String q, List<Faq> faqs, {Faq? faq}) {
    final text = q.trim();
    if (text.isEmpty) return;
    final hit = faq ?? answerFor(text, faqs);
    setState(() {
      _chat.add(ChatMessage(text, 'customer'));
      _chat.add(ChatMessage(
          hit?.answer ??
              "Sorry, I don't have an answer for that. Someone from the shop can help: tap Talk to an agent.",
          'bot'));
      _offerAgent = true;
    });
    _text.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  Future<void> _agent(Customer? me) async {
    if (me == null) return;
    setState(() => _opening = true);
    try {
      final asked = [
        for (final m in _chat)
          if (m.mine) m
      ];
      final id = await SupportApi.open(
        shop: widget.shop,
        me: me,
        subject: asked.isEmpty
            ? (widget.order == null ? 'Help' : 'Order #${widget.order!.ref}')
            : asked.last.text,
        history: _chat.skip(1).toList(),
        order: widget.order,
      );
      if (!mounted) return;
      setState(() {
        _chat.removeRange(1, _chat.length);
        _offerAgent = false;
      });
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ChatPage(shop: widget.shop, id: id, me: me)));
    } catch (e) {
      if (mounted) toast(context, Session.message(e));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Customer?>(
        stream: _me,
        builder: (context, meSnap) => StreamBuilder<AppShop?>(
          stream: _shop,
          builder: (context, shopSnap) {
            final faqs = faqsFor(shopSnap.data);
            final me = meSnap.data;
            return Scaffold(
              appBar: AppBar(
                automaticallyImplyLeading: false,
                leading: widget.inTab ? null : const BackBtn(),
                title: const Text('Help'),
              ),
              body: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  StreamBuilder<List<Ticket>>(
                    stream: _tickets,
                    builder: (context, t) {
                      final list = t.data ?? const <Ticket>[];
                      if (list.isEmpty || me == null) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Label('Your chats'),
                            for (final k in list.take(5))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: _TicketTile(
                                  k,
                                  onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(
                                          builder: (_) => ChatPage(
                                              shop: widget.shop,
                                              id: k.id,
                                              me: me))),
                                ),
                              ),
                          ]);
                    },
                  ),
                  const Label('Ask us'),
                  for (final m in _chat) _Bubble(m),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    for (final f in faqs)
                      ActionChip(
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: AppColors.line),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        label: Text(f.question,
                            style:
                                txt(13, w: FontWeight.w600, c: AppColors.ink)),
                        onPressed: () => _ask(f.question, faqs, faq: f),
                      ),
                  ]),
                  const SizedBox(height: 10),
                  if (_offerAgent || _chat.length == 1)
                    PrimaryButton(
                      _opening ? 'Connecting…' : 'Talk to an agent',
                      icon: PhosphorIconsBold.headset,
                      onTap: _opening || me == null ? null : () => _agent(me),
                    ),
                ],
              ),
              bottomNavigationBar: _Composer(
                controller: _text,
                hint: 'Type your question',
                onSend: () => _ask(_text.text, faqs),
              ),
            );
          },
        ),
      );
}

/// One chat with the shop, live.
class ChatPage extends StatefulWidget {
  const ChatPage(
      {super.key, required this.shop, required this.id, required this.me});
  final String shop;
  final String id;
  final Customer me;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final _ticket = SupportApi.ticket(widget.shop, widget.id);
  late final _messages = SupportApi.messages(widget.shop, widget.id);
  final _text = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    Push.openChat = widget.id;
  }

  @override
  void dispose() {
    if (Push.openChat == widget.id) Push.openChat = null;
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final t = _text.text.trim();
    if (t.isEmpty) return;
    setState(() => _sending = true);
    _text.clear();
    try {
      await SupportApi.send(widget.shop, widget.id, widget.me, t);
    } catch (e) {
      if (mounted) {
        _text.text = t;
        toast(context, Session.message(e));
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder<Ticket?>(
        stream: _ticket,
        builder: (context, tSnap) {
          final t = tSnap.data;
          if (t != null && t.unread > 0) {
            SupportApi.seen(widget.shop, widget.id);
          }
          return Scaffold(
            appBar: AppBar(
              leading: const BackBtn(),
              title: Text(t == null || t.orderRef.isEmpty
                  ? 'Chat with shop'
                  : 'Order #${t.orderRef}'),
            ),
            body: StreamBuilder<List<ChatMessage>>(
              stream: _messages,
              builder: (context, snap) {
                final list = snap.data;
                if (snap.hasError) return Center(child: LoadError(snap.error));
                if (list == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                return ListView(
                  reverse: true,
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  children: [
                    if (t != null && !t.open)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                            'The shop marked this solved. Send a message to open it again.',
                            textAlign: TextAlign.center,
                            style: txt(12, c: AppColors.body)),
                      ),
                    if (list.isNotEmpty &&
                        list.last.mine &&
                        (t?.lastFrom ?? '') == 'customer')
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                            'We will reply here soon. You can leave this page.',
                            textAlign: TextAlign.center,
                            style: txt(12, c: AppColors.body)),
                      ),
                    for (final m in list.reversed) _Bubble(m),
                  ],
                );
              },
            ),
            bottomNavigationBar: _Composer(
              controller: _text,
              hint: 'Message',
              busy: _sending,
              onSend: _send,
            ),
          );
        },
      );
}

class _TicketTile extends StatelessWidget {
  const _TicketTile(this.t, {required this.onTap});
  final Ticket t;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Panel(
        onTap: onTap,
        child: Row(children: [
          IconTile(PhosphorIconsFill.chatsCircle,
              color: t.open ? AppColors.primary : AppColors.faint, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t.subject.isEmpty ? 'Chat' : t.subject,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(14, w: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('${t.lastFrom == 'shop' ? 'Shop: ' : ''}${t.lastText}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: txt(12.5, c: AppColors.body)),
            ]),
          ),
          if (t.unread > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  color: AppColors.red,
                  borderRadius: BorderRadius.circular(20)),
              child: Text('${t.unread}',
                  style: txt(11, w: FontWeight.w800, c: Colors.white)),
            )
          else if (!t.open)
            Text('Solved',
                style: txt(11.5, w: FontWeight.w700, c: AppColors.green)),
        ]),
      );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.m);
  final ChatMessage m;

  @override
  Widget build(BuildContext context) {
    final mine = m.mine;
    final bot = m.from == 'bot';
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.fromLTRB(12, 9, 12, 9),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 4),
            bottomRight: Radius.circular(mine ? 4 : 16),
          ),
          border: mine ? null : Border.all(color: AppColors.line),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (!mine)
            Text(bot ? 'Assistant' : (m.name.isEmpty ? 'Shop' : m.name),
                style: txt(11,
                    w: FontWeight.w800,
                    c: bot ? AppColors.purple : AppColors.green)),
          Text(m.text,
              style: txt(14, c: mine ? Colors.white : AppColors.ink, h: 1.35)),
          if (m.at != null)
            Text(timeLabel(m.at!),
                style: txt(10, c: mine ? Colors.white70 : AppColors.faint)),
        ]),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.hint,
    required this.onSend,
    this.busy = false,
  });
  final TextEditingController controller;
  final String hint;
  final VoidCallback onSend;
  final bool busy;

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: EdgeInsets.fromLTRB(
            12, 8, 8, 8 + MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration:
                    InputDecoration(hintText: hint, border: InputBorder.none),
                onSubmitted: (_) => onSend(),
              ),
            ),
            IconButton.filled(
              onPressed: busy ? null : onSend,
              icon: const Icon(PhosphorIconsFill.paperPlaneRight),
            ),
          ]),
        ),
      );
}
