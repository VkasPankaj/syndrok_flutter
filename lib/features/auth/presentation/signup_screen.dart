// lib/features/auth/presentation/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:syndrok/core/theme/context_x.dart'; // ← Our theme extension

import '../presentation/auth_controller.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameFocusNode = FocusNode();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _nameFocusNode.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Name is required';
    if (value.trim().length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) return 'Enter a valid email address';
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required';
    if (value.length < 8) return 'Password must be at least 8 characters';
    if (!RegExp(r'[0-9]').hasMatch(value) && !RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Password must contain a number or symbol';
    }
    return null;
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authControllerProvider.notifier).signup(
          _nameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );

    if (!mounted) return;

    if (success) {
      _showSnackBar(message: 'Account created! Please check your email to verify.', isError: false);
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) context.go('/login');
    } else {
      _showSnackBar(message: 'Signup failed. Please try again.', isError: true);
    }
  }

  void _showSnackBar({required String message, required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(isError ? Icons.error_outline : Icons.check_circle_outline, color: Colors.white, size: 20),
            SizedBox(width: context.spaceMd),
            Expanded(child: Text(message, style: context.body)),
          ],
        ),
        backgroundColor: isError ? context.danger : context.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(context.radiusSm)),
        margin: EdgeInsets.all(context.spaceMd),
        duration: Duration(seconds: isError ? 3 : 4),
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildHeader(isTablet),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildWelcomeText(),
                          SizedBox(height: isTablet ? context.spaceXl : context.spaceLg),

                          _buildNameField(),
                          SizedBox(height: context.spaceLg),

                          _buildEmailField(),
                          SizedBox(height: context.spaceLg),

                          _buildPasswordField(),
                          SizedBox(height: context.spaceSm),

                          _buildPasswordHint(),
                          SizedBox(height: isTablet ? 40 : context.spaceXl),

                          _buildSignupButton(authState),
                          SizedBox(height: isTablet ? 32 : context.spaceLg),

                          _buildDivider(),
                          SizedBox(height: isTablet ? 32 : context.spaceLg),

                          _buildSignInLink(),
                          SizedBox(height: context.spaceLg),

                          _buildTermsText(),
                          SizedBox(height: isTablet ? 48 : context.spaceXl),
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
    return Text(
      'Syndrok',
      style: context.display.copyWith(
        fontSize: isTablet ? 48 : 42,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.5,
      ),
    );
  }

  Widget _buildWelcomeText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Start your journey',
          style: context.headline.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
          ),
        ),
        SizedBox(height: context.spaceSm),
        Text(
          'Create your account to continue with Syndrok',
          style: context.body.copyWith(color: context.muted),
        ),
      ],
    );
  }

  Widget _buildNameField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Full name',
          style: context.bodyLg.copyWith(
            fontWeight: FontWeight.w600,
            color: context.text.withOpacity(0.8),
          ),
        ),
        SizedBox(height: context.spaceSm),
        TextFormField(
          controller: _nameController,
          focusNode: _nameFocusNode,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          validator: _validateName,
          style: context.bodyLg,
          decoration: InputDecoration(
            hintText: 'Jane Doe',
            hintStyle: context.body.copyWith(color: context.hint),
            prefixIcon: Icon(Icons.person_outline, color: context.muted, size: 20),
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
          onFieldSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocusNode),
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
          onFieldSubmitted: (_) => _handleSignup(),
        ),
      ],
    );
  }

  Widget _buildPasswordHint() {
    return Padding(
      padding: EdgeInsets.only(left: context.spaceXs),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 14, color: context.muted),
          SizedBox(width: context.spaceSm),
          Expanded(
            child: Text(
              'Use at least 8 characters with a number or symbol',
              style: context.caption.copyWith(color: context.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSignupButton(AsyncValue authState) {
    final isLoading = authState.isLoading;

    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleSignup,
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
            : Text('Create Account', style: context.bodyLg.copyWith(fontWeight: FontWeight.w600)),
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

  Widget _buildSignInLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Already have an account? ', style: context.body.copyWith(color: context.muted)),
        TextButton(
          onPressed: () => context.go('/login'),
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(horizontal: context.spaceXs, vertical: context.spaceXs),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'Sign in',
            style: context.body.copyWith(color: context.primary, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildTermsText() {
    return Text(
      'By creating an account, you agree to our Terms of Service and Privacy Policy.',
      style: context.caption.copyWith(color: context.muted),
      textAlign: TextAlign.center,
    );
  }
}