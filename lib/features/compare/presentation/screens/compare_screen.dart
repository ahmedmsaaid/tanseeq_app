import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CompareScreen extends StatelessWidget {
  final Map<String, dynamic>? compareFacultyA;
  final Map<String, dynamic>? compareFacultyB;
  final String selectedSection;
  final VoidCallback onRemoveA;
  final VoidCallback onRemoveB;

  const CompareScreen({
    super.key,
    required this.compareFacultyA,
    required this.compareFacultyB,
    required this.selectedSection,
    required this.onRemoveA,
    required this.onRemoveB,
  });

  @override
  Widget build(BuildContext context) {
    if (compareFacultyA == null && compareFacultyB == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.compare_arrows, size: 72, color: Colors.blueGrey[200]),
              const SizedBox(height: 16),
              Text(
                'قائمة المقارنة فارغة',
                style: GoogleFonts.cairo(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey[700]),
              ),
              const SizedBox(height: 8),
              Text(
                'اختر كليتين من قائمة التوقعات أو استكشف الكليات للبدء بالمقارنة المباشرة.',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(fontSize: 13, color: Colors.blueGrey[400]),
              ),
            ],
          ),
        ),
      );
    }

    final double? aCutoff2025 = compareFacultyA != null ? _getCutoffForYear(compareFacultyA!, selectedSection, 2025) : null;
    final double? aCutoff2024 = compareFacultyA != null ? _getCutoffForYear(compareFacultyA!, selectedSection, 2024) : null;

    final double? bCutoff2025 = compareFacultyB != null ? _getCutoffForYear(compareFacultyB!, selectedSection, 2025) : null;
    final double? bCutoff2024 = compareFacultyB != null ? _getCutoffForYear(compareFacultyB!, selectedSection, 2024) : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Table(
            border: TableBorder.all(color: Colors.grey[300]!, width: 1, borderRadius: BorderRadius.circular(12)),
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(1.2),
              2: FlexColumnWidth(1.2),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              // Header Row
              TableRow(
                decoration: const BoxDecoration(color: Color(0xFF0F766E)),
                children: [
                  _buildTableHeaderCell('وجه المقارنة'),
                  _buildTableHeaderWithRemoveCell(compareFacultyA?['faculty'] ?? '(فارغ)', onRemoveA, compareFacultyA != null),
                  _buildTableHeaderWithRemoveCell(compareFacultyB?['faculty'] ?? '(فارغ)', onRemoveB, compareFacultyB != null),
                ],
              ),
              // University
              _buildComparisonRow(
                'الجامعة',
                compareFacultyA?['university'] ?? '-',
                compareFacultyB?['university'] ?? '-',
              ),
              // City
              _buildComparisonRow(
                'المحافظة',
                compareFacultyA?['city'] ?? '-',
                compareFacultyB?['city'] ?? '-',
              ),
              // Education type
              _buildComparisonRow(
                'نوع التعليم',
                compareFacultyA?['educationType'] ?? '-',
                compareFacultyB?['educationType'] ?? '-',
              ),
              // Duration
              _buildComparisonRow(
                'مدة الدراسة',
                compareFacultyA != null ? '${compareFacultyA!['duration']} سنوات' : '-',
                compareFacultyB != null ? '${compareFacultyB!['duration']} سنوات' : '-',
              ),
              // Cutoff 2025
              _buildComparisonRow(
                'الحد الأدنى 2025',
                aCutoff2025 != null ? '$aCutoff2025%' : '-',
                bCutoff2025 != null ? '$bCutoff2025%' : '-',
              ),
              // Cutoff 2024
              _buildComparisonRow(
                'الحد الأدنى 2024',
                aCutoff2024 != null ? '$aCutoff2024%' : '-',
                bCutoff2024 != null ? '$bCutoff2024%' : '-',
              ),
              // Careers
              _buildComparisonRow(
                'أبرز الوظائف',
                compareFacultyA != null ? (compareFacultyA!['career_opportunities'] as List<dynamic>).join('، ') : '-',
                compareFacultyB != null ? (compareFacultyB!['career_opportunities'] as List<dynamic>).join('، ') : '-',
              ),
            ],
          ),
        ],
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

  Widget _buildTableHeaderCell(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildTableHeaderWithRemoveCell(String title, VoidCallback onRemove, bool hasItem) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 12),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (hasItem) ...[
            const SizedBox(height: 4),
            InkWell(
              onTap: onRemove,
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.remove_circle, color: Colors.redAccent, size: 16),
                  SizedBox(width: 4),
                  Text('إزالة', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            )
          ]
        ],
      ),
    );
  }

  TableRow _buildComparisonRow(String aspect, String valA, String valB) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            aspect,
            textAlign: TextAlign.right,
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold, color: Colors.blueGrey[800], fontSize: 11),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            valA,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(color: Colors.blueGrey[700], fontSize: 11),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            valB,
            textAlign: TextAlign.center,
            style: GoogleFonts.cairo(color: Colors.blueGrey[700], fontSize: 11),
          ),
        ),
      ],
    );
  }
}
