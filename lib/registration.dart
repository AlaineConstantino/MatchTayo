import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

// ───────────────── THEME COLORS ─────────────────
const Color rose = Color(0xFFE94057);
const Color coral = Color(0xFFFF6B6B);
const Color cream = Color(0xFFFFF9F8);
const Color dark = Color(0xFF1E1E2D);
const Color grey = Color(0xFF8B8BA5);
const Color inputBg = Color(0xFFF8F4F4);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage>
    with SingleTickerProviderStateMixin {

  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final ageController = TextEditingController();
  final locationController = TextEditingController();
  final bioController = TextEditingController();
  final opmController = TextEditingController();
  final dateController = TextEditingController();

  String gender = 'Male';
  String interestedIn = 'Female';
  String relationshipGoal = 'Serious Relationship';

  String coffeeOrMilktea = 'Coffee';
  String beachOrMountains = 'Beach';
  String loveLanguage = 'Quality Time';

  bool isLoading = false;
  bool hidePassword = true;
  bool hideConfirmPassword = true;

  File? _imageFile;
  final _picker = ImagePicker();

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, .08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();

    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    ageController.dispose();
    locationController.dispose();
    bioController.dispose();
    opmController.dispose();
    dateController.dispose();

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      extendBodyBehindAppBar: true,

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsets.all(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(100),
            onTap: () => Navigator.pop(context),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(.95),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: rose,
              ),
            ),
          ),
        ),
      ),

      body: Stack(
        children: [

          Positioned(
            top: -120,
            right: -90,
            child: _Blob(
              size: 300,
              color: rose.withOpacity(.08),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -90,
            child: _Blob(
              size: 260,
              color: coral.withOpacity(.08),
            ),
          ),

          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 10,
                  ),

                  child: Form(
                    key: _formKey,

                    child: Column(
                      children: [

                        const SizedBox(height: 8),

                        GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 120,
                            height: 120,

                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [rose, coral],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              image: _imageFile != null 
                                ? DecorationImage(image: FileImage(_imageFile!), fit: BoxFit.cover)
                                : null,

                              boxShadow: [
                                BoxShadow(
                                  color: rose.withOpacity(.35),
                                  blurRadius: 25,
                                  offset: const Offset(0, 12),
                                ),
                              ],
                            ),

                            child: _imageFile == null ? const Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 60,
                                ),
                                Positioned(
                                  bottom: 10,
                                  right: 10,
                                  child: Icon(Icons.add_a_photo, color: Colors.white, size: 24),
                                )
                              ],
                            ) : null,
                          ),
                        ),

                        const SizedBox(height: 22),

                        ShaderMask(
                          shaderCallback: (bounds) {
                            return const LinearGradient(
                              colors: [rose, coral],
                            ).createShader(bounds);
                          },

                          child: const Text(
                            "MatchTayo",
                            style: TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              letterSpacing: -1,
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        const Text(
                          "Find genuine Filipino connections 💕",
                          style: TextStyle(
                            color: grey,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        const SizedBox(height: 30),

                        Container(
                          padding: const EdgeInsets.all(28),

                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),

                            boxShadow: [
                              BoxShadow(
                                color: rose.withOpacity(.08),
                                blurRadius: 35,
                                offset: const Offset(0, 15),
                              ),
                            ],
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              const _SectionTitle("PERSONAL INFO"),

                              const SizedBox(height: 18),

                              _buildField(
                                controller: nameController,
                                hint: "Full Name",
                                icon: Icons.person_outline_rounded,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return "Enter your name";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 16),

                              Row(
                                children: [

                                  Expanded(
                                    child: _buildField(
                                      controller: ageController,
                                      hint: "Age",
                                      icon: Icons.cake_outlined,
                                      keyboard: TextInputType.number,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) return "Required";
                                        if (int.tryParse(value) == null) return "Invalid";
                                        return null;
                                      },
                                    ),
                                  ),

                                  const SizedBox(width: 14),

                                  Expanded(
                                    child: _buildField(
                                      controller: locationController,
                                      hint: "City",
                                      icon: Icons.location_on_outlined,
                                      validator: (value) => value!.isEmpty ? "Required" : null,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),

                              _buildDropdown(
                                title: "Gender",
                                value: gender,
                                icon: Icons.wc_rounded,
                                items: const [
                                  'Male',
                                  'Female',
                                  'Other',
                                ],
                                onChanged: (v) {
                                  setState(() => gender = v!);
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildDropdown(
                                title: "Interested In",
                                value: interestedIn,
                                icon: Icons.favorite_outline_rounded,
                                items: const [
                                  'Male',
                                  'Female',
                                  'Everyone',
                                ],
                                onChanged: (v) {
                                  setState(() => interestedIn = v!);
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildDropdown(
                                title: "Relationship Goal",
                                value: relationshipGoal,
                                icon: Icons.auto_awesome_rounded,
                                items: const [
                                  'Serious Relationship',
                                  'Friendship',
                                  'Casual Dating',
                                  'Study Buddy',
                                ],
                                onChanged: (v) {
                                  setState(() {
                                    relationshipGoal = v!;
                                  });
                                },
                              ),

                              const SizedBox(height: 26),

                              const _SectionDivider(),

                              const SizedBox(height: 24),

                              const _SectionTitle("FILIPINO VIBES 🇵🇭"),

                              const SizedBox(height: 18),

                              _buildDropdown(
                                title: "Coffee or Milktea",
                                value: coffeeOrMilktea,
                                icon: Icons.local_cafe_rounded,
                                items: const [
                                  'Coffee',
                                  'Milktea',
                                  'Both',
                                ],
                                onChanged: (v) {
                                  setState(() {
                                    coffeeOrMilktea = v!;
                                  });
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildDropdown(
                                title: "Beach or Mountains",
                                value: beachOrMountains,
                                icon: Icons.landscape_rounded,
                                items: const [
                                  'Beach',
                                  'Mountains',
                                  'Both',
                                ],
                                onChanged: (v) {
                                  setState(() {
                                    beachOrMountains = v!;
                                  });
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildDropdown(
                                title: "Love Language",
                                value: loveLanguage,
                                icon: Icons.favorite_border_rounded,
                                items: const [
                                  'Words of Affirmation',
                                  'Acts of Service',
                                  'Receiving Gifts',
                                  'Quality Time',
                                  'Physical Touch',
                                ],
                                onChanged: (v) {
                                  setState(() {
                                    loveLanguage = v!;
                                  });
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildField(
                                controller: opmController,
                                hint: "Favorite OPM Song/Artist",
                                icon: Icons.music_note_rounded,
                                validator: (value) => value!.isEmpty ? "Tell us your vibe!" : null,
                              ),

                              const SizedBox(height: 16),

                              _buildField(
                                controller: dateController,
                                hint: "Ideal First Date",
                                icon: Icons.restaurant_rounded,
                              ),

                              const SizedBox(height: 26),

                              const _SectionDivider(),

                              const SizedBox(height: 24),

                              const _SectionTitle("ACCOUNT"),

                              const SizedBox(height: 18),

                              _buildField(
                                controller: emailController,
                                hint: "Email Address",
                                icon: Icons.email_outlined,
                                keyboard: TextInputType.emailAddress,
                                validator: (value) {
                                  if (value == null ||
                                      !value.contains("@")) {
                                    return "Invalid email";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildField(
                                controller: passwordController,
                                hint: "Password",
                                icon: Icons.lock_outline_rounded,
                                obscure: hidePassword,
                                isPassword: true,
                                onTogglePassword: () {
                                  setState(() {
                                    hidePassword = !hidePassword;
                                  });
                                },
                                validator: (value) {
                                  if (value == null ||
                                      value.length < 6) {
                                    return "Minimum 6 characters";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 16),

                              _buildField(
                                controller:
                                confirmPasswordController,
                                hint: "Confirm Password",
                                icon: Icons.lock_reset_rounded,
                                obscure: hideConfirmPassword,
                                isPassword: true,
                                onTogglePassword: () {
                                  setState(() {
                                    hideConfirmPassword =
                                    !hideConfirmPassword;
                                  });
                                },
                                validator: (value) {
                                  if (value !=
                                      passwordController.text) {
                                    return "Passwords do not match";
                                  }
                                  return null;
                                },
                              ),

                              const SizedBox(height: 26),

                              const _SectionDivider(),

                              const SizedBox(height: 24),

                              const _SectionTitle("ABOUT YOU"),

                              const SizedBox(height: 18),

                              _buildField(
                                controller: bioController,
                                hint: "Tell something about yourself...",
                                icon: Icons.edit_note_rounded,
                                lines: 4,
                                validator: (v) => v!.length < 10 ? "Bio too short" : null,
                              ),

                              const SizedBox(height: 32),

                              SizedBox(
                                width: double.infinity,
                                height: 60,

                                child: ElevatedButton(
                                  onPressed:
                                  isLoading ? null : _register,

                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: rose,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(20),
                                    ),
                                  ),

                                  child: isLoading
                                      ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child:
                                    CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2.2,
                                    ),
                                  )
                                      : const Row(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    children: [

                                      Icon(
                                        Icons.favorite_rounded,
                                        color: Colors.white,
                                      ),

                                      SizedBox(width: 10),

                                      Text(
                                        "CREATE ACCOUNT",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight:
                                          FontWeight.w800,
                                          letterSpacing: 1,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              const Center(
                                child: Text(
                                  "By joining MatchTayo, you agree to our Terms & Privacy Policy",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: grey,
                                    fontSize: 11.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    bool isPassword = false,
    int lines = 1,
    TextInputType keyboard = TextInputType.text,
    VoidCallback? onTogglePassword,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      maxLines: obscure ? 1 : lines,
      keyboardType: keyboard,
      validator: validator,

      style: const TextStyle(
        color: dark,
        fontWeight: FontWeight.w600,
      ),

      decoration: InputDecoration(
        hintText: hint,

        hintStyle: TextStyle(
          color: grey.withOpacity(.7),
        ),

        prefixIcon: Icon(
          icon,
          color: rose.withOpacity(.8),
        ),

        suffixIcon: isPassword
            ? IconButton(
          onPressed: onTogglePassword,
          icon: Icon(
            obscure
                ? Icons.visibility_off_rounded
                : Icons.visibility_rounded,
            color: grey,
          ),
        )
            : null,

        filled: true,
        fillColor: inputBg,

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: rose.withOpacity(.08),
            width: 1.4,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(
            color: rose,
            width: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String title,
    required String value,
    required IconData icon,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      onChanged: onChanged,

      decoration: InputDecoration(
        labelText: title,

        labelStyle: const TextStyle(
          color: grey,
        ),

        prefixIcon: Icon(
          icon,
          color: rose.withOpacity(.8),
        ),

        filled: true,
        fillColor: inputBg,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),

      items: items.map((e) {
        return DropdownMenuItem(
          value: e,
          child: Text(e),
        );
      }).toList(),
    );
  }

  Future<String?> _uploadImage(String uid) async {
    if (_imageFile == null) return null;

    try {
      final ref = FirebaseStorage.instance.ref().child('user_profiles').child('$uid.jpg');
      await ref.putFile(_imageFile!);
      return await ref.getDownloadURL();
    } catch (e) {
      debugPrint("Upload error: $e");
      return null;
    }
  }

  Future<void> _register() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {

      UserCredential credential =
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      final String fullName = nameController.text.trim();
      
      String? imageUrl = await _uploadImage(credential.user!.uid);
      
      // Fallback to DiceBear if upload failed or no image selected
      imageUrl ??= "https://api.dicebear.com/7.x/avataaars/png?seed=${fullName.replaceAll(' ', '')}";

      await FirebaseFirestore.instance
          .collection("tbl_users")
          .doc(credential.user!.uid)
          .set({

        "user_id": credential.user!.uid,
        "name": fullName,
        "email": emailController.text.trim(),

        "profile_picture": imageUrl,

        "age": int.tryParse(ageController.text.trim()) ?? 18,

        "location": locationController.text.trim(),

        "gender": gender,

        "interested_in": interestedIn,

        "relationship_goal": relationshipGoal,

        "coffee_or_milktea": coffeeOrMilktea,

        "beach_or_mountains": beachOrMountains,

        "love_language": loveLanguage,

        "favorite_opm": opmController.text.trim(),

        "ideal_date": dateController.text.trim(),

        "bio": bioController.text.trim(),

        "verified": false,

        "online": true,

        "kilig_meter": (70 + (DateTime.now().millisecond % 30)),

        "createdAt": FieldValue.serverTimestamp(),
      });

      if (mounted) {

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: rose,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: const Text(
              "Welcome to MatchTayo 💕",
            ),
          ),
        );

        // Small delay to let the SnackBar be seen
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context);
        });
      }

    } on FirebaseAuthException catch (e) {

      String message = "Something went wrong";

      if (e.code == 'email-already-in-use') {
        message = "Email already exists";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email";
      } else if (e.code == 'weak-password') {
        message = "Weak password";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    } finally {

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
}

class _SectionTitle extends StatelessWidget {

  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {

    return Row(
      children: [

        Container(
          width: 4,
          height: 18,

          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [rose, coral],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),

        const SizedBox(width: 10),

        Text(
          title,
          style: const TextStyle(
            color: grey,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}

class _SectionDivider extends StatelessWidget {

  const _SectionDivider();

  @override
  Widget build(BuildContext context) {

    return Row(
      children: [

        Expanded(
          child: Divider(
            color: Colors.grey.withOpacity(.2),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Icon(
            Icons.favorite_rounded,
            size: 14,
            color: Colors.pink.withOpacity(.35),
          ),
        ),

        Expanded(
          child: Divider(
            color: Colors.grey.withOpacity(.2),
          ),
        ),
      ],
    );
  }
}

class _Blob extends StatelessWidget {

  final double size;
  final Color color;

  const _Blob({
    required this.size,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {

    return Container(
      width: size,
      height: size,

      decoration: BoxDecoration(
        color: color,

        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(size * .7),
          topRight: Radius.circular(size * .4),
          bottomLeft: Radius.circular(size * .5),
          bottomRight: Radius.circular(size * .8),
        ),
      ),
    );
  }
}
