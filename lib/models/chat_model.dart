class ChatModel {
  final String id;
  final List<String> participants;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final String? lastMessageSenderId;
  final Map<String, int> unreadCounts;
  final Map<String, bool> deletedBy;
  final Map<String, DateTime?> deleteAt;
  final Map<String, DateTime?> lastSeenBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatModel({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.lastMessageTime,
    this.lastMessageSenderId,
    required this.unreadCounts,
    this.deletedBy = const {},
    this.deleteAt = const {},
    this.lastSeenBy = const {},
    required this.createdAt,
    required this.updatedAt,
  });
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageTime': lastMessageTime?.microsecondsSinceEpoch,
      'lastMessageSenderId': lastMessageSenderId,
      'unreadCounts': unreadCounts,
      'deletedBy': deletedBy,
      'deleteAt': deleteAt.map(
        (key, value) => MapEntry(key, value?.microsecondsSinceEpoch),
      ),
      'lastSeenBy': lastSeenBy.map(
        (key, value) => MapEntry(key, value?.microsecondsSinceEpoch),
      ),
      'createdAt': createdAt.microsecondsSinceEpoch,
      'updatedAt': updatedAt.microsecondsSinceEpoch,
    };
  }

  static ChatModel fromMap(Map<String, dynamic> map) {
    Map<String, DateTime?> lastSeenMap = {};
    if (map['lastSeenBy'] != null) {
      Map<String, dynamic> rawLastSeen = Map<String, dynamic>.from(
        map['lastSeenBy'],
      );
      lastSeenMap = rawLastSeen.map(
        (key, value) => MapEntry(
          key,
          value != null ? DateTime.fromMicrosecondsSinceEpoch(value) : null,
        ),
      );
    }
    Map<String, DateTime?> deleteAtMap = {};
    if (map['deleteAt'] != null) {
      Map<String, dynamic> rawDeleteAt = Map<String, dynamic>.from(
        map['deleteAt'],
      );
      deleteAtMap = rawDeleteAt.map(
        (key, value) => MapEntry(
          key,
          value != null ? DateTime.fromMicrosecondsSinceEpoch(value) : null,
        ),
      );
    }
    return ChatModel(
      id: map['id'] ?? '',
      participants: List<String>.from(map['participants']) ?? [],
      lastMessage: map['lastMessage'],
      lastMessageTime: map['lastMessageTime'] != null
          ? DateTime.fromMicrosecondsSinceEpoch(map['lastMessageTime'])
          : null,
      lastMessageSenderId: map['lastMessageSenderId'],
      unreadCounts: Map<String, int>.from(map['unreadCounts'] ?? {}),
      deletedBy: Map<String, bool>.from(map['deletedBy'] ?? {}),
      deleteAt: deleteAtMap,
      lastSeenBy: lastSeenMap,
      createdAt: DateTime.fromMicrosecondsSinceEpoch(map['createdAt']),
      updatedAt: DateTime.fromMicrosecondsSinceEpoch(map['updatedAt']),
    );
  }

  ChatModel copyWith({
    String? id,
    List<String>? participants,
    String? lastMessage,
    DateTime? lastMessageTime,
    String? lastMessageSenderId,
    Map<String, int>? unreadCounts,
    Map<String, bool>? deletedBy,
    Map<String, DateTime?>? deleteAt,
    Map<String, DateTime?>? lastSeenBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatModel(
      id: id ?? this.id,
      participants: participants ?? this.participants,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      lastMessageSenderId: lastMessageSenderId ?? this.lastMessageSenderId,
      unreadCounts: unreadCounts ?? this.unreadCounts,
      deletedBy: deletedBy ?? this.deletedBy,
      deleteAt: deleteAt ?? this.deleteAt,
      lastSeenBy: lastSeenBy ?? this.lastSeenBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String getOtherParticipant(String currentUserId) {
    return participants.firstWhere(
      (id) => id != currentUserId,
      orElse: () => '',
    );
  }

  int getUnrealCounnt(int userId) {
    return unreadCounts[userId.toString()] ?? 0;
  }

  bool isDeletedBy(String userId) {
    return deletedBy[userId] ?? false;
  }

  DateTime? getDeleteAt(String userId) {
    return deleteAt[userId];
  }

  DateTime? getLastSeenBy(String userId) {
    return lastSeenBy[userId];
  }

  bool isMessageSeen(String currentUserId, String otherUserId) {
    if (lastMessageSenderId == currentUserId) {
      final otherUserLastSeen = getLastSeenBy(otherUserId);
      if (otherUserLastSeen != null && lastMessageTime != null) {
        return otherUserLastSeen.isAfter(lastMessageTime!) ||
            otherUserLastSeen.isAtSameMomentAs(lastMessageTime!);
      }
    }
    return false;
  }
}
