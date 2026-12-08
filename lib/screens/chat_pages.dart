import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/chat.dart';
import '../data/price_format.dart';
import '../data/shop_store.dart';
import '../theme/app_theme.dart';
import '../widgets/offline_widgets.dart';
import '../widgets/skeleton.dart';
import 'shop_item_page.dart';
import '../l10n/app_text.dart';

/// Opens the shop item a chat message asks about. Null leaves cards
/// untappable.
typedef ChatItemOpener = void Function(
  BuildContext context,
  ChatThread thread,
  ChatItem item,
);

/// Finds the item in [store] and opens its page, or says it is gone.
ChatItemOpener chatItemOpenerFor(ShopStore store) => (context, thread, item) {
  final shop = store.shops.where((s) => s.id == thread.shopId).firstOrNull;
  final product = shop?.products
      .where((p) => p.id == item.productId)
      .firstOrNull;
  if (shop == null || product == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: AppText('This item is no longer listed.')),
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ShopItemPage(shop: shop, product: product),
    ),
  );
};

/// The item a buyer is asking about, from a shop listing.
ChatItem chatItemFor(ShopProduct product) {
  final cover = product.imageUrl.trim();
  return ChatItem(
    productId: product.id,
    name: product.name,
    price: product.price,
    imageUrl: cover.startsWith('https://') ? cover : '',
  );
}

/// Asks the buyer for their name the first time, then opens their chat with
/// the shop. Shows a message instead when chat cannot be started.
Future<void> openChatWithShop(
  BuildContext context, {
  required String shopId,
  required String shopName,
  ChatItem? item,
  ChatItemOpener? openItem,
  ChatService? service,
}) async {
  final chat = service ?? ChatService.shared;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  var name = await chat.savedBuyerName();
  if (name == null) {
    if (!context.mounted) return;
    name = await showDialog<String>(
      context: context,
      builder: (_) => const _BuyerNameDialog(),
    );
    if (name == null || name.trim().isEmpty) return;
    await chat.saveBuyerName(name);
  }
  try {
    final thread = await chat.startChat(
      shopId: shopId,
      shopName: shopName,
      buyerName: name,
      productName: item?.name ?? '',
    );
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => ChatPage(
          service: chat,
          thread: thread,
          asSeller: false,
          attachedItem: item,
          openItem: openItem,
        ),
      ),
    );
  } on ChatException catch (error) {
    messenger.showSnackBar(SnackBar(content: Text(error.message)));
  } catch (_) {
    messenger.showSnackBar(
      const SnackBar(content: AppText('Could not open the chat. Try again.')),
    );
  }
}

class _BuyerNameDialog extends StatefulWidget {
  const _BuyerNameDialog();

  @override
  State<_BuyerNameDialog> createState() => _BuyerNameDialogState();
}

class _BuyerNameDialogState extends State<_BuyerNameDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const AppText('Your name'),
      content: TextField(
        key: const ValueKey('chat-buyer-name'),
        controller: _controller,
        autofocus: true,
        maxLength: maxChatNameLength,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          hintText: tr('Shown to the seller'),
          counterText: '',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('chat-buyer-name-ok'),
          onPressed: _submit,
          child: const AppText('Start chat'),
        ),
      ],
    );
  }
}

String _timeLabel(int millis) {
  if (millis <= 0) return '';
  final time = DateTime.fromMillisecondsSinceEpoch(millis);
  final now = DateTime.now();
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final clock =
      '$hour:${time.minute.toString().padLeft(2, '0')} '
      '${time.hour < 12 ? 'AM' : 'PM'}';
  if (time.year == now.year && time.month == now.month && time.day == now.day) {
    return clock;
  }
  return '${time.month}/${time.day} $clock';
}

/// One conversation. Messages update live; opening it marks them read.
class ChatPage extends StatefulWidget {
  const ChatPage({
    required this.service,
    required this.thread,
    required this.asSeller,
    this.attachedItem,
    this.openItem,
    this.earlierThreads = const [],
    this.prefs,
    super.key,
  });

  final ChatService service;

  /// Which messages were deleted on this device. Defaults to [chatPrefs].
  final ChatPrefs? prefs;

  /// Older chats of the same buyer with this shop (for example from another
  /// guest account). Their messages are shown in the same conversation;
  /// replies go to [thread], the newest one.
  final List<ChatThread> earlierThreads;

  /// The item the buyer came from; sent with their next message.
  final ChatItem? attachedItem;

  /// Opens an item when its card is tapped.
  final ChatItemOpener? openItem;

  /// The chat, possibly not stored yet (a buyer's first message saves it).
  final ChatThread thread;

  /// True when the shop owner is replying.
  final bool asSeller;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  StreamSubscription<ChatThread?>? _threadSubscription;
  final _earlierSubscriptions = <StreamSubscription<List<ChatMessage>>>[];
  final _earlierMessages = <String, List<ChatMessage>>{};
  StreamSubscription<List<ChatMessage>>? _messageSubscription;

  /// Whether we know yet if the chat is stored.
  bool _threadLoaded = false;
  ChatThread? _stored;

  /// The conversation, oldest first; null until it has loaded.
  List<ChatMessage>? _messages;
  Object? _loadError;
  bool _retriedMessages = false;
  bool _sending = false;
  late ChatItem? _pendingItem = widget.attachedItem;

  late final ChatPrefs _prefs = widget.prefs ?? chatPrefs;

  @override
  void initState() {
    super.initState();
    _prefs.addListener(_onPrefsChanged);
    _prefs.load();
    _listen();
    _listenToEarlierChats();
  }

  void _onPrefsChanged() {
    if (mounted) setState(() {});
  }

  /// [messages] of [chatId] without those deleted on this device.
  List<ChatMessage> _visible(String chatId, List<ChatMessage> messages) {
    final clearedAt = _prefs.clearedAt(chatId);
    if (clearedAt <= 0) return messages;
    return [
      for (final message in messages)
        if (message.sentAt > clearedAt) message,
    ];
  }

  /// Messages of the buyer's older chats, merged into this conversation.
  void _listenToEarlierChats() {
    final backend = widget.service.backendFor(asSeller: widget.asSeller);
    for (final earlier in widget.earlierThreads) {
      _earlierSubscriptions.add(
        backend.messages(earlier.id).listen(
          (messages) {
            if (mounted) {
              setState(() => _earlierMessages[earlier.id] = messages);
            }
          },
          onError: (Object error) =>
              debugPrint('Earlier chat failed to load: $error'),
        ),
      );
      if (earlier.unreadFor(asSeller: widget.asSeller) > 0) {
        backend
            .markRead(earlier.id, asSeller: widget.asSeller)
            .catchError((_) {});
      }
    }
  }

  /// Watches the chat. Its messages are only read once the chat is stored:
  /// a brand-new chat has none, and the server refuses to list messages of a
  /// chat that does not exist yet.
  void _listen() {
    _threadSubscription?.cancel();
    _messageSubscription?.cancel();
    _messageSubscription = null;
    final backend = widget.service.backendFor(asSeller: widget.asSeller);
    _threadSubscription = backend
        .thread(widget.thread.id)
        .listen(
          (thread) {
            if (!mounted) return;
            setState(() {
              _threadLoaded = true;
              _stored = thread;
            });
            if (thread == null) return;
            _listenToMessages();
            // Keep this side's unread count at zero while the chat is open.
            if (thread.unreadFor(asSeller: widget.asSeller) > 0) {
              backend
                  .markRead(thread.id, asSeller: widget.asSeller)
                  .catchError((_) {});
            }
          },
          onError: (Object error) {
            debugPrint('Chat failed to load: $error');
            if (mounted) setState(() => _loadError = error);
          },
        );
  }

  void _listenToMessages() {
    if (_messageSubscription != null) return;
    _messageSubscription = widget.service
        .backendFor(asSeller: widget.asSeller)
        .messages(widget.thread.id)
        .listen(
          (messages) {
            if (mounted) setState(() => _messages = messages);
          },
          onError: (Object error) {
            debugPrint('Chat messages failed to load: $error');
            // A just-created chat can briefly be unknown to the server; try
            // once more on our own before showing an error.
            if (!_retriedMessages) {
              _retriedMessages = true;
              _messageSubscription = null;
              Future<void>.delayed(const Duration(seconds: 1), () {
                if (mounted && _loadError == null) _listenToMessages();
              });
              return;
            }
            if (mounted) setState(() => _loadError = error);
          },
        );
  }

  void _retry() {
    setState(() {
      _loadError = null;
      _retriedMessages = false;
      _threadLoaded = false;
      _messages = null;
    });
    _listen();
  }

  String _loadErrorReason(Object error) {
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'The chat server is not set up yet. The app admin needs to '
          'deploy the latest Firestore rules.';
    }
    return 'Check your connection and try again.';
  }

  @override
  void dispose() {
    _prefs.removeListener(_onPrefsChanged);
    for (final subscription in _earlierSubscriptions) {
      subscription.cancel();
    }
    _threadSubscription?.cancel();
    _messageSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Widget _buildConversation(ChatThread thread, String? me) {
    final error = _loadError;
    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_outlined, color: AppColors.muted),
              const SizedBox(height: 8),
              const AppText(
                "Can't load messages",
                style: TextStyle(
                  color: AppColors.ink,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _loadErrorReason(error),
                key: const ValueKey('chat-load-error'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, height: 1.4),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const ValueKey('chat-retry'),
                onPressed: _retry,
                icon: const Icon(Icons.refresh, size: 18),
                label: const AppText('Try again'),
              ),
            ],
          ),
        ),
      );
    }
    final loaded = _messages;
    final stillLoading = !_threadLoaded || (_stored != null && loaded == null);
    final current = loaded == null ? null : _visible(widget.thread.id, loaded);
    // The buyer's older chats come first, then this one, all by time.
    final List<ChatMessage>? messages = _earlierMessages.isEmpty
        ? current
        : ([
            for (final entry in _earlierMessages.entries)
              ..._visible(entry.key, entry.value),
            ...?current,
          ]..sort((a, b) => a.sentAt.compareTo(b.sentAt)));
    if (stillLoading) {
      return const SkeletonChat(key: ValueKey('chat-loading'));
    }
    if (messages == null || messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Text(
            widget.asSeller
                ? tr('No messages yet.')
                : tr('Say hello to {shop}. Ask about price, stock or fit.', {
                    'shop': thread.shopName,
                  }),
            key: const ValueKey('chat-empty'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted, height: 1.4),
          ),
        ),
      );
    }
    // The whole conversation, newest at the bottom.
    return ListView.builder(
      key: const ValueKey('chat-messages'),
      reverse: true,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];
        final item = message.item;
        final openItem = widget.openItem;
        return _Bubble(
          key: ValueKey('chat-message-${message.id}'),
          message: message,
          mine: message.senderUid == me,
          onOpenItem: item == null || openItem == null || message.deleted
              ? null
              : () => openItem(context, thread, item),
          // Only the seller may edit or delete their own messages.
          onLongPress: widget.asSeller && message.canBeChangedBy(me)
              ? () => _showMessageActions(message)
              : null,
        );
      },
    );
  }

  Future<void> _send() async {
    final text = _controller.text;
    if (text.trim().isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await widget.service.send(
        _stored ?? widget.thread,
        text,
        asSeller: widget.asSeller,
        isNew: _stored == null,
        item: _pendingItem,
      );
      _controller.clear();
      if (mounted) setState(() => _pendingItem = null);
    } on ChatException catch (error) {
      _showError(error.message);
    } catch (_) {
      _showError('Message not sent. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  /// The chat [message] belongs to: this one or one of the buyer's older
  /// chats shown with it.
  String _chatIdOf(ChatMessage message) {
    for (final entry in _earlierMessages.entries) {
      if (entry.value.any((m) => m.id == message.id)) return entry.key;
    }
    return widget.thread.id;
  }

  /// Edit or delete your own message, for 3 hours after sending it.
  Future<void> _showMessageActions(ChatMessage message) async {
    final until = TimeOfDay.fromDateTime(message.changeableUntil)
        .format(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                tr('You can edit or delete this message until {time}.', {
                  'time': until,
                }),
                style: const TextStyle(color: AppColors.muted, fontSize: 13),
              ),
            ),
            ListTile(
              key: const ValueKey('chat-message-edit'),
              leading: const Icon(Icons.edit_outlined),
              title: const AppText('Edit message'),
              onTap: () => Navigator.of(context).pop('edit'),
            ),
            ListTile(
              key: const ValueKey('chat-message-delete'),
              leading: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.danger,
              ),
              title: const AppText(
                'Delete message',
                style: TextStyle(color: AppColors.danger),
              ),
              onTap: () => Navigator.of(context).pop('delete'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (action == 'edit') await _editMessage(message);
    if (action == 'delete') await _deleteMessage(message);
  }

  Future<void> _editMessage(ChatMessage message) async {
    final text = await showDialog<String>(
      context: context,
      builder: (context) => _EditMessageDialog(initial: message.text),
    );
    if (text == null || !mounted) return;
    await _change(
      () => widget.service.editMessage(
        _chatIdOf(message),
        message,
        text,
        asSeller: widget.asSeller,
      ),
    );
  }

  Future<void> _deleteMessage(ChatMessage message) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const AppText('Delete this message?'),
        content: const AppText(
          'It will show as "Message deleted" for both of you.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('chat-message-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const AppText('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _change(
      () => widget.service.deleteMessage(
        _chatIdOf(message),
        message,
        asSeller: widget.asSeller,
      ),
    );
  }

  Future<void> _change(Future<void> Function() change) async {
    try {
      await change();
    } on ChatException catch (error) {
      _showError(tr(error.message));
    } catch (_) {
      _showError(
        tr('Message not changed. Check your connection and try again.'),
      );
    }
  }

  Future<void> _unblock() async {
    try {
      await widget.service.setBlocked(
        _stored ?? widget.thread,
        asSeller: widget.asSeller,
        blocked: false,
      );
    } catch (_) {
      _showError(tr('Could not unblock. Check your connection and try again.'));
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.danger),
    );
  }

  @override
  Widget build(BuildContext context) {
    final thread = widget.thread;
    final title = widget.asSeller ? thread.buyerName : thread.shopName;
    final me = widget.service.uidFor(asSeller: widget.asSeller);
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(
          title.isEmpty ? 'Chat' : title,
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: OnlineOnly(
        title: tr('Messages need internet'),
        message: tr(
          'Your conversations with shops load from the internet. Connect to Wi-Fi or mobile data to read and send messages.',
        ),
        child: Column(
          children: [
            Expanded(child: _buildConversation(thread, me)),
            if ((_stored ?? thread).isBlocked)
              _BlockedBar(
                blockedByMe: (_stored ?? thread).blockedBy(
                  asSeller: widget.asSeller,
                ),
                onUnblock: _unblock,
              )
            else
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.line)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_pendingItem case final pending?) ...[
                        _PendingItem(
                          item: pending,
                          onRemove: () => setState(() => _pendingItem = null),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              key: const ValueKey('chat-input'),
                              controller: _controller,
                              minLines: 1,
                              maxLines: 4,
                              maxLength: maxChatMessageLength,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: tr('Write a message…'),
                                counterText: '',
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: const BorderSide(
                                    color: AppColors.line,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(22),
                                  borderSide: const BorderSide(
                                    color: AppColors.line,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          IconButton.filled(
                            key: const ValueKey('chat-send'),
                            tooltip: tr('Send'),
                            onPressed: _sending ? null : _send,
                            icon: _sending
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Shown instead of the message box while a chat is blocked.
class _BlockedBar extends StatelessWidget {
  const _BlockedBar({required this.blockedByMe, required this.onUnblock});

  /// False when the other person blocked this one.
  final bool blockedByMe;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        key: const ValueKey('chat-blocked'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
        decoration: const BoxDecoration(
          color: AppColors.noticeSoft,
          border: Border(top: BorderSide(color: AppColors.line)),
        ),
        child: Row(
          children: [
            const Icon(Icons.block_rounded, color: AppColors.muted, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: AppText(
                blockedByMe
                    ? 'You blocked this account. Unblock to send messages.'
                    : 'You cannot send messages in this chat.',
                style: const TextStyle(color: AppColors.inkSoft, height: 1.35),
              ),
            ),
            if (blockedByMe)
              TextButton(
                key: const ValueKey('chat-unblock'),
                onPressed: onUnblock,
                child: const AppText('Unblock'),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    this.onOpenItem,
    this.onLongPress,
    super.key,
  });

  final ChatMessage message;
  final bool mine;
  final VoidCallback? onOpenItem;

  /// Opens Edit / Delete; null when this message can no longer be changed.
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final textColor = mine ? Colors.white : AppColors.ink;
    final softColor = mine ? Colors.white70 : AppColors.muted;
    final bubble = Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.fromLTRB(13, 9, 13, 7),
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
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              if (message.deleted)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.block_rounded, size: 14, color: softColor),
                    const SizedBox(width: 5),
                    AppText(
                      'Message deleted',
                      key: const ValueKey('chat-message-deleted'),
                      style: TextStyle(
                        color: softColor,
                        fontStyle: FontStyle.italic,
                        height: 1.35,
                      ),
                    ),
                  ],
                )
              else ...[
                if (message.item case final item?) ...[
                  _ChatItemCard(item: item, onTap: onOpenItem),
                  const SizedBox(height: 7),
                ],
                Text(
                  message.text,
                  style: TextStyle(color: textColor, height: 1.35),
                ),
              ],
              const SizedBox(height: 3),
              Text(
                message.edited && !message.deleted
                    ? '${tr('Edited')} · ${_timeLabel(message.sentAt)}'
                    : _timeLabel(message.sentAt),
                style: TextStyle(color: softColor, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    );
    final onLongPress = this.onLongPress;
    if (onLongPress == null) return bubble;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      child: bubble,
    );
  }
}

/// Edits the text of your own message.
class _EditMessageDialog extends StatefulWidget {
  const _EditMessageDialog({required this.initial});

  final String initial;

  @override
  State<_EditMessageDialog> createState() => _EditMessageDialogState();
}

class _EditMessageDialogState extends State<_EditMessageDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const AppText('Edit message'),
      content: TextField(
        key: const ValueKey('chat-edit-input'),
        controller: _controller,
        autofocus: true,
        minLines: 1,
        maxLines: 5,
        maxLength: maxChatMessageLength,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const AppText('Cancel'),
        ),
        FilledButton(
          key: const ValueKey('chat-edit-save'),
          onPressed: _save,
          child: const AppText('Save'),
        ),
      ],
    );
  }
}

Widget _itemThumb(ChatItem item, double size) {
  const grey = ColoredBox(
    color: Color(0xFFE6E4E0),
    child: Icon(Icons.inventory_2_outlined, color: Color(0xFFB4B0AA)),
  );
  return ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: SizedBox(
      width: size,
      height: size,
      child: item.imageUrl.isEmpty
          ? grey
          : Image.network(
              item.imageUrl,
              fit: BoxFit.cover,
              frameBuilder: (context, child, frame, sync) =>
                  sync || frame != null ? child : grey,
              errorBuilder: (context, error, stack) => grey,
            ),
    ),
  );
}

/// The item shown inside a message bubble.
class _ChatItemCard extends StatelessWidget {
  const _ChatItemCard({required this.item, this.onTap});

  final ChatItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        key: ValueKey('chat-item-${item.productId}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _itemThumb(item, 48),
              const SizedBox(width: 9),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatPeso(item.price),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// "Asking about this item" above the message box, until the buyer sends.
class _PendingItem extends StatelessWidget {
  const _PendingItem({required this.item, required this.onRemove});

  final ChatItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('chat-pending-item'),
      padding: const EdgeInsets.fromLTRB(8, 8, 2, 8),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _itemThumb(item, 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppText(
                  'Asking about this item',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${item.name} · ${formatPeso(item.price)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            key: const ValueKey('chat-pending-item-remove'),
            tooltip: tr('Remove item'),
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}

/// A list of conversations; tapping one opens the full chat.
///
/// With [shopId]: that shop's chats with its customers (the seller
/// dashboard). Without: every conversation of the signed-in user, both the
/// shops they asked as a buyer and, if they own a shop, their customers.
class ChatInboxPage extends StatefulWidget {
  const ChatInboxPage({
    this.shopId,
    this.service,
    this.openItem,
    this.prefs,
    super.key,
  });

  final String? shopId;
  final ChatService? service;

  /// Pinned and deleted chats on this device. Defaults to [chatPrefs].
  final ChatPrefs? prefs;

  /// Opens an item when its card in a chat is tapped.
  final ChatItemOpener? openItem;

  @override
  State<ChatInboxPage> createState() => _ChatInboxPageState();
}

class _ChatInboxPageState extends State<ChatInboxPage> {
  late final ChatService _chat = widget.service ?? ChatService.shared;
  late final ChatPrefs _prefs = widget.prefs ?? chatPrefs;

  // Created once so rebuilds do not restart the live listeners.
  late Stream<List<ChatThread>> _threads = _load();

  @override
  void initState() {
    super.initState();
    _prefs.load();
  }

  /// Chats deleted on this device stay hidden until a newer message comes;
  /// pinned people come first, each part newest first.
  List<List<ChatThread>> _arrange(List<List<ChatThread>> groups) {
    final shown = [
      for (final group in groups)
        if (group.first.updatedAt > _prefs.clearedAt(group.first.id)) group,
    ];
    return [
      ...shown.where((group) => _prefs.isPinned(group.first.id)),
      ...shown.where((group) => !_prefs.isPinned(group.first.id)),
    ];
  }

  void _say(String message, {bool error = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: AppText(message),
          backgroundColor: error ? AppColors.danger : null,
        ),
      );
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: AppText(title),
        content: AppText(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const AppText('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('inbox-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: AppText(action),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  /// Deletes the chat from this device only.
  Future<void> _deleteChat(List<ChatThread> group, bool asSeller) async {
    final ok = await _confirm(
      title: 'Delete this chat?',
      message:
          'The chat and its messages are removed from this device. The '
          'other person still has their copy, and a new message brings the '
          'chat back.',
      action: 'Delete',
    );
    if (!ok) return;
    final backend = _chat.backendFor(asSeller: asSeller);
    for (final thread in group) {
      await _prefs.clear(thread.id);
      if (thread.unreadFor(asSeller: asSeller) > 0) {
        backend.markRead(thread.id, asSeller: asSeller).catchError((_) {});
      }
    }
    _say('Chat deleted.');
  }

  Future<void> _setBlocked(
    List<ChatThread> group,
    bool asSeller,
    bool blocked,
  ) async {
    if (blocked) {
      final ok = await _confirm(
        title: 'Block this account?',
        message:
            'They can no longer send you messages in this chat, and you '
            'cannot message them. You can unblock them any time.',
        action: 'Block',
      );
      if (!ok) return;
    }
    try {
      for (final thread in group) {
        await _chat.setBlocked(thread, asSeller: asSeller, blocked: blocked);
      }
      _say(blocked ? 'Account blocked.' : 'Account unblocked.');
    } catch (_) {
      _say(
        blocked
            ? 'Could not block. Check your connection and try again.'
            : 'Could not unblock. Check your connection and try again.',
        error: true,
      );
    }
  }

  Stream<List<ChatThread>> _load() {
    final shopId = widget.shopId;
    return shopId == null
        ? _chat.myThreads()
        : _chat.sellerBackend.shopThreads(shopId);
  }

  bool _asSellerIn(ChatThread thread) =>
      widget.shopId != null || _chat.isSellerIn(thread);

  /// One row per buyer account and shop. Chats are only fused when they come
  /// from the same account: fusing by the typed name would let a stranger who
  /// types the same name receive the seller's replies. [threads] is newest
  /// first, and so are the groups and the chats inside each group.
  List<List<ChatThread>> _groupByPerson(List<ChatThread> threads) {
    final groups = <String, List<ChatThread>>{};
    for (final thread in threads) {
      final key = '${thread.shopId}|${thread.buyerUid}';
      (groups[key] ??= []).add(thread);
    }
    return groups.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    final shopInbox = widget.shopId != null;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        elevation: 0,
        title: Text(shopInbox ? 'Customer messages' : 'My messages'),
      ),
      body: OnlineOnly(
        title: tr('Messages need internet'),
        message: tr(
          'Your conversations with shops load from the internet. Connect to Wi-Fi or mobile data to read and send messages.',
        ),
        child: ListenableBuilder(
          listenable: _prefs,
          builder: (context, _) => StreamBuilder<List<ChatThread>>(
            stream: _threads,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const AppText(
                          "Can't load messages",
                          key: ValueKey('inbox-error'),
                          style: TextStyle(color: AppColors.muted),
                        ),
                        const SizedBox(height: 10),
                        OutlinedButton.icon(
                          onPressed: () => setState(() => _threads = _load()),
                          icon: const Icon(Icons.refresh, size: 18),
                          label: const AppText('Try again'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              if (!snapshot.hasData) {
                return const SkeletonList(
                  key: ValueKey('inbox-loading'),
                  leadingSize: 44,
                  roundLeading: true,
                  card: false,
                );
              }
              final list = snapshot.data!;
              final groups = _arrange(_groupByPerson(list));
              if (groups.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Text(
                      shopInbox
                          ? tr(
                              'No messages yet. Buyers can message you from '
                              'your items.',
                            )
                          : tr(
                              'No messages yet. Tap "Message seller" on an item '
                              'to ask a shop.',
                            ),
                      key: const ValueKey('inbox-empty'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppColors.muted,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
                itemCount: groups.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final group = groups[index];
                  final latest = group.first;
                  final asSeller = _asSellerIn(latest);
                  return _InboxTile(
                    thread: latest,
                    asSeller: asSeller,
                    // Unread messages across all of this person's chats.
                    unread: group.fold(
                      0,
                      (sum, thread) =>
                          sum + thread.unreadFor(asSeller: asSeller),
                    ),
                    productName: group
                        .map((thread) => thread.productName)
                        .firstWhere(
                          (name) => name.isNotEmpty,
                          orElse: () => '',
                        ),
                    // In the combined list, say who each chat is with.
                    showRole: !shopInbox,
                    pinned: _prefs.isPinned(latest.id),
                    blockedByMe: group.any(
                      (thread) => thread.blockedBy(asSeller: asSeller),
                    ),
                    onPin: () => _prefs.setPinned(
                      latest.id,
                      !_prefs.isPinned(latest.id),
                    ),
                    onBlock: () => _setBlocked(
                      group,
                      asSeller,
                      !group.any(
                        (thread) => thread.blockedBy(asSeller: asSeller),
                      ),
                    ),
                    onDelete: () => _deleteChat(group, asSeller),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ChatPage(
                          service: _chat,
                          thread: latest,
                          earlierThreads: group.skip(1).toList(),
                          asSeller: asSeller,
                          openItem: widget.openItem,
                          prefs: _prefs,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({
    required this.thread,
    required this.asSeller,
    required this.unread,
    required this.productName,
    required this.showRole,
    required this.onTap,
    required this.pinned,
    required this.blockedByMe,
    required this.onPin,
    required this.onBlock,
    required this.onDelete,
  });

  /// Kept at the top of the list on this device.
  final bool pinned;

  /// The viewer blocked the other person in this chat.
  final bool blockedByMe;
  final VoidCallback onPin;
  final VoidCallback onBlock;
  final VoidCallback onDelete;

  /// The person's newest chat: its last message and time are shown.
  final ChatThread thread;

  /// Unread messages across all of this person's chats.
  final int unread;

  /// The latest item they asked about, or empty.
  final String productName;

  /// True when the viewer is the shop in this chat, so the other person is
  /// a customer.
  final bool asSeller;
  final bool showRole;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = (asSeller ? thread.buyerName : thread.shopName).trim();
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(14),
      child: ListTile(
        key: ValueKey('inbox-${thread.id}'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: pinned ? AppColors.primaryBorder : AppColors.line,
          ),
        ),
        contentPadding: const EdgeInsets.only(left: 16, right: 4),
        leading: CircleAvatar(
          backgroundColor: AppColors.primarySoft,
          foregroundColor: AppColors.primary,
          child: Icon(asSeller ? Icons.person_outline : Icons.storefront),
        ),
        title: Row(
          children: [
            Flexible(
              child: Text(
                name.isEmpty ? 'Chat' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: unread > 0 ? FontWeight.w900 : FontWeight.w700,
                ),
              ),
            ),
            if (pinned) ...[
              const SizedBox(width: 4),
              Icon(
                Icons.push_pin_rounded,
                key: ValueKey('inbox-pinned-${thread.id}'),
                size: 14,
                color: AppColors.primary,
              ),
            ],
            if (showRole) ...[
              const SizedBox(width: 6),
              Container(
                key: ValueKey('inbox-role-${thread.id}'),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: asSeller ? const Color(0xFFE3F0E6) : AppColors.paper,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.line),
                ),
                child: Text(
                  asSeller ? 'Customer' : 'Shop',
                  style: const TextStyle(
                    color: AppColors.inkSoft,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ],
        ),
        // The latest item asked about, so the seller knows what the buyer
        // wants before opening the chat.
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (productName.isNotEmpty)
              Text(
                'Item: $productName',
                key: ValueKey('inbox-item-${thread.id}'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            Text(
              thread.lastMessage.isEmpty
                  ? tr('Message deleted')
                  : thread.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: thread.lastMessage.isEmpty
                  ? const TextStyle(fontStyle: FontStyle.italic)
                  : null,
            ),
            if (blockedByMe)
              Row(
                key: ValueKey('inbox-blocked-${thread.id}'),
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.block_rounded, size: 12, color: AppColors.danger),
                  SizedBox(width: 4),
                  AppText(
                    'Blocked',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _timeLabel(thread.updatedAt),
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
                if (unread > 0) ...[
                  const SizedBox(height: 4),
                  _CountBadge(count: unread),
                ],
              ],
            ),
            // Chat settings: pin, block, delete.
            PopupMenuButton<String>(
              key: ValueKey('inbox-menu-${thread.id}'),
              tooltip: tr('Chat settings'),
              icon: const Icon(Icons.more_vert_rounded, color: AppColors.muted),
              padding: EdgeInsets.zero,
              onSelected: (action) => switch (action) {
                'pin' => onPin(),
                'block' => onBlock(),
                _ => onDelete(),
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  key: const ValueKey('inbox-menu-pin'),
                  value: 'pin',
                  child: _MenuRow(
                    icon: pinned
                        ? Icons.push_pin_outlined
                        : Icons.push_pin_rounded,
                    text: pinned ? 'Unpin chat' : 'Pin chat',
                  ),
                ),
                PopupMenuItem(
                  key: const ValueKey('inbox-menu-block'),
                  value: 'block',
                  child: _MenuRow(
                    icon: Icons.block_rounded,
                    text: blockedByMe ? 'Unblock account' : 'Block account',
                  ),
                ),
                const PopupMenuItem(
                  key: ValueKey('inbox-menu-delete'),
                  value: 'delete',
                  child: _MenuRow(
                    icon: Icons.delete_outline_rounded,
                    text: 'Delete chat',
                    danger: true,
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}

/// An icon and a label in a chat's three-dot menu.
class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.text, this.danger = false});

  final IconData icon;
  final String text;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.danger : AppColors.ink;
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        AppText(text, style: TextStyle(color: color)),
      ],
    );
  }
}

/// Unread counts are red so they stand out from the brand orange.
const _unreadRed = Color(0xFFE53935);

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      constraints: const BoxConstraints(minWidth: 18),
      decoration: BoxDecoration(
        color: _unreadRed,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        count > 99 ? '99+' : '$count',
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Messages icon with the live unread count, for app bars and buttons.
/// With [shopId]: that shop's unread customer messages. Without: all unread
/// messages of the signed-in user, as a buyer and as a seller.
class ChatUnreadIcon extends StatefulWidget {
  const ChatUnreadIcon({this.shopId, this.service, super.key});

  final String? shopId;
  final ChatService? service;

  @override
  State<ChatUnreadIcon> createState() => _ChatUnreadIconState();
}

class _ChatUnreadIconState extends State<ChatUnreadIcon> {
  late final ChatService _chat = widget.service ?? ChatService.shared;

  // Created once: the Shop tab rebuilds often and must not restart listeners.
  late final Stream<List<ChatThread>> _threads = widget.shopId == null
      ? _chat.myThreads()
      : _chat.sellerBackend.shopThreads(widget.shopId!);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ChatThread>>(
      stream: _threads,
      builder: (context, snapshot) {
        final unread = (snapshot.data ?? const <ChatThread>[]).fold<int>(
          0,
          (sum, thread) =>
              sum +
              thread.unreadFor(
                asSeller: widget.shopId != null || _chat.isSellerIn(thread),
              ),
        );
        return Badge(
          key: const ValueKey('chat-unread-badge'),
          isLabelVisible: unread > 0,
          label: Text(unread > 99 ? '99+' : '$unread'),
          backgroundColor: _unreadRed,
          child: const Icon(Icons.chat_bubble_outline),
        );
      },
    );
  }
}
