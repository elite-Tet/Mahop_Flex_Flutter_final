import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../widgets/board.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../models/user.dart';
import '../../services/auth_service.dart';
import '../../data/database/database_helper.dart';

class UserSetting extends StatefulWidget {
  const UserSetting({super.key});

  @override
  State<UserSetting> createState() => _UserSettingState();
}

class _UserSettingState extends State<UserSetting> {
  late TextEditingController _usernameController;
  File? _selectedImage;
  late User _currentUser;
  bool _isLoading = true;
  late DatabaseHelper _dbHelper;
  late AuthService _authService;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _dbHelper = DatabaseHelper.instance;
    _authService = AuthService.instance;
    _loadCurrentUser();
  }

  Future<void> _loadCurrentUser() async {
    try {
      final userId = await _authService.getCurrentUserId();
      if (userId != null) {
        final user = await _dbHelper.getUserById(userId);
        if (user != null) {
          setState(() {
            _currentUser = user;
            _usernameController.text = user.username;
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      print('Error loading user: $e');
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? image = await picker.pickImage(source: ImageSource.gallery);

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      print('Error picking image: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking image: $e')));
      }
    }
  }

  Future<void> _saveChanges() async {
    if (_usernameController.text.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a username')),
        );
      }
      return;
    }

    try {
      String? imagePath = _currentUser.profileImage;

      // Save image to local storage if selected
      if (_selectedImage != null) {
        imagePath = await _saveImageToLocal(_selectedImage!);
      }

      // Create updated user object
      final updatedUser = User(
        id: _currentUser.id,
        username: _usernameController.text,
        email: _currentUser.email,
        passwordHash: _currentUser.passwordHash,
        profileImage: imagePath,
      );

      // Save to database
      await _dbHelper.updateUser(updatedUser);

      setState(() {
        _currentUser = updatedUser;
        _selectedImage = null;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      print('Error saving changes: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving changes: $e')));
      }
    }
  }

  Future<String> _saveImageToLocal(File imageFile) async {
    try {
      // Get app documents directory
      final Directory appDir = Directory.systemTemp;
      final String fileName = 'profile_${_currentUser.id}.png';
      final File newImage = await imageFile.copy('${appDir.path}/$fileName');
      return newImage.path;
    } catch (e) {
      throw Exception('Error saving image: $e');
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = _selectedImage != null
        ? FileImage(_selectedImage!)
        : (_currentUser.profileImage?.isNotEmpty ?? false)
            ? FileImage(File(_currentUser.profileImage!))
            : null;

    return SafeArea(
      bottom: false,
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                Text('Profile', style: AppText.display(36)),
                const SizedBox(height: 18),
                BoardPanel(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          CircleAvatar(
                            radius: 34,
                            backgroundColor: AppColors.slat,
                            backgroundImage: avatar as ImageProvider?,
                            child: avatar == null
                                ? Text(
                                    _currentUser.username.isEmpty ? '?' : _currentUser.username[0].toUpperCase(),
                                    style: AppText.display(28, color: AppColors.dim),
                                  )
                                : null,
                          ),
                          Positioned(
                            right: -6,
                            bottom: -6,
                            child: IconButton.filled(
                              onPressed: _pickImage,
                              tooltip: 'Change photo',
                              iconSize: 16,
                              constraints: const BoxConstraints.tightFor(width: 32, height: 32),
                              padding: EdgeInsets.zero,
                              icon: const Icon(Icons.camera_alt),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_currentUser.username, style: AppText.display(24), overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 2),
                            Text(_currentUser.email, style: const TextStyle(color: AppColors.dim), overflow: TextOverflow.ellipsis),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const SectionLabel('Username'),
                const SizedBox(height: 8),
                TextField(
                  controller: _usernameController,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(hintText: 'Enter your username'),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _saveChanges, child: const Text('Save changes')),
                const SizedBox(height: 28),
                const SectionLabel('Account'),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () async {
                    await _authService.logout();
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil('/welcome', (route) => false);
                  },
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
                  icon: const Icon(Icons.logout),
                  label: const Text('Sign out'),
                ),
              ],
            ),
    );
  }
}
