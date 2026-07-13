import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user.dart';
import '../viewmodels/user_view_model.dart';
import '../widgets/avatar_image.dart';
import 'user_detail_screen.dart';

class UserListScreen extends ConsumerStatefulWidget {
  const UserListScreen({super.key});

  @override
  ConsumerState<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends ConsumerState<UserListScreen> {
  final _userFormKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _avatarController = TextEditingController();

  UserModel? _editingUser;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(userViewModelProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Manager', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _cancelUserEditing,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscapeOrientation = constraints.maxWidth >= constraints.maxHeight;

            if (isLandscapeOrientation) {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: SingleChildScrollView(child: _buildForm()),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 3,
                      child: _buildUserList(
                        users: userState.items,
                        isLandscape: isLandscapeOrientation,
                      ),
                    ),
                  ],
                ),
              );
            } else {
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: <Widget>[
                    _buildForm(),
                    const SizedBox(height: 12),
                    Expanded(
                      child: _buildUserList(
                        users: userState.items,
                        isLandscape: isLandscapeOrientation,
                      ),
                    ),
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _userFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Họ và tên',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            key: const Key('input_fullname'),
            controller: _fullNameController,
            decoration: const InputDecoration(
              hintText: 'Nhập họ và tên',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            validator: _validateFullNameInput,
          ),
          const SizedBox(height: 8),
          const Text(
            'Email',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            key: const Key('input_email'),
            controller: _emailController,
            decoration: const InputDecoration(
              hintText: 'example@gmail.com',
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            validator: _validateEmailInput,
          ),
          const SizedBox(height: 8),
          const Text(
            'Avatar',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          TextFormField(
            key: const Key('input_avatar'),
            controller: _avatarController,
            decoration: InputDecoration(
              hintText: 'Chọn ảnh',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: const Icon(Icons.image),
                onPressed: _showAvatarPicker,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            validator: _validateAvatarInput,
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: ElevatedButton(
                  key: const Key('btn_add_user'),
                  onPressed: _submitUserForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    _editingUser == null ? 'ADD USER' : 'UPDATE USER',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              if (_editingUser != null) ...<Widget>[
                const SizedBox(width: 8),
                OutlinedButton(
                  key: const Key('btn_cancel_edit'),
                  onPressed: _cancelUserEditing,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('CANCEL'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserList({
    required List<UserModel> users,
    required bool isLandscape,
  }) {
    final mediaQueryData = MediaQuery.of(context);
    final isTabletDevice = mediaQueryData.size.shortestSide >= 600;
    final gridCrossAxisCount = isTabletDevice ? 2 : (isLandscape ? 2 : 1);

    return GridView.builder(
      key: const Key('user_list'),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: gridCrossAxisCount,
        mainAxisExtent: 104,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: Key('user_item_${user.id}'),
            onTap: () => _navigateToUserDetail(user),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: () => _navigateToUserDetail(user),
                    child: AvatarImage(
                      key: Key('user_item_avatar_${user.id}'),
                      avatar: user.avatar,
                      radius: 22,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          user.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user.email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    key: Key('user_item_edit_${user.id}'),
                    icon: const Icon(Icons.edit),
                    onPressed: () => _initializeUserEditing(user),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Sửa',
                  ),
                  IconButton(
                    key: Key('user_item_delete_${user.id}'),
                    icon: const Icon(Icons.delete),
                    onPressed: () => _showDeleteConfirmationDialog(user),
                    visualDensity: VisualDensity.compact,
                    tooltip: 'Xoá',
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String? _validateFullNameInput(String? inputValue) {
    if (inputValue == null || inputValue.trim().isEmpty) {
      return 'Họ và tên không được để trống';
    }
    if (inputValue.trim().length < 2) {
      return 'Họ và tên tối thiểu 2 ký tự';
    }
    return null;
  }

  String? _validateEmailInput(String? inputValue) {
    if (inputValue == null || inputValue.trim().isEmpty) {
      return 'Email không đúng định dạng';
    }
    final emailValidationRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailValidationRegex.hasMatch(inputValue.trim())) {
      return 'Email không đúng định dạng';
    }
    return null;
  }

  String? _validateAvatarInput(String? inputValue) {
    if (inputValue == null || inputValue.trim().isEmpty) {
      return 'Vui lòng chọn ảnh đại diện';
    }
    return null;
  }

  void _showAvatarPicker() {
    final List<String> predefinedAvatarPaths = [
      defaultAvatarPath,
    ];

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Chọn ảnh đại diện',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.blue),
                title: const Text('Chọn ảnh từ thiết bị (Gallery)'),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickAvatarImageFromGallery();
                },
              ),
              const Divider(height: 1),
              const Padding(
                padding: EdgeInsets.only(left: 16, top: 12, bottom: 4),
                child: Text(
                  'Hoặc chọn từ ảnh mẫu',
                  style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: predefinedAvatarPaths.map((avatarPath) {
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _avatarController.text = avatarPath;
                        });
                        Navigator.pop(context);
                      },
                      child: AvatarImage(
                        avatar: avatarPath,
                        radius: 28,
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickAvatarImageFromGallery() async {
    try {
      final ImagePicker imagePicker = ImagePicker();
      final XFile? pickedImageFile = await imagePicker.pickImage(source: ImageSource.gallery);
      if (pickedImageFile != null) {
        setState(() {
          _avatarController.text = pickedImageFile.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    }
  }

  Future<void> _submitUserForm() async {
    if (_userFormKey.currentState == null) return;

    final isFormValid = _userFormKey.currentState!.validate();
    if (!isFormValid) {
      if (_editingUser != null) {
        setState(() {
          _fullNameController.clear();
          _avatarController.clear();
        });
      }
      return;
    }

    final fullName = _fullNameController.text.trim();
    final email = _emailController.text.trim();
    final avatar = _avatarController.text.trim();

    if (_editingUser == null) {
      await ref.read(userViewModelProvider.notifier).addUser(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
    } else {
      final modifiedUser = _editingUser!.copyWith(
        fullName: fullName,
        email: email,
        avatar: avatar,
      );
      await ref.read(userViewModelProvider.notifier).updateUser(modifiedUser);
    }

    setState(() {
      _editingUser = null;
      _userFormKey.currentState!.reset();
      _fullNameController.clear();
      _emailController.clear();
      _avatarController.clear();
    });
  }

  void _initializeUserEditing(UserModel userToEdit) {
    setState(() {
      _editingUser = userToEdit;
      _fullNameController.text = userToEdit.fullName;
      _emailController.text = userToEdit.email;
      _avatarController.text = userToEdit.avatar;
    });
  }

  void _cancelUserEditing() {
    setState(() {
      _editingUser = null;
      _userFormKey.currentState?.reset();
      _fullNameController.clear();
      _emailController.clear();
      _avatarController.clear();
    });
  }

  Future<void> _showDeleteConfirmationDialog(UserModel userToDelete) async {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          key: const Key('delete_confirm_dialog'),
          title: const Text('Xác nhận xoá'),
          content: Text('Bạn có chắc chắn muốn xoá người dùng ${userToDelete.fullName}?'),
          actions: <Widget>[
            TextButton(
              key: const Key('btn_cancel_delete'),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Huỷ'),
            ),
            TextButton(
              key: const Key('btn_confirm_delete'),
              onPressed: () {
                ref.read(userViewModelProvider.notifier).deleteUser(userToDelete.id);
                Navigator.of(context).pop();
              },
              child: const Text('Xoá'),
            ),
          ],
        );
      },
    );
  }

  void _navigateToUserDetail(UserModel selectedUser) {
    // TODO: Navigator.push sang UserDetailScreen(user: selectedUser).
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => UserDetailScreen(user: selectedUser),
      ),
    );
  }
}
