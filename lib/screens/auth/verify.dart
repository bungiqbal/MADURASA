import 'package:flutter/material.dart';
import 'package:madurasa/services/auth_service.dart';
import 'package:madurasa/themes/themes.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login.dart';

class VerifyPage extends StatefulWidget {
  final String email;
  final String verificationLink;
  final int? userId;
  
  const VerifyPage({
    Key? key,
    required this.email,
    required this.verificationLink,
    this.userId,
  }) : super(key: key);

  @override
  _VerifyPageState createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  bool _isLoading = false;
  bool _isVerified = false;
  String _message = '';

  Future<void> _verifyEmail(String token) async {
    setState(() {
      _isLoading = true;
    });

    final result = await AuthService.verifyEmail(token);
    
    setState(() {
      _isLoading = false;
      _isVerified = result['success'] == true;
      _message = result['message'];
    });

    if (_isVerified) {
      await Future.delayed(Duration(seconds: 2));
      Navigator.pushReplacementNamed(context, LoginPage.nameRoute);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Extract token from verification link
    final uri = Uri.parse(widget.verificationLink);
    final token = uri.queryParameters['token'] ?? '';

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
                          _isVerified ? Icons.verified : Icons.mark_email_read,
                          size: 50,
                          color: greenColor,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _isVerified ? 'EMAIL TERVERIFIKASI!' : 'VERIFIKASI EMAIL',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: whiteColor,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        widget.email,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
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
                  child: Column(
                    children: [
                      if (!_isVerified) ...[
                        Icon(
                          Icons.mark_email_unread_outlined,
                          size: 60,
                          color: greenColor,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Periksa Email Anda',
                          style: semiBoldText16.copyWith(color: greenColor),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Kami telah mengirimkan link verifikasi ke:',
                          style: regularText12.copyWith(color: greyColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          widget.email,
                          style: mediumText12.copyWith(color: blackColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Silakan klik link verifikasi yang telah kami kirim ke email Anda untuk mengaktifkan akun.',
                          style: regularText12.copyWith(color: greyColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 30),
                        
                        // Verification Button
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading
                                ? null
                                : () => _verifyEmail(token),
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
                                    'VERIFIKASI SEKARANG',
                                    style: semiBoldText14.copyWith(color: whiteColor),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        
                        // Manual Verification Info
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
                                  Icon(Icons.info_outline, color: greenColor, size: 16),
                                  SizedBox(width: 8),
                                  Text(
                                    'Link Verifikasi:',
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
                                  widget.verificationLink.length > 50
                                      ? '${widget.verificationLink.substring(0, 50)}...'
                                      : widget.verificationLink,
                                  style: regularText10.copyWith(color: greenColor),
                                  maxLines: 2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else ...[
                        Icon(
                          Icons.verified_user,
                          size: 60,
                          color: greenColor,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Verifikasi Berhasil!',
                          style: semiBoldText16.copyWith(color: greenColor),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _message,
                          style: regularText12.copyWith(color: greyColor),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 30),
                        
                        // Success Animation
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(greenColor),
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Mengarahkan ke halaman login...',
                          style: regularText10.copyWith(color: greyColor),
                        ),
                      ],
                    ],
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
                          Icon(Icons.warning_amber, color: whiteColor, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'Penting:',
                            style: mediumText12.copyWith(color: whiteColor),
                          ),
                        ],
                      ),
                      SizedBox(height: 5),
                      Text(
                        '1. Link verifikasi berlaku 24 jam\n'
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
                    onTap: () {
                      Navigator.pushReplacementNamed(context, LoginPage.nameRoute);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: whiteColor),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Kembali ke Login',
                        style: mediumText12.copyWith(color: whiteColor),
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
}