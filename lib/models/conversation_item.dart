enum ConversationRole { user, assistant, system }

class ConversationItem {
  final ConversationRole role;
  final String text;
  final DateTime time;
  const ConversationItem({required this.role, required this.text, required this.time});
}
