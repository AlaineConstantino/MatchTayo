import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class EditProfilePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfilePage({super.key, required this.userData});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bioController;
  late TextEditingController _locationController;
  late TextEditingController _ageController;
  late TextEditingController _picController;
  late TextEditingController _opmController;

  String _gender = 'Male';
  String _relationshipGoal = 'Serious Relationship';
  String _coffeeOrMilktea = 'Coffee';
  String _beachOrMountains = 'Beach';

  bool _isLoading = false;
  File? _imageFile;
  final _picker = ImagePicker();

  static const Color rose = Color(0xFFE94057);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color dark = Color(0xFF1E1E2D);
  static const Color inputBg = Color(0xFFF8F4F4);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.userData['name']);
    _bioController = TextEditingController(text: widget.userData['bio']);
    _locationController = TextEditingController(text: widget.userData['location']);
    _ageController = TextEditingController(text: widget.userData['age']?.toString());
    _picController = TextEditingController(text: widget.userData['profile_picture']);
    _opmController = TextEditingController(text: widget.userData['favorite_opm']);
    
    _gender = widget.userData['gender'] ?? 'Male';
    _relationshipGoal = widget.userData['relationship_goal'] ?? 'Serious Relationship';
    _coffeeOrMilktea = widget.userData['coffee_or_milktea'] ?? 'Coffee';
    _beachOrMountains = widget.userData['beach_or_mountains'] ?? 'Beach';
  }

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 50);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadImage(String uid) async {
    if (_imageFile == null) return _picController.text.trim();

    try {
      final ref = FirebaseStorage.instance.ref().child('user_profiles').child('$uid.jpg');
      await ref.putFile(_imageFile!);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Upload error: $e");
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    
    try {
      String? imageUrl = await _uploadImage(uid);
      if (imageUrl == null && _imageFile != null) {
         throw Exception("Failed to upload image");
      }

      await FirebaseFirestore.instance.collection("tbl_users").doc(uid).update({
        'name': _nameController.text.trim(),
        'bio': _bioController.text.trim(),
        'location': _locationController.text.trim(),
        'age': int.tryParse(_ageController.text.trim()) ?? 18,
        'profile_picture': imageUrl,
        'favorite_opm': _opmController.text.trim(),
        'gender': _gender,
        'relationship_goal': _relationshipGoal,
        'coffee_or_milktea': _coffeeOrMilktea,
        'beach_or_mountains': _beachOrMountains,
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Profile Updated! ✨"), 
            backgroundColor: rose,
            behavior: SnackBarBehavior.floating,
          )
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"))
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Edit Profile", style: TextStyle(color: dark, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close, color: dark),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _isLoading ? null : _saveProfile,
            child: _isLoading 
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: rose))
              : const Text("SAVE", style: TextStyle(color: rose, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 65,
                        backgroundColor: rose.withOpacity(0.1),
                        backgroundImage: _imageFile != null 
                            ? FileImage(_imageFile!) as ImageProvider
                            : NetworkImage(_picController.text.isEmpty 
                                ? 'https://api.dicebear.com/7.x/avataaars/png?seed=user' 
                                : _picController.text),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: const BoxDecoration(color: rose, shape: BoxShape.circle),
                          child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              
              _buildSectionTitle("BASIC INFORMATION"),
              _buildField(_nameController, "Full Name", Icons.person_outline),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(child: _buildField(_ageController, "Age", Icons.cake_outlined, keyboard: TextInputType.number)),
                  const SizedBox(width: 15),
                  Expanded(child: _buildField(_locationController, "Location", Icons.location_on_outlined)),
                ],
              ),
              const SizedBox(height: 15),
              _buildField(_picController, "Profile Picture URL (Optional)", Icons.link_rounded),
              const SizedBox(height: 15),
              _buildField(_bioController, "Bio", Icons.edit_note_rounded, lines: 4),
              
              const SizedBox(height: 30),
              _buildSectionTitle("MATCH PREFERENCES"),
              _buildDropdown("Relationship Goal", _relationshipGoal, [
                'Serious Relationship', 'Friendship', 'Casual Dating', 'Study Buddy'
              ], (v) => setState(() => _relationshipGoal = v!)),
              
              const SizedBox(height: 30),
              _buildSectionTitle("FILIPINO VIBE 🇵🇭"),
              _buildField(_opmController, "Favorite OPM Artist", Icons.music_note_rounded),
              const SizedBox(height: 15),
              _buildDropdown("Coffee or Milktea", _coffeeOrMilktea, ['Coffee', 'Milktea', 'Both'], (v) => setState(() => _coffeeOrMilktea = v!)),
              const SizedBox(height: 15),
              _buildDropdown("Beach or Mountains", _beachOrMountains, ['Beach', 'Mountains', 'Both'], (v) => setState(() => _beachOrMountains = v!)),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 5, bottom: 15),
      child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Colors.grey, letterSpacing: 1.5)),
    );
  }

  Widget _buildField(TextEditingController controller, String hint, IconData icon, {int lines = 1, TextInputType keyboard = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      maxLines: lines,
      keyboardType: keyboard,
      validator: (v) => v == null || v.isEmpty ? "Required" : null,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, color: rose.withOpacity(0.7)),
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: rose),
        filled: true,
        fillColor: inputBg,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      ),
    );
  }
}
