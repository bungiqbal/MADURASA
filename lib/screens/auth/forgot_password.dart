import 'package:flutter/material.dart';
import 'package:madurasa/services/auth_service.dart';
import 'package:madurasa/themes/themes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login.dart';

class ForgotPasswordPage extends StatefulWidget {
  static const nameRoute = '/forgot-password';
  const ForgotPasswordPage({Key? key}) : super(key: key);

  @override
  _ForgotPasswordState createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLoading = false;
  bool _isEmailSent = false;
  String _resetLink = '';

  void _sendResetLink() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final result = await AuthService.forgotPassword(
        _emailController.text.trim(),
      );

      setState(() {
        _isLoading = false;
        _isEmailSent = result['success'] == true;
        _resetLink = result['reset_link'] ?? '';
      });

      if (_isEmailSent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Link reset password telah dikirim ke email Anda',
              style: mediumText12.copyWith(color: whiteColor),
            ),
            backgroundColor: greenColor,
            duration: Duration(seconds: 3),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result['message'] ?? 'Gagal mengirim reset link',
              style: mediumText12.copyWith(color: whiteColor),
            ),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _navigateToLogin() {
    Navigator.pushReplacementNamed(context, LoginPage.nameRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: greenColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 30),
                
                // Back Button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    margin: EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        Icon(Icons.arrow_back, color: whiteColor, size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Kembali',
                          style: mediumText12.copyWith(color: whiteColor),
                        ),
                      ],
                    ),
                  ),
                ),
                
                // Header
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: whiteColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 15,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.lock_reset,
                          size: 50,
                          color: greenColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'LUPA PASSWORD',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: whiteColor,
                        ),
                      ),
                      Text(
                        'Reset password akun Anda',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: whiteColor.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                
                // Content
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: whiteColor,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        if (!_isEmailSent) ...[
                          Icon(
                            Icons.email_outlined,
                            size: 60,
                            color: greenColor,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Masukkan Email Anda',
                            style: semiBoldText16.copyWith(color: greenColor),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Kami akan mengirimkan link reset password ke email yang terdaftar',
                            style: regularText12.copyWith(color: greyColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 30),
                          
                          // Email Field
                          TextFormField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              labelStyle: mediumText12.copyWith(color: greyColor),
                              prefixIcon: Icon(Icons.email, color: greenColor),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: greyColor.withOpacity(0.3)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: BorderSide(color: greenColor, width: 2),
                              ),
                            ),
                            keyboardType: TextInputType.emailAddress,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Email harus diisi';
                              }
                              if (!value.contains('@') || !value.contains('.')) {
                                return 'Format email tidak valid';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 25),
                          
                          // Send Button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _sendResetLink,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: greenColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 0,
                              ),
                              child: _isLoading
                                  ? SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: whiteColor,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'KIRIM LINK RESET',
                                      style: semiBoldText16.copyWith(color: whiteColor),
                                    ),
                            ),
                          ),
                        ] else ...[
                          Icon(
                            Icons.mark_email_read,
                            size: 60,
                            color: greenColor,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Email Terkirim!',
                            style: semiBoldText16.copyWith(color: greenColor),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Kami telah mengirimkan link reset password ke:',
                            style: regularText12.copyWith(color: greyColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _emailController.text,
                            style: mediumText12.copyWith(color: blackColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Silakan periksa inbox email Anda dan klik link reset password yang telah kami kirim.',
                            style: regularText12.copyWith(color: greyColor),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 30),
                          
                          // Reset Link Info
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: greenColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: greenColor.withOpacity(0.3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.link, color: greenColor, size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      'Link Reset Password:',
                                      style: semiBoldText10.copyWith(color: greenColor),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 5),
                                GestureDetector(
                                  onTap: () {
                                    // Copy to clipboard
                                  },
                                  child: Text(
                                    _resetLink.length > 50
                                        ? '${_resetLink.substring(0, 50)}...'
                                        : _resetLink,
                                    style: regularText10.copyWith(color: greenColor),
                                    maxLines: 2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Back to Login Button
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _navigateToLogin,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  side: BorderSide(color: greenColor, width: 2),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                'KEMBALI KE LOGIN',
                                style: semiBoldText14.copyWith(color: greenColor),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                
                // Additional Info
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: whiteColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: whiteColor, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Informasi:',
                            style: mediumText12.copyWith(color: whiteColor),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Text(
                        '1. Link reset password berlaku 1 jam\n'
                        '2. Periksa folder spam jika email tidak ditemukan\n'
                        '3. Hubungi support jika mengalami masalah',
                        style: regularText10.copyWith(color: whiteColor.withOpacity(0.9)),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                Center(
                  child: GestureDetector(
                    onTap: _navigateToLogin,
                    child: Text(
                      'Ingat password Anda? Masuk',
                      style: mediumText12.copyWith(
                        color: whiteColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }
}