import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FacultyDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> faculty;
  final String selectedSection;
  final Function(Map<String, dynamic>) onCompareSelect;
  final List<Map<String, dynamic>?> compareList;

  const FacultyDetailsScreen({
    super.key,
    required this.faculty,
    required this.selectedSection,
    required this.onCompareSelect,
    required this.compareList,
  });

  @override
  Widget build(BuildContext context) {
    final facultyId = faculty['id'] ?? faculty['_id'];
    final isACompared = compareList[0] != null &&
        (compareList[0]!['id'] ?? compareList[0]!['_id']) == facultyId;
    final isBCompared = compareList[1] != null &&
        (compareList[1]!['id'] ?? compareList[1]!['_id']) == facultyId;
    final isCompared = isACompared || isBCompared;

    final double? cutoff2025 = _getCutoffForYear(faculty, selectedSection, 2025);
    final double? cutoff2024 = _getCutoffForYear(faculty, selectedSection, 2024);

    final List<dynamic> careerPaths = faculty['career_opportunities'] ?? [];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E40AF),
          foregroundColor: Colors.white,
          title: Text(
            faculty['faculty'],
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          actions: [
            IconButton(
              icon: Icon(
                isCompared ? Icons.check_circle : Icons.add_circle_outline,
                color: isCompared ? Colors.amber : Colors.white,
              ),
              onPressed: () {
                onCompareSelect(faculty);
              },
              tooltip: 'قارن الكلية',
            )
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // College Summary Header
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        faculty['faculty'],
                        style: GoogleFonts.cairo(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1E40AF)),
                      ),
                      Text(
                        faculty['university'],
                        style: GoogleFonts.cairo(fontSize: 15, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailRow(Icons.location_on, 'المحافظة', faculty['city']),
                          _buildDetailRow(Icons.account_balance, 'نوع التعليم', faculty['educationType']),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildDetailRow(Icons.timer, 'مدة الدراسة', '${faculty['duration']} سنوات'),
                          _buildDetailRow(Icons.link, 'الموقع الإلكتروني', 'زيارة الرابط'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Description Section
              _buildSectionTitle('نبذة عن الكلية'),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    faculty['description'],
                    style: GoogleFonts.cairo(fontSize: 14, height: 1.6, color: Colors.blueGrey[800]),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Historical Trend Section
              _buildSectionTitle('معدل تنسيق القبول التاريخي (%)'),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      if (cutoff2025 == null && cutoff2024 == null)
                        const Center(child: Text('لا توجد بيانات تاريخية متاحة للشعبة المحددة'))
                      else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            if (cutoff2024 != null)
                              _buildTrendIndicator('عام 2024', '$cutoff2024%'),
                            if (cutoff2025 != null)
                              _buildTrendIndicator('عام 2025', '$cutoff2025%'),
                          ],
                        ),
                        const SizedBox(height: 20),
                        // Graphical representation of trend
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (cutoff2024 != null) ...[
                              _buildBarChartColumn('2024', cutoff2024, Colors.blue[300]!),
                              const SizedBox(width: 40),
                            ],
                            if (cutoff2025 != null)
                              _buildBarChartColumn('2025', cutoff2025, const Color(0xFF1E40AF)),
                          ],
                        )
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Career Paths Section
              _buildSectionTitle('مجالات العمل والفرص الوظيفية'),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 1,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: careerPaths.map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle_outline, color: Color(0xFFD97706), size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.toString(),
                                style: GoogleFonts.cairo(fontSize: 13, height: 1.5, color: Colors.blueGrey[800]),
                              ),
                            )
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  double? _getCutoffForYear(Map<String, dynamic> faculty, String section, int year) {
    final List<dynamic> degrees = faculty['minimumDegrees'] ?? [];
    for (var d in degrees) {
      if (d['section'] == section && d['year'] == year) {
        return (d['minimumPercent'] as num).toDouble();
      }
    }
    return null;
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, right: 4),
      child: Text(
        title,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blueGrey[800]),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF1E40AF)),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.cairo(fontSize: 10, color: Colors.grey[500])),
            Text(value, style: GoogleFonts.cairo(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.blueGrey[800])),
          ],
        )
      ],
    );
  }

  Widget _buildTrendIndicator(String label, String value) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey[600])),
        Text(value, style: GoogleFonts.cairo(fontSize: 20, fontWeight: FontWeight.bold, color: const Color(0xFF1E40AF))),
      ],
    );
  }

  Widget _buildBarChartColumn(String year, double percent, Color color) {
    return Column(
      children: [
        Text(
          '$percent%',
          style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Container(
          width: 50,
          height: percent * 1.5,
          decoration: BoxDecoration(
            color: color,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          year,
          style: GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600]),
        )
      ],
    );
  }
}
