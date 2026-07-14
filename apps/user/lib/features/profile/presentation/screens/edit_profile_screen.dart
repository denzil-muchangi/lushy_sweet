import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared/shared.dart';
import '../../../../logic/providers/user_provider.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final SharedStorageService _storageService = SharedStorageService();
  TextEditingController _nameController = TextEditingController();
  TextEditingController _usernameController = TextEditingController();
  TextEditingController _stageNameController = TextEditingController(); // NEW
  TextEditingController _ageController = TextEditingController();
  TextEditingController _locationController = TextEditingController();
  TextEditingController _phoneNumberController = TextEditingController();
  TextEditingController _bioController = TextEditingController();
  TextEditingController _escortBioController = TextEditingController(); // NEW
  String? _selectedGender;
  bool _isLoading = false;
  
  XFile? _newProfileImage;
  XFile? _newEscortImage;
  bool _useSamePhoto = true;

  final List<String> _genders = ['Male', 'Female', 'Non-binary', 'Prefer not to say'];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    final user = context.read<UserProvider>().userModel;
    if (user != null) {
      _nameController.text = '${user.firstName ?? ''} ${user.lastName ?? ''}'.trim();
      _usernameController.text = user.username ?? '';
      _stageNameController.text = user.professionalProfile?['details']?['Name'] ?? ''; // NEW
      _ageController.text = user.age?.toString() ?? '';
      _locationController.text = user.location ?? '';
      _phoneNumberController.text = user.phoneNumber ?? '';
      _bioController.text = user.bio ?? '';
      _escortBioController.text = user.professionalProfile?['details']?['Bio'] ?? user.bio ?? ''; // NEW
      _selectedGender = user.gender;
      _useSamePhoto = user.escortPhotoUrl == null || user.escortPhotoUrl == user.photoUrl;
      
      if (_selectedGender != null && !_genders.contains(_selectedGender)) {
        _genders.add(_selectedGender!);
      }
    }
  }

  Future<void> _pickImage(bool isEscort) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1080,
      maxHeight: 1080,
    );
    if (image != null) {
      setState(() {
        if (isEscort) {
          _newEscortImage = image;
        } else {
          _newProfileImage = image;
        }
      });
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    try {
      final userProvider = context.read<UserProvider>();
      final user = userProvider.userModel;
      if (user == null) return;

      String? photoUrl = user.photoUrl;
      String? escortPhotoUrl = user.escortPhotoUrl;

      if (_newProfileImage != null) {
        photoUrl = await _storageService.uploadImage(_newProfileImage!, 'profiles/${user.uid}');
      }

      if (_useSamePhoto) {
        escortPhotoUrl = photoUrl;
      } else if (_newEscortImage != null) {
        escortPhotoUrl = await _storageService.uploadImage(_newEscortImage!, 'profiles/${user.uid}/escort');
      }

      final names = _nameController.text.trim().split(' ');
      final firstName = names.isNotEmpty ? names[0] : '';
      final lastName = names.length > 1 ? names.sublist(1).join(' ') : '';

      // Update Professional Profile if escort
      Map<String, dynamic>? professionalProfile = user.professionalProfile;
      if (user.role == 'escort' || _stageNameController.text.isNotEmpty) {
        professionalProfile = Map<String, dynamic>.from(user.professionalProfile ?? {});
        final details = Map<String, dynamic>.from(professionalProfile['details'] ?? {});
        details['Name'] = _stageNameController.text.trim();
        details['Bio'] = _escortBioController.text.trim();
        // Ensure the ad/public info doesn't mix with private info
        professionalProfile['details'] = details;
      }

      await userProvider.updateProfile(
        firstName: firstName, // Real Name
        lastName: lastName,   // Real Name
        username: _usernameController.text.trim(), // Handle/Username
        age: int.tryParse(_ageController.text),
        gender: _selectedGender,
        location: _locationController.text.trim(),
        phoneNumber: _phoneNumberController.text.trim(),
        bio: _bioController.text.trim(),
        photoUrl: photoUrl,
        escortPhotoUrl: escortPhotoUrl,
        professionalProfile: professionalProfile,
      );

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final user = userProvider.userModel;
        
        // Update controllers if they are currently empty but the user data has arrived
        if (user != null && _usernameController.text.isEmpty && user.username != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) setState(() => _initializeData());
          });
        }
        
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              'EDIT PROFILE',
              style: GoogleFonts.cinzel(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            actions: [
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.only(right: 16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              else
                TextButton(
                  onPressed: _saveProfile,
                  child: const Text('SAVE', style: TextStyle(color: Color(0xFFE2B259), fontWeight: FontWeight.bold)),
                ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (user?.role == 'escort') ...[
                  Text(
                    'ESCORT IDENTITY (Public)',
                    style: GoogleFonts.cinzel(
                      color: const Color(0xFFE2B259),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Divider(color: Color(0xFFE2B259)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text('Client Photo', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 8),
                          _ProfileImagePicker(
                            photoUrl: _newProfileImage?.path ?? user?.photoUrl,
                            displayName: user?.displayName,
                            onTap: () => _pickImage(false),
                            isLocal: _newProfileImage != null,
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Text('Escort Photo', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          const SizedBox(height: 8),
                          _ProfileImagePicker(
                            photoUrl: _useSamePhoto 
                              ? (_newProfileImage?.path ?? user?.photoUrl)
                              : (_newEscortImage?.path ?? user?.escortPhotoUrl),
                            displayName: _stageNameController.text.isNotEmpty ? _stageNameController.text : user?.displayName,
                            onTap: _useSamePhoto ? null : () => _pickImage(true),
                            isLocal: _useSamePhoto ? (_newProfileImage != null) : (_newEscortImage != null),
                            opacity: _useSamePhoto ? 0.5 : 1.0,
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: const Text('Use same photo for both', style: TextStyle(color: Colors.white, fontSize: 14)),
                    value: _useSamePhoto,
                    onChanged: (val) => setState(() => _useSamePhoto = val),
                    activeColor: const Color(0xFFE2B259),
                  ),
                  _EditField(label: 'Stage Name', controller: _stageNameController, hintText: 'Your professional name'),
                  _EditField(label: 'Escort Bio', controller: _escortBioController, maxLines: 3),
                  const SizedBox(height: 32),
                  Text(
                    'PRIVATE IDENTITY',
                    style: GoogleFonts.cinzel(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const Divider(color: Colors.white10),
                  const SizedBox(height: 16),
                ] else ...[
                  _ProfileImagePicker(
                    photoUrl: _newProfileImage?.path ?? user?.photoUrl,
                    displayName: user?.displayName,
                    onTap: () => _pickImage(false),
                    isLocal: _newProfileImage != null,
                  ),
                  const SizedBox(height: 32),
                ],
                _EditField(label: 'Full Name', controller: _nameController),
                _EditField(label: 'Username', controller: _usernameController),
                _EditField(
                  label: 'Email',
                  initialValue: user?.email ?? '',
                  enabled: false,
                  keyboardType: TextInputType.emailAddress,
                ),
                _EditField(
                  label: 'Phone Number (Optional)',
                  controller: _phoneNumberController,
                  keyboardType: TextInputType.phone,
                ),
                Row(
                  children: [
                    Expanded(
                      child: _EditField(
                        label: 'Age',
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Gender',
                            style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: _selectedGender,
                            items: _genders.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(),
                            onChanged: (val) => setState(() => _selectedGender = val),
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: const Color(0xFF1A1A1D),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
                _EditField(
                  label: 'Location (Auto-detected)',
                  controller: _locationController,
                  enabled: false,
                ),
                _EditField(label: 'Bio', controller: _bioController, maxLines: 3),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ProfileImagePicker extends StatelessWidget {
  final String? photoUrl;
  final String? displayName;
  final VoidCallback? onTap;
  final bool isLocal;
  final double opacity;

  const _ProfileImagePicker({
    this.photoUrl,
    this.displayName,
    this.onTap,
    this.isLocal = false,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;
    if (photoUrl != null && photoUrl!.isNotEmpty) {
      if (isLocal && !kIsWeb) {
        imageProvider = FileImage(File(photoUrl!));
      } else {
        imageProvider = NetworkImage(photoUrl!);
      }
    } else {
      final placeholder = 'https://ui-avatars.com/api/?name=${(displayName ?? 'User').replaceAll(' ', '+')}&background=E2B259&color=000';
      imageProvider = NetworkImage(placeholder);
    }

    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: opacity,
          child: Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundImage: imageProvider,
                backgroundColor: const Color(0xFF1A1A1D),
              ),
              if (onTap != null)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE2B259),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.camera_alt, color: Colors.black, size: 20),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final String? hintText;
  final int maxLines;
  final TextInputType keyboardType;
  final bool enabled;

  const _EditField({
    required this.label,
    this.controller,
    this.initialValue,
    this.hintText,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextFormField(
            controller: controller,
            initialValue: initialValue,
            maxLines: maxLines,
            keyboardType: keyboardType,
            enabled: enabled,
            style: TextStyle(color: enabled ? Colors.white : Colors.grey),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1A1A1D),
              hintText: hintText,
              hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
