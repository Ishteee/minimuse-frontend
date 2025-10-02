import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:minimuse_frontend/screens/listener_home_screen.dart';
import 'package:minimuse_frontend/theme/constants.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/user_provider.dart';
import '../services/api_service.dart';
import '../models/user.dart';
import 'creator_dashboard_screen.dart';

class ProfileSelectionScreen extends StatefulWidget {
  const ProfileSelectionScreen({super.key});

  @override
  _ProfileSelectionScreenState createState() => _ProfileSelectionScreenState();
}

class _ProfileSelectionScreenState extends State<ProfileSelectionScreen> {
  bool _isLoginMode = true;
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _avatarController = TextEditingController();
  String _role = 'listener';
  bool _isLoading = false;
  String? _error;
  bool _useAvatarFile = false;
  PlatformFile? _avatarFile;

  Future<void> _handleLogin() async {
    if (_nameController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Name and password are required');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    try {
      final users = await ApiService().getUsersByName(_nameController.text, _passwordController.text);
      if (users.isNotEmpty) {
        await Provider.of<UserProvider>(context, listen: false).setUser(users.first);
        _navigateToHome(users.first);
      } else {
        setState(() => _error = 'Invalid name or password.');
      }
    } catch (e) {
      setState(() => _error = 'Failed to login: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleCreateProfile() async {
    if (_nameController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() => _error = 'Name and password are required');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    try {
      final user = await ApiService().createUser(
        _nameController.text,
        _role,
        _passwordController.text,
        avatarUrl: _useAvatarFile ? null : _avatarController.text,
        avatarFile: _useAvatarFile ? _avatarFile : null,
      );
      await Provider.of<UserProvider>(context, listen: false).setUser(user);
      _navigateToHome(user);
    } catch (e) {
      setState(() => _error = 'Failed to create profile: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToHome(User user) {
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            user.role == 'creator' ? const CreatorDashboardScreen() : const ListenerHomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  Future<void> _pickAvatarFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.image);
      if (result != null && result.files.isNotEmpty) {
        setState(() {
          _avatarFile = result.files.first;
          _avatarController.clear();
        });
      }
    } catch (e) {
      setState(() => _error = 'Failed to pick image file: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _avatarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final fontScale = screenWidth / 400;
    final paddingScale = screenWidth / 400;

    return Scaffold(
      body: Container(
        padding: EdgeInsets.symmetric(horizontal: 24 * paddingScale),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kBlack, kDarkGrey],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'MiniMuse',
                  style: GoogleFonts.montserrat(
                    fontSize: 40 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: kGreen,
                  ),
                ).animate().fadeIn(duration: 600.ms).scale(),
                SizedBox(height: 40 * paddingScale),
                _buildAuthToggle(fontScale, paddingScale),
                SizedBox(height: 30 * paddingScale),
                _buildFormFields(fontScale, paddingScale),
                SizedBox(height: 30 * paddingScale),
                if (_error != null)
                  Text(
                    _error!,
                    style: GoogleFonts.montserrat(
                      fontSize: 16 * fontScale,
                      color: Colors.redAccent,
                    ),
                    textAlign: TextAlign.center,
                  ).animate().shake(),
                if (_isLoading)
                  CircularProgressIndicator(
                    color: kGreen,
                    strokeWidth: 4 * fontScale,
                  ),
                SizedBox(height: 20 * paddingScale),
                _buildActionButton(fontScale, paddingScale),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAuthToggle(double fontScale, double paddingScale) {
    return Container(
      decoration: BoxDecoration(
        color: kLightGrey,
        borderRadius: BorderRadius.circular(30 * fontScale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton('Login', _isLoginMode, fontScale, paddingScale),
          _buildToggleButton('Sign Up', !_isLoginMode, fontScale, paddingScale),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildToggleButton(String text, bool isSelected, double fontScale, double paddingScale) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isLoginMode = text == 'Login';
          _error = null;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
          horizontal: 32 * paddingScale,
          vertical: 12 * paddingScale,
        ),
        decoration: BoxDecoration(
          color: isSelected ? kGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(30 * fontScale),
        ),
        child: Text(
          text,
          style: GoogleFonts.montserrat(
            fontSize: 16 * fontScale,
            fontWeight: FontWeight.bold,
            color: isSelected ? kBlack : kWhite,
          ),
        ),
      ),
    );
  }

  Widget _buildFormFields(double fontScale, double paddingScale) {
    return Column(
      children: [
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            labelText: 'Name',
            prefixIcon: Icon(Icons.person, color: kGreen, size: 24 * fontScale),
          ),
        ),
        SizedBox(height: 16 * paddingScale),
        TextField(
          controller: _passwordController,
          decoration: InputDecoration(
            labelText: 'Password',
            prefixIcon: Icon(Icons.lock, color: kGreen, size: 24 * fontScale),
          ),
          obscureText: true,
        ),
        if (!_isLoginMode)
          Column(
            children: [
              SizedBox(height: 16 * paddingScale),
              DropdownButtonFormField<String>(
                value: _role,
                items: const [
                  DropdownMenuItem(value: 'listener', child: Text('I am a Listener')),
                  DropdownMenuItem(value: 'creator', child: Text('I am a Creator')),
                ],
                onChanged: (value) => setState(() => _role = value!),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.person_pin, color: kGreen, size: 24 * fontScale),
                ),
                dropdownColor: kDarkGrey,
              ),
              if (_role == 'creator') ...[
                SizedBox(height: 24 * paddingScale),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Avatar URL',
                      style: GoogleFonts.montserrat(
                        fontSize: 16 * fontScale,
                        color: _useAvatarFile ? kGrey : kWhite,
                      ),
                    ),
                    Switch(
                      value: _useAvatarFile,
                      onChanged: (value) => setState(() => _useAvatarFile = value),
                      activeColor: kGreen,
                    ),
                    Text(
                      'Upload File',
                      style: GoogleFonts.montserrat(
                        fontSize: 16 * fontScale,
                        color: _useAvatarFile ? kWhite : kGrey,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16 * paddingScale),
                if (_useAvatarFile)
                  GestureDetector(
                    onTap: _pickAvatarFile,
                    child: Container(
                      padding: EdgeInsets.all(16 * paddingScale),
                      decoration: BoxDecoration(
                        color: kLightGrey,
                        borderRadius: BorderRadius.circular(10 * fontScale),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.upload_file,
                            color: kGreen,
                            size: 24 * fontScale,
                          ),
                          SizedBox(width: 12 * paddingScale),
                          Expanded(
                            child: Text(
                              _avatarFile?.name ?? 'Select Image File',
                              style: TextStyle(
                                fontSize: 16 * fontScale,
                                color: Colors.white70,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  TextField(
                    controller: _avatarController,
                    decoration: InputDecoration(
                      labelText: 'Avatar URL (Optional)',
                      prefixIcon: Icon(Icons.image, color: kGreen, size: 24 * fontScale),
                    ),
                  ),
              ],
            ],
          ).animate().fadeIn(),
      ],
    ).animate().fadeIn(delay: 400.ms);
  }

  Widget _buildActionButton(double fontScale, double paddingScale) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [kGreen, Color(0xFF17A145)]),
        borderRadius: BorderRadius.circular(30 * fontScale),
      ),
      child: ElevatedButton(
        onPressed: _isLoading ? null : (_isLoginMode ? _handleLogin : _handleCreateProfile),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.symmetric(vertical: 16 * paddingScale),
        ),
        child: Text(
          _isLoginMode ? 'Login' : 'Create Profile',
          style: GoogleFonts.montserrat(
            fontSize: 16 * fontScale,
            fontWeight: FontWeight.bold,
            color: kWhite,
          ),
        ),
      ),
    ).animate().fadeIn(delay: 600.ms);
  }
}