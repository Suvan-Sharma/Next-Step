import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/google_auth_service.dart';
import '../services/session_service.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late final VideoPlayerController _controller;
  bool _initialized = false;
  bool _googleLoading = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/Logo_02.mp4')
      ..setLooping(true)
      ..initialize().then((_) {
        setState(() {
          _initialized = true;
        });
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Center the main content vertically
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Logo video without box, on white background
                      _logoVideo(),
                      const SizedBox(height: 24),
                      const Text(
                        'Welcome Back',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          letterSpacing: -0.4,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Choose how you\'d like to log in',
                        style: TextStyle(color: Color(0xFF6B7280), fontSize: 16),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 28),
                      _socialButton(
                        'Continue with Google',
                        'assets/icons/google.svg',
                        onTap: _googleLoading ? null : _handleGoogleLogin,
                        loading: _googleLoading,
                      ),
                      const SizedBox(height: 18),
                      _socialButton(
                        'Continue with Apple',
                        'assets/icons/apple.svg',
                        onTap: null, // non-functional for now
                      ),
                      const SizedBox(height: 18),
                      _emailButton(context),
                    ],
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Text(
                    'By continuing, you agree to our Terms of Use and\nconfirm that you\'ve read our Privacy Policy.',
                    style: const TextStyle(color: Color(0xFF7C838C), fontSize: 14, height: 1.5),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

Widget _logoVideo() {
  if (!_initialized) return const SizedBox(height: 180);

  return SizedBox(
    height: 230,
    width: double.infinity,
    child: ClipRect(
      child: FittedBox(
        fit: BoxFit.cover, // fills the container
        alignment: Alignment.center,
        child: SizedBox(
          width: _controller.value.size.width,
          height: _controller.value.size.height,
          child: VideoPlayer(_controller),
        ),
      ),
    ),
  );
}


  Widget _socialButton(String text, String iconPath, {VoidCallback? onTap, bool loading = false}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE9ECEF), width: 1.2),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                SvgPicture.asset(iconPath, height: 22, width: 22),
              const SizedBox(width: 12),
              Text(
                text,
                style: TextStyle(
                  color: onTap == null ? Colors.black45 : Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleGoogleLogin() async {
    setState(() {
      _googleLoading = true;
    });

    try {
      // Clear any cached session so chooser appears
      await GoogleAuthService.prepareFreshSignIn();
      final profile = await GoogleAuthService.signInWithGoogle();
      if (profile == null) {
        setState(() {
          _googleLoading = false;
        });
        return; // cancelled or failed
      }

      print('Google login successful: ${profile.email}');
      
      final prefs = await SharedPreferences.getInstance();
      final String? previousEmail = prefs.getString('email');
      
      // If different Google account is used, clear all user data
      if (previousEmail != null && previousEmail != profile.email) {
        print('Different Google account detected, clearing user data');
        await prefs.clear();
      }
      
      await prefs.setBool('loggedIn', true);
      await prefs.setString('loginProvider', 'google');
      await prefs.setString('email', profile.email);
      if ((profile.displayName ?? '').isNotEmpty) {
        await prefs.setString('name', profile.displayName!);
      }

      final complete = SessionService.isProfileCompleteSync(prefs);
      print('Profile complete: $complete');
      
      if (!mounted) return;
      
      if (complete) {
        print('Navigating to /home');
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        print('Navigating to /register');
        Navigator.pushReplacementNamed(context, '/register');
      }
    } catch (e) {
      print('Google login error: $e');
      setState(() {
        _googleLoading = false;
      });
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Google sign-in failed: $e')),
        );
      }
    }
  }

  Widget _emailButton(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF1976FF),
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.pushNamed(context, '/login'),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.mail_outline, color: Colors.white),
              SizedBox(width: 12),
              Text(
                'Continue with Email',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
