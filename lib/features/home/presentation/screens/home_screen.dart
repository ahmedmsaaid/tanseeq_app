import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeScreen extends StatefulWidget {
  final String selectedSection;
  final double studentScore;
  final ValueChanged<String> onSectionChanged;
  final ValueChanged<double> onScoreChanged;
  final VoidCallback onCalculatePressed;

  const HomeScreen({
    super.key,
    required this.selectedSection,
    required this.studentScore,
    required this.onSectionChanged,
    required this.onScoreChanged,
    required this.onCalculatePressed,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TextEditingController _scoreController;
  final FocusNode _scoreFocusNode = FocusNode();
  late double _localScore;

  @override
  void initState() {
    super.initState();
    _localScore = widget.studentScore;
    _scoreController = TextEditingController(text: _localScore.toStringAsFixed(1));
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If studentScore changes from outside (not focused/typing), sync the local state
    if (widget.studentScore != oldWidget.studentScore) {
      _localScore = widget.studentScore;
      _scoreController.text = _localScore.toStringAsFixed(1);
    }
  }

  @override
  void dispose() {
    _scoreController.dispose();
    _scoreFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const int maxScore = 320;
    final double percent = (_localScore >= 0 && _localScore <= maxScore) 
        ? (_localScore / maxScore) * 100 
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Elegant Header Branding with AI Notice
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E40AF), Color(0xFF3B82F6)], // Blue & Light Blue
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E40AF).withOpacity(0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.psychology, color: Colors.white, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'تقنيات الذكاء الاصطناعي 🧠',
                        style: GoogleFonts.cairo(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'منصة تنسيقي الذكية 🎓',
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'أداة متطورة تعتمد على خوارزميات الذكاء الاصطناعي للتنبؤ بالقبول الأكاديمي وتقديم توصيات مخصصة لطلاب الثانوية العامة بالاعتماد على التحليل الإحصائي لبيانات التنسيق لعامي 2024 و 2025.',
                  style: GoogleFonts.cairo(
                    color: const Color(0xFFEFF6FF), // Ice blue
                    fontSize: 13,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section Picker Card
          Text(
            '1. اختر الشعبة الدراسية',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueGrey[800]),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildSectionCard(
                  'science_nature',
                  '🧬 علمي علوم',
                  widget.selectedSection == 'science_nature',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSectionCard(
                  'science_math',
                  '📐 علمي رياضة',
                  widget.selectedSection == 'science_math',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildSectionCard(
                  'literary',
                  '📚 أدبي',
                  widget.selectedSection == 'literary',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Score Input & Percent Card
          Text(
            '2. أدخل مجموع الدرجات',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueGrey[800]),
          ),
          const SizedBox(height: 10),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          keyboardType: TextInputType.number,
                          focusNode: _scoreFocusNode,
                          controller: _scoreController,
                          decoration: InputDecoration(
                            labelText: 'المجموع الفعلي (من 320)',
                            labelStyle: GoogleFonts.cairo(),
                            hintText: 'مثال: 300',
                            errorText: (_localScore < 0 || _localScore > maxScore)
                                ? 'يجب أن يكون المجموع بين 0 و $maxScore'
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onChanged: (val) {
                            final score = double.tryParse(val) ?? 0.0;
                            setState(() {
                              _localScore = score;
                            });
                            widget.onScoreChanged(score);
                          },
                        ),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'النسبة المئوية المحسوبة',
                            style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey[600]),
                          ),
                          Text(
                            '${percent.toStringAsFixed(2)}%',
                            style: GoogleFonts.cairo(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF1E40AF), // Royal Blue
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Visual bar
                  Row(
                    children: [
                      Text('0%', style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey[500])),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: percent / 100,
                              minHeight: 12,
                              backgroundColor: const Color(0xFFDBEAFE), // Ice Blue background
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF1E40AF)), // Royal Blue progress
                            ),
                          ),
                        ),
                      ),
                      Text('100%', style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey[500])),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),

          // Primary CTA Button
          ElevatedButton(
            onPressed: (_localScore <= 0 || _localScore > maxScore)
                ? null
                : () {
                    widget.onCalculatePressed();
                  },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E40AF), // Premium Blue
              foregroundColor: Colors.white,
              shadowColor: const Color(0xFF1E40AF).withOpacity(0.3),
              elevation: 4,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'تحليل وتوقع القبول بالذكاء الاصطناعي 🚀',
                  style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(String key, String label, bool isSelected) {
    return InkWell(
      onTap: () => widget.onSectionChanged(key),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E40AF).withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? const Color(0xFF1E40AF) : const Color(0xFFE2E8F0),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: isSelected ? const Color(0xFF1E40AF) : Colors.blueGrey[600],
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
