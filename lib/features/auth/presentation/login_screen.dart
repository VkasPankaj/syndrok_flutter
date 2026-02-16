// lib/features/auth/presentation/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our theme extension

import '../presentation/auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }
  Future<void> _handleGoogleLogin() async {
  debugPrint("🟡 GOOGLE LOGIN STARTED");

  try {
    final success =
        await ref.read(authControllerProvider.notifier).signInWithGoogle();

    debugPrint("🟢 GOOGLE LOGIN RESULT = $success");

    if (!mounted) return;

    if (success) {
      debugPrint("✅ GOOGLE LOGIN SUCCESS → going /home");
      context.go('/home');
    } else {
      debugPrint("❌ GOOGLE LOGIN FAILED (controller returned false)");
      _showErrorSnackBar('Google sign-in failed.');
    }
  } catch (e, st) {
    debugPrint("🔥 GOOGLE LOGIN EXCEPTION: $e");
    debugPrint("📌 STACKTRACE: $st");

    if (!mounted) return;
    _showErrorSnackBar("Google login error: $e");
  }
}



  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );

    if (!mounted) return;
    if (success) {
      context.go('/home');
    } else {
      _showErrorSnackBar('Login failed. Please check your credentials.');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            SizedBox(width: context.spaceMd),
            Expanded(
              child: Text(message, style: context.body),
            ),
          ],
        ),
        backgroundColor: context.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusSm)),
        margin: EdgeInsets.all(context.spaceMd),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isTablet = screenWidth > 600;
    final horizontalPadding = isTablet ? 48.0 : context.spaceLg;

    return Scaffold(
      backgroundColor: context.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isTablet ? 500 : double.infinity),
              child: IntrinsicHeight(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildHeader(isTablet),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: isTablet ? 48 : 40),
                          _buildWelcomeText(),
                          SizedBox(height: isTablet ? 40 : context.spaceXl),
                          _buildEmailField(),
                          SizedBox(height: context.spaceLg),
                          _buildPasswordField(),
                          SizedBox(height: context.spaceMd),
                          _buildForgotPassword(),
                          SizedBox(height: isTablet ? 40 : context.spaceXl),
                          _buildLoginButton(authState),
                          SizedBox(height: isTablet ? 32 : context.spaceLg),
                          _buildDivider(),
                          SizedBox(
  height: 54,
  child: OutlinedButton.icon(
    onPressed: () => _handleGoogleLogin(),
    icon: Icon(
      Icons.g_mobiledata, // Google-style G icon
      size: 28,
      color: Colors.redAccent,
    ),
    label: Text(
      'Continue with Google',
      style: context.bodyLg.copyWith(fontWeight: FontWeight.w600),
    ),
    style: OutlinedButton.styleFrom(
      side: BorderSide(color: context.divider),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radiusMd),
      ),
      foregroundColor: context.text,
    ),
  ),
),

                          SizedBox(height: isTablet ? 32 : context.spaceLg),
                          _buildSignUpLink(),
                          SizedBox(height: context.spaceLg),
                          _buildTermsText(),
                          SizedBox(height: isTablet ? 60 : 40),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isTablet) {
    return Padding(
      padding: EdgeInsets.all(context.spaceMd),
      child: Text(
        'Syndrok',
        style: context.display.copyWith(
          fontSize: isTablet ? 54 : 42,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome back',
          style: context.headline.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: context.spaceSm),
        Text(
          'Sign in to continue with Syndrok',
          style: context.body.copyWith(color: context.muted),
        ),
      ],
    );
  }

  Widget _buildEmailField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Email',
          style: context.bodyLg.copyWith(
            fontWeight: FontWeight.w600,
            color: context.text.withOpacity(0.8),
          ),
        ),
        SizedBox(height: context.spaceSm),
        TextFormField(
          controller: _emailController,
          focusNode: _emailFocusNode,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          validator: _validateEmail,
          style: context.bodyLg,
          decoration: InputDecoration(
            hintText: 'you@example.com',
            hintStyle: context.body.copyWith(color: context.hint),
            prefixIcon: Icon(Icons.email_outlined, color: context.muted, size: 20),
            filled: true,
            fillColor: context.surface,
            contentPadding: EdgeInsets.symmetric(horizontal: context.spaceMd, vertical: context.spaceMd),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.danger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.danger, width: 2),
            ),
          ),
          onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocusNode),
        ),
      ],
    );
  }

  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Password',
          style: context.bodyLg.copyWith(
            fontWeight: FontWeight.w600,
            color: context.text.withOpacity(0.8),
          ),
        ),
        SizedBox(height: context.spaceSm),
        TextFormField(
          controller: _passwordController,
          focusNode: _passwordFocusNode,
          obscureText: _obscurePassword,
          textInputAction: TextInputAction.done,
          validator: _validatePassword,
          style: context.bodyLg,
          decoration: InputDecoration(
            hintText: '••••••••',
            hintStyle: context.body.copyWith(color: context.hint),
            prefixIcon: Icon(Icons.lock_outline, color: context.muted, size: 20),
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: context.muted,
                size: 20,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
            ),
            filled: true,
            fillColor: context.surface,
            contentPadding: EdgeInsets.symmetric(horizontal: context.spaceMd, vertical: context.spaceMd),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.divider),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.divider),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.danger),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(context.radiusMd),
              borderSide: BorderSide(color: context.danger, width: 2),
            ),
          ),
          onFieldSubmitted: (_) => _handleLogin(),
        ),
      ],
    );
  }

  Widget _buildForgotPassword() {
    return Align(
      alignment: Alignment.centerRight,
      child: TextButton(
        onPressed: () => context.push('/forgot-password'),
        style: TextButton.styleFrom(
          padding: EdgeInsets.symmetric(horizontal: context.spaceXs, vertical: context.spaceXs),
          minimumSize: Size.zero,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        child: Text(
          'Forgot password?',
          style: context.body.copyWith(color: context.primary, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildLoginButton(AsyncValue authState) {
    final isLoading = authState.isLoading;

    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleLogin,
        style: ElevatedButton.styleFrom(
          backgroundColor: context.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: context.disabled,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusMd)),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(Colors.white)),
              )
            : Text('Sign In', style: context.bodyLg.copyWith(fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: context.divider)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.spaceMd),
          child: Text('or', style: context.bodySm.copyWith(color: context.muted)),
        ),
        Expanded(child: Divider(color: context.divider)),
      ],
    );
  }

  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('New to Syndrok? ', style: context.body.copyWith(color: context.muted)),
        TextButton(
          onPressed: () => context.push('/signup'),
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: context.spaceXs, vertical: context.spaceXs),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Create an account',
            style: context.body.copyWith(color: context.primary, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsText() {
    return Text(
      'By continuing, you agree to our Terms of Service and Privacy Policy.',
      style: context.caption.copyWith(color: context.muted),
      textAlign: TextAlign.center,
    );
  }
}