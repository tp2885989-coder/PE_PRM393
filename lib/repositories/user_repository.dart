import '../models/user.dart';

abstract class UserRepository {
  Future<List<UserModel>> getUsers();

  Future<void> addUser(UserModel userToAdd);

  Future<void> updateUser(UserModel userToUpdate);

  Future<void> deleteUser(int userIdToDelete);
}
