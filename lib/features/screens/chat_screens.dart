import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/models/models.dart';
import '../../core/widgets/common.dart';
import '../providers/app_providers.dart';

class MessagesListScreen extends StatelessWidget {
  const MessagesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    return PageScaffold(
      title: 'Messages',
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/chat/new'),
        child: const Icon(Icons.add_comment_outlined),
      ),
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: chatProvider.threads
            .map(
              (thread) => ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                leading: CircleAvatar(
                  child: Text(thread.participantName.characters.first),
                ),
                title: Text(thread.participantName),
                subtitle: Text('${thread.placeTitle} - ${thread.lastMessage}'),
                trailing: thread.unreadCount > 0
                    ? Badge(label: Text('${thread.unreadCount}'))
                    : Text(
                        '${thread.lastUpdatedAt.hour}:${thread.lastUpdatedAt.minute.toString().padLeft(2, '0')}',
                      ),
                onTap: () => context.go('/chat/${thread.id}'),
              ),
            )
            .toList(),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.threadId});

  final String threadId;

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chatProvider = context.watch<ChatProvider>();
    final premiumProvider = context.watch<PremiumProvider>();
    final thread = chatProvider.getThread(widget.threadId);
    final messages = chatProvider.messagesForThread(widget.threadId);

    return PageScaffold(
      title: thread.participantName,
      actions: [
        IconButton(
          onPressed: () => context.go('/chat/privacy'),
          icon: const Icon(Icons.schedule_rounded),
        ),
      ],
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: InlineInfoCard(
              title: thread.placeTitle,
              body:
                  'Message the contributor for more personalized recommendations and timing tips.',
              icon: Icons.map_outlined,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];
                final mine = message.senderId == 'u1';
                return Align(
                  alignment:
                      mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(14),
                    constraints: const BoxConstraints(maxWidth: 280),
                    decoration: BoxDecoration(
                      color: mine
                          ? Theme.of(context).colorScheme.primary
                          : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(color: mine ? Colors.white : null),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ask for the best local tip...',
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                IconButton.filled(
                  onPressed: () {
                    final message = chatProvider.sendMessage(
                      threadId: widget.threadId,
                      text: _controller.text,
                      premiumProvider: premiumProvider,
                    );
                    if (message != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(message)),
                      );
                    } else {
                      _controller.clear();
                    }
                  },
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class NewChatScreen extends StatelessWidget {
  const NewChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final places = context.watch<PlacesProvider>().allPlaces;

    return PageScaffold(
      title: 'Find Contributor',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AppTextField(label: 'Search contributors or places'),
          const SizedBox(height: 18),
          ...places.take(3).map(
            (place) => ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
              ),
              title: Text(place.title),
              subtitle: const Text('Suggested contributor - Available today'),
              trailing: FilledButton(
                onPressed: () {
                  context.read<ChatProvider>().startConversation(
                        participantName: 'Contributor for ${place.title}',
                        placeId: place.id,
                        placeTitle: place.title,
                      );
                  context.go('/messages');
                },
                child: const Text('Start Chat'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ChatPrivacyScreen extends StatefulWidget {
  const ChatPrivacyScreen({super.key});

  @override
  State<ChatPrivacyScreen> createState() => _ChatPrivacyScreenState();
}

class _ChatPrivacyScreenState extends State<ChatPrivacyScreen> {
  late bool _allowMessages;
  late bool _onlyFollowers;
  late bool _vacationMode;
  late double _startHour;
  late double _endHour;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = context.read<UserProfileProvider>().profile;
    _allowMessages = profile.chatPrivacy.allowMessages;
    _onlyFollowers = profile.chatPrivacy.onlyFollowers;
    _vacationMode = profile.chatPrivacy.vacationMode;
    _startHour = profile.chatSchedule.startHour.toDouble();
    _endHour = profile.chatSchedule.endHour.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Chat Schedule & Privacy',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
            value: _allowMessages,
            onChanged: (value) => setState(() => _allowMessages = value),
            title: const Text('Allow messages'),
          ),
          SwitchListTile(
            value: _onlyFollowers,
            onChanged: (value) => setState(() => _onlyFollowers = value),
            title: const Text('Only followers'),
          ),
          SwitchListTile(
            value: _vacationMode,
            onChanged: (value) => setState(() => _vacationMode = value),
            title: const Text('Vacation mode'),
          ),
          const SizedBox(height: 18),
          Text('Availability start: ${_startHour.toInt()}:00'),
          Slider(
            value: _startHour,
            min: 0,
            max: 23,
            divisions: 23,
            onChanged: (value) => setState(() => _startHour = value),
          ),
          Text('Availability end: ${_endHour.toInt()}:00'),
          Slider(
            value: _endHour,
            min: 1,
            max: 23,
            divisions: 22,
            onChanged: (value) => setState(() => _endHour = value),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final provider = context.read<UserProfileProvider>();
              provider.updateChatPrivacy(
                ChatPrivacy(
                  allowMessages: _allowMessages,
                  onlyFollowers: _onlyFollowers,
                  vacationMode: _vacationMode,
                ),
              );
              provider.updateChatSchedule(
                ChatSchedule(
                  startHour: _startHour.toInt(),
                  endHour: _endHour.toInt(),
                  activeDays: const [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                  ],
                ),
              );
              context.pop();
            },
            child: const Text('Save Schedule'),
          ),
        ],
      ),
    );
  }
}
