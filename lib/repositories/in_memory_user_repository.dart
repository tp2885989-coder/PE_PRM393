import '../models/user.dart';
import 'user_repository.dart';

class InMemoryUserRepository implements UserRepository {
  InMemoryUserRepository._internal();
  static final InMemoryUserRepository instance = InMemoryUserRepository._internal();

  final List<UserModel> _users = <UserModel>[
    const UserModel(
      id: 1,
      fullName: 'Nguyễn Văn An',
      email: 'an.nguyen@gmail.com',
      avatar: 'assets/default_avatar.jpg',
    ),
    const UserModel(
      id: 2,
      fullName: 'Trần Thị Bình',
      email: 'binh.tran@gmail.com',
      avatar: 'assets/default_avatar.jpg',
    ),
  ];

  @override
  Future<List<UserModel>> getUsers() async {
    return List<UserModel>.from(_users);
  }

  @override
  Future<void> addUser(UserModel userToAdd) async {
    _users.add(userToAdd);
  }

  @override
  Future<void> updateUser(UserModel userToUpdate) async {
    final index = _users.indexWhere((existingUser) => existingUser.id == userToUpdate.id);
    if (index != -1) {
      _users[index] = userToUpdate;
    }
  }

  @override
  Future<void> deleteUser(int userIdToDelete) async {
    _users.removeWhere((existingUser) => existingUser.id == userIdToDelete);
  }
}
