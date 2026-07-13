import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';
import '../repositories/in_memory_user_repository.dart';
import '../repositories/sqlite_user_repository.dart';
import '../repositories/user_repository.dart';

class UserState {
  final List<UserModel> items;
  final bool isLoading;

  const UserState({
    this.items = const <UserModel>[],
    this.isLoading = false,
  });

  UserState copyWith({
    List<UserModel>? items,
    bool? isLoading,
  }) {
    return UserState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class UserViewModel extends StateNotifier<UserState> {
  UserViewModel(this.repository) : super(const UserState(isLoading: true)) {
    loadUsers();
  }

  final UserRepository repository;

  Future<void> loadUsers() async {
    state = state.copyWith(isLoading: true);
    try {
      final users = await repository.getUsers();
      state = state.copyWith(items: users, isLoading: false);
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> addUser({
    required String fullName,
    required String email,
    required String avatar,
  }) async {
    int nextId = 1;
    if (state.items.isNotEmpty) {
      nextId = state.items
              .map((user) => user.id)
              .reduce((maxValue, currentElement) => maxValue > currentElement ? maxValue : currentElement) +
          1;
    }
    
    final newUser = UserModel(
      id: nextId,
      fullName: fullName,
      email: email,
      avatar: avatar,
    );

    await repository.addUser(newUser);
    state = state.copyWith(items: <UserModel>[...state.items, newUser]);
  }

  Future<void> updateUser(UserModel userToUpdate) async {
    await repository.updateUser(userToUpdate);
    final updatedItemsList = state.items.map((existingUser) => existingUser.id == userToUpdate.id ? userToUpdate : existingUser).toList();
    state = state.copyWith(items: updatedItemsList);
  }

  Future<void> deleteUser(int userIdToDelete) async {
    await repository.deleteUser(userIdToDelete);
    final remainingItemsList = state.items.where((existingUser) => existingUser.id != userIdToDelete).toList();
    state = state.copyWith(items: remainingItemsList);
  }
}

final userRepositoryProvider = Provider<UserRepository>((ref) {
  if (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS)) {
    return InMemoryUserRepository.instance;
  }
  return SqliteUserRepository();
});

final userViewModelProvider =
    StateNotifierProvider<UserViewModel, UserState>((ref) {
  return UserViewModel(ref.watch(userRepositoryProvider));
});
