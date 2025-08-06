import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vibebuy/core/constants/dimensions.dart';
import 'package:vibebuy/di/injection_container.dart';
import 'package:vibebuy/features/authentication/domain/entities/user.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_bloc.dart';
import 'package:vibebuy/features/authentication/presentation/bloc/auth_event.dart';
import 'package:vibebuy/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:vibebuy/features/profile/presentation/bloc/profile_event.dart';
import 'package:vibebuy/features/profile/presentation/bloc/profile_state.dart';

class EditProfilePage extends StatefulWidget {
  final UserEntity user;
  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.username);
    _emailController = TextEditingController(text: widget.user.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _submit(ProfileBloc profileBloc) {
    profileBloc.add(UpdateUserProfile(
      userId: widget.user.id,
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      imageFile: _imageFile,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ProfileBloc>(),
      child: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            context.read<AuthBloc>().add(const AuthStatusChecked());
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
            context.pop();
          }
          if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit Profile')),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.p16),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: _imageFile != null ? FileImage(_imageFile!) : (widget.user.photoUrl != null ? NetworkImage(widget.user.photoUrl!) : null) as ImageProvider?,
                      child: _imageFile == null && widget.user.photoUrl == null ? const Icon(Icons.camera_alt, size: 40) : null,
                    ),
                  ),
                  AppDimensions.verticalSpaceLarge,
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Username'),
                  ),
                  AppDimensions.verticalSpaceMedium,
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email'),
                    keyboardType: TextInputType.emailAddress,
                  ),
                  AppDimensions.verticalSpaceLarge,
                  ElevatedButton(
                    onPressed: state is ProfileLoading ? null : () => _submit(context.read<ProfileBloc>()),
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                    child: state is ProfileLoading ? const CircularProgressIndicator() : const Text('Save Changes'),
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}