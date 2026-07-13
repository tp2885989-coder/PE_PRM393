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
              .map((u) => u.id)
              .reduce((val, element) => val > element ? val : element) +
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

  Future<void> updateUser(UserModel user) async {
    await repository.updateUser(user);
    final newItems = state.items.map((u) => u.id == user.id ? user : u).toList();
    state = state.copyWith(items: newItems);
  }

  Future<void> deleteUser(int id) async {
    await repository.deleteUser(id);
    final newItems = state.items.where((u) => u.id != id).toList();
    state = state.copyWith(items: newItems);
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
