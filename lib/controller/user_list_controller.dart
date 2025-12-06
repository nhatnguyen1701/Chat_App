import 'package:app_chat_real_time/controller/auth_controller.dart';
import 'package:app_chat_real_time/models/friend_request_model.dart';
import 'package:app_chat_real_time/models/friendship_model.dart';
import 'package:app_chat_real_time/models/user_model.dart';
import 'package:app_chat_real_time/routes/app_routes.dart';
import 'package:app_chat_real_time/services/firestore_service.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

enum UserRelationshipStatus {
  none,
  friendRequestSent,
  friendRequestReceived,
  friends,
  blocked,
}

class UserListController extends GetxController {
  final FirestoreService _firestoreService = FirestoreService();
  final AuthController _authController = Get.find<AuthController>();
  final Uuid _uuid = Uuid();
  //
  final RxList<UserModel> _users = <UserModel>[].obs;
  final RxList<UserModel> _filteredUsers = <UserModel>[].obs;
  final RxBool _isLoading = false.obs;
  final RxString _searchQuery = ''.obs;
  final RxString _error = ''.obs;
  //
  final RxMap<String, UserRelationshipStatus> _userRelationships =
      <String, UserRelationshipStatus>{}.obs;
  final RxList<FriendRequestModel> _sentRequests = <FriendRequestModel>[].obs;
  final RxList<FriendRequestModel> _receivedRequests =
      <FriendRequestModel>[].obs;

  final RxList<FriendShipModel> _friendships = <FriendShipModel>[].obs;

  List<UserModel> get user => _filteredUsers;
  List<UserModel> get filteredUser => _filteredUsers;
  bool get isLoading => _isLoading.value;
  String get searchQuery => _searchQuery.value;
  String get error => _error.value;
  Map<String, UserRelationshipStatus> get userRelationships =>
      _userRelationships;

  @override
  void onInit() {
    // TODO: implement onInit
    super.onInit();
    _loadUsers();
    _loadRelationships();
    debounce(
      _sentRequests,
      () => _filteredUsers(),
      time: Duration(microseconds: 300),
    );
  }

  void _loadUsers() async {
    _users.bindStream(_firestoreService.getAllUsersStream());
    //
    ever(_users, (List<UserModel> userList) {
      final currentUserId = _authController.user?.uid;
      final otherUser = userList
          .where((user) => user.id != currentUserId)
          .toList();
      if (_searchQuery.isEmpty) {
        _filteredUsers.value = otherUser;
      } else {
        _filteredUsers();
      }
    });
  }

  void _loadRelationships() {
    final currentUserId = _authController.user?.uid;
    if (currentUserId != null) {
      _sentRequests.bindStream(
        _firestoreService.getSentFriendRequestsStream(currentUserId),
      );

      // nếu có stream nhận lời mời:
      _receivedRequests.bindStream(
        _firestoreService.getFriendRequestsStream(currentUserId),
      );

      // nếu có stream danh sách bạn bè:
      _friendships.bindStream(_firestoreService.getFriendStream(currentUserId));

      ever(_sentRequests, (_) => _updateAllRelationShipsStatus());
      ever(_receivedRequests, (_) => _updateAllRelationShipsStatus());
      ever(_friendships, (_) => _updateAllRelationShipsStatus());
      ever(_users, (_) => _updateAllRelationShipsStatus());
    }
  }

  void _updateAllRelationShipsStatus() {
    final currentUserId = _authController.user?.uid;
    for (var user in _users) {
      if (user.id != currentUserId) {
        final status = _calculateUserRelationshipStatus(user.id);
        _userRelationships[user.id] = status;
      }
    }
  }

  UserRelationshipStatus _calculateUserRelationshipStatus(String userId) {
    final currentUserId = _authController.user?.uid;
    if (currentUserId == null) {
      return UserRelationshipStatus.none;
    }
    final friendship = _friendships.firstWhere(
      (f) =>
          (f.user1Id == currentUserId && f.user2Id == userId) ||
          (f.user1Id == userId && f.user2Id == currentUserId),
    );
    if (friendship != null) {
      if (friendship.isBlocked) {
        return UserRelationshipStatus.blocked;
      } else {
        return UserRelationshipStatus.friends;
      }
    }

    //
    final sentRequest = _sentRequests.firstWhere(
      (r) => r.receiverId == userId && r.status == FriendRequestStatus.pending,
    );
    if (sentRequest != null) {
      return UserRelationshipStatus.friendRequestSent;
    }
    final receivedRequest = _receivedRequests.firstWhereOrNull(
      (r) => r.senderId == userId && r.status == FriendRequestStatus.pending,
    );
    if (receivedRequest != null) {
      return UserRelationshipStatus.friendRequestSent;
    }
    return UserRelationshipStatus.none;
  }

  void _filterUser() {
    final currentUserId = _authController.user?.uid;

    final query = _searchQuery.value.toLowerCase();
    if (query.isEmpty) {
      _filteredUsers.value = _users
          .where((user) => user.id != currentUserId)
          .toList();
    } else {
      _filteredUsers.value = _users
          .where(
            (user) =>
                user.id != currentUserId &&
                (user.displayName.toLowerCase().contains(query) ||
                    user.email.toLowerCase().contains(query)),
          )
          .toList();
    }
  }

  void _updateSearchQuery(String query) {
    _searchQuery.value = '';
  }

  void clearSearch() {
    _searchQuery.value = '';
  }

  Future<void> sendFriendRequest(UserModel user) async {
    try {
      _isLoading.value = true;
      final currenUserId = _authController.user?.uid;
      if (currenUserId != null) {
        final request = FriendRequestModel(
          id: _uuid.v4(),
          senderId: currenUserId,
          receiverId: user.id,
          createdAt: DateTime.now(),
        );
        _userRelationships[user.id] = UserRelationshipStatus.friendRequestSent;
        await _firestoreService.sendFriendRequest(request);
        Get.snackbar('Success', "Friend Request Send To ${user.displayName} ");
      }
    } catch (e) {
      _userRelationships[user.id] = UserRelationshipStatus.none;
      _error.value = e.toString();
      print("Error sending friend Request !");
      Get.snackbar('Error', "Failed to send friend request");
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> cancelFriendRequest(UserModel user) async {
    try {
      _isLoading.value = true;
      final currentUserId = _authController.user?.uid;
      if (currentUserId != null) {
        final request = _sentRequests.firstWhereOrNull(
          (r) =>
              r.receiverId == user.id &&
              r.status == FriendRequestStatus.pending,
        );
        if (request != null) {
          _userRelationships[user.id] = UserRelationshipStatus.none;
          await _firestoreService.cancelFriendRequest(request.id);
          Get.snackbar('Success', "Friend Request Cancelled");
        }
      }
    } catch (e) {
      _userRelationships[user.id] = UserRelationshipStatus.friendRequestSent;
      _error.value = e.toString();
      print("Error cancelling friend Request !");
      Get.snackbar('Error', "Failed to cancel friend request");
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> acceptFriendRequest(UserModel user) async {
    try {
      _isLoading.value = true;
      final currentUserId = _authController.user?.uid;
      if (currentUserId != null) {
        final request = _receivedRequests.firstWhereOrNull(
          (r) =>
              r.senderId == user.id && r.status == FriendRequestStatus.pending,
        );
        if (request != null) {
          _userRelationships[user.id] = UserRelationshipStatus.friends;
          await _firestoreService.respondToFriendRequest(
            request.id,
            FriendRequestStatus.accepted,
          );
          Get.snackbar("Success", "Friend Request Accepted");
        }
      }
    } catch (e) {
      _userRelationships[user.id] =
          UserRelationshipStatus.friendRequestReceived;
      _error.value = e.toString();
      print("Error accepting friend Request !");
      Get.snackbar('Error', "Failed to accept friend request");
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> declineFriendRequest(UserModel user) async {
    try {
      _isLoading.value = true;
      final currentUserId = _authController.user?.uid;
      if (currentUserId != null) {
        final request = _receivedRequests.firstWhereOrNull(
          (r) =>
              r.senderId == user.id && r.status == FriendRequestStatus.pending,
        );
        if (request != null) {
          _userRelationships[user.id] = UserRelationshipStatus.none;
          await _firestoreService.respondToFriendRequest(
            request.id,
            FriendRequestStatus.declined,
          );
          Get.snackbar("Success", "Friend Request Declined");
        }
      }
    } catch (e) {
      _userRelationships[user.id] =
          UserRelationshipStatus.friendRequestReceived;
      _error.value = e.toString();
      print("Error declining friend Request !");
      Get.snackbar('Error', "Failed to decline friend request");
    } finally {
      _isLoading.value = false;
    }
  }

  Future<void> startChat(UserModel user) async {
    try {
      _isLoading.value = true;
      final currentUserId = _authController.user?.uid;
      if (currentUserId != null) {
        final relationship =
            _userRelationships[user.id] ?? UserRelationshipStatus.none;
        if (relationship != UserRelationshipStatus.friends) {
          Get.snackbar(
            'Info',
            "You can only chat with friend. Please send to request first",
          );
          return;
        }
        final chatId = await _firestoreService.createOrGetChat(
          currentUserId,
          user.id,
        );
        Get.toNamed(
          AppRoutes.chat,
          arguments: {'chatId': chatId, 'otherUser': user},
        );
      }
    } catch (e) {
      _error.value = e.toString();
      print("Error starting chat : $e");
      Get.snackbar('Error', "Faile to start chat");
    } finally {
      _isLoading.value = false;
    }
  }

  UserRelationshipStatus getUserRelationshipStatus(String userId) {
    return _userRelationships[userId] ?? UserRelationshipStatus.none;
  }

  String getRelationshipButtonText(UserRelationshipStatus status) {
    switch (status) {
      case UserRelationshipStatus.none:
        return 'App Friend';

      case UserRelationshipStatus.friendRequestSent:
        return 'Request sent';
      case UserRelationshipStatus.friendRequestReceived:
        return 'Accept Request';
      case UserRelationshipStatus.friends:
        return 'Message';
      case UserRelationshipStatus.blocked:
        return 'Blocked';
    }
  }
}
