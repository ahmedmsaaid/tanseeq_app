import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class DeveloperScreen extends StatelessWidget {
  const DeveloperScreen({super.key});

  // Contact Info
  final String _name = 'ahmed saaid';
  final String _title = 'مطور تطبيقات فلاتر | Flutter Developer';
  final String _email = 'ahmedsaaid908@gmail.com';
  final String _phone = '+201020183845';
  final String _whatsappUrl = 'https://wa.me/201020183845';

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    try {
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        throw Exception('Could not launch $urlString');
      }
    } catch (_) {}
  }

  Future<void> _makeCall(String phoneNumber) async {
    final Uri url = Uri.parse('tel:$phoneNumber');
    try {
      if (!await launchUrl(url)) {
        throw Exception('Could not launch call');
      }
    } catch (_) {}
  }

  Future<void> _sendEmail(String email) async {
    final Uri url = Uri.parse('mailto:$email');
    try {
      if (!await launchUrl(url)) {
        throw Exception('Could not launch email');
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Profile Card
              Card(
                elevation: 0,
                color: const Color(0xFF1E40AF).withOpacity(0.06),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: const BorderSide(color: Color(0xFFDBEAFE), width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const CircleAvatar(
                          radius: 40,
                          backgroundColor: Color(0xFFEFF6FF),
                          child: Icon(
                            Icons.code_rounded,
                            size: 40,
                            color: Color(0xFF1E40AF),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _name,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF1E3A8A),
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _title,
                        style: GoogleFonts.cairo(
                          color: const Color(0xFF3B82F6),
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'أهلاً بك! أنا متخصص في برمجة وتطوير تطبيقات الهواتف الذكية (Android & iOS) وتصميم واجهات مستخدم متميزة وحلول برمجية متكاملة وسريعة.',
                        style: GoogleFonts.cairo(
                          color: Colors.grey[750],
                          fontSize: 13,
                          height: 1.6,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Section Title
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  '📞 تواصل معي مباشرة',
                  style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.blueGrey[800],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // WhatsApp Contact Button
              _buildContactCard(
                icon: Icons.chat_bubble_rounded,
                title: 'تواصل عبر الواتساب',
                subtitle: 'أسرع وسيلة للتواصل ومناقشة مشروعك',
                color: const Color(0xFF25D366),
                onTap: () => _launchURL(_whatsappUrl),
              ),
              const SizedBox(height: 12),

              // Phone Call Button
              _buildContactCard(
                icon: Icons.phone_rounded,
                title: 'اتصال هاتفي مباشر',
                subtitle: 'تحدث معي هاتفياً للاستفسار السريع',
                color: const Color(0xFF3B82F6),
                onTap: () => _makeCall(_phone),
              ),
              const SizedBox(height: 12),

              // Email Button
              _buildContactCard(
                icon: Icons.email_rounded,
                title: 'البريد الإلكتروني',
                subtitle: 'أرسل تفاصيل مشروعك أو استفسارك',
                color: const Color(0xFFEF4444),
                onTap: () => _sendEmail(_email),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[200]!, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.blueGrey[850],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
