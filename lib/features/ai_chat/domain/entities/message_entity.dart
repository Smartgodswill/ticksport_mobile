import 'package:equatable/equatable.dart';

enum MessageRole { user, assistant }

class MessageEntity extends Equatable {
  final String id;
  final String content;
  final MessageRole role;
  final DateTime createdAt;

  const MessageEntity({
    required this.id,
    required this.content,
    required this.role,
    required this.createdAt,
  });

  @override
  List<Object> get props => [id];
}
