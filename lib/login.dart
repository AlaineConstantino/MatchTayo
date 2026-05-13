import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'display.dart';
import 'registration.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _hidePassword = true;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const Color rose = Color(0xFFE94057);
  static const Color coral = Color(0xFFFF6B6B);
  static const Color cream = Color(0xFFFFF9F8);
  static const Color dark = Color(0xFF1E1E2D);
  static const Color grey = Color(0xFF8B8BA5);
  static const Color inputBg = Color(0xFFF8F4F4);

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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {

    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.trim().isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: rose,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Text(
            "Please fill in all fields",
          ),
        ),
      );

      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (mounted) {

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const DiscoveryPage(),
          ),
        );
      }

    } on FirebaseAuthException catch (e) {

      String message = "Login failed";

      if (e.code == 'user-not-found' || e.code == 'invalid-credential') {
        message = "No user found or incorrect password";
      } else if (e.code == 'wrong-password') {
        message = "Incorrect password";
      } else if (e.code == 'invalid-email') {
        message = "Invalid email address";
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            backgroundColor: rose,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            content: Text(message),
          ),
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
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: cream,

      body: Stack(
        children: [

          Positioned(
            top: -120,
            right: -100,
            child: _Blob(
              size: 300,
              color: rose.withOpacity(.08),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -80,
            child: _Blob(
              size: 250,
              color: coral.withOpacity(.08),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 26),

                child: FadeTransition(
                  opacity: _fadeAnimation,

                  child: SlideTransition(
                    position: _slideAnimation,

                    child: Column(
                      children: [

                        Container(
                          width: 100,
                          height: 100,

                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [rose, coral],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),

                            shape: BoxShape.circle,

                            boxShadow: [
                              BoxShadow(
                                color: rose.withOpacity(.35),
                                blurRadius: 28,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),

                          child: const Icon(
                            Icons.favorite_rounded,
                            color: Colors.white,
                            size: 48,
                          ),
                        ),

                        const SizedBox(height: 24),

                        ShaderMask(
                          shaderCallback: (bounds) {
                            return const LinearGradient(
                              colors: [rose, coral],
                            ).createShader(bounds);
                          },

                          child: const Text(
                            "MatchTayo",
                            style: TextStyle(
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1.2,
                              color: Colors.white,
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

                        const SizedBox(height: 45),

                        Container(
                          padding: const EdgeInsets.all(28),

                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(32),

                            boxShadow: [
                              BoxShadow(
                                color: rose.withOpacity(.08),
                                blurRadius: 35,
                                offset: const Offset(0, 14),
                              ),
                            ],
                          ),

                          child: Column(
                            children: [

                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Welcome Back",
                                  style: TextStyle(
                                    color: dark,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 6),

                              const Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  "Login to continue your journey",
                                  style: TextStyle(
                                    color: grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 28),

                              _buildField(
                                controller: _emailController,
                                hint: "Email Address",
                                icon: Icons.email_outlined,
                              ),

                              const SizedBox(height: 18),

                              _buildField(
                                controller: _passwordController,
                                hint: "Password",
                                icon: Icons.lock_outline_rounded,
                                obscure: _hidePassword,
                                isPassword: true,
                                onToggle: () {
                                  setState(() {
                                    _hidePassword = !_hidePassword;
                                  });
                                },
                              ),

                              const SizedBox(height: 14),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: () {},
                                  child: const Text(
                                    "Forgot Password?",
                                    style: TextStyle(
                                      color: rose,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              SizedBox(
                                width: double.infinity,
                                height: 58,

                                child: ElevatedButton(
                                  onPressed:
                                  _isLoading ? null : _signIn,

                                  style: ElevatedButton.styleFrom(
                                    elevation: 0,
                                    backgroundColor: rose,

                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(18),
                                    ),
                                  ),

                                  child: _isLoading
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
                                        "LOGIN",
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
                            ],
                          ),
                        ),

                        const SizedBox(height: 30),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            const Text(
                              "Don't have an account? ",
                              style: TextStyle(
                                color: grey,
                                fontSize: 14,
                              ),
                            ),

                            GestureDetector(
                              onTap: () {

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                    const RegisterPage(),
                                  ),
                                );
                              },

                              child: const Text(
                                "Register",
                                style: TextStyle(
                                  color: rose,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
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
    VoidCallback? onToggle,
  }) {

    return TextField(
      controller: controller,
      obscureText: obscure,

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
          onPressed: onToggle,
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
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),

        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(
            color: rose.withOpacity(.08),
            width: 1.4,
          ),
        ),

        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(
            color: rose,
            width: 1.6,
          ),
        ),
      ),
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
