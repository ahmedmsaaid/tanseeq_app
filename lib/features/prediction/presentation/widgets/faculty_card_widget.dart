import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FacultyCardWidget extends StatelessWidget {
  final Map<String, dynamic> faculty;
  final double predictedCutoff;
  final double difference;
  final double? cutoff2025;
  final double? cutoff2024;
  final bool isCompared;
  final VoidCallback onCompareSelect;
  final VoidCallback onViewDetails;

  const FacultyCardWidget({
    super.key,
    required this.faculty,
    required this.predictedCutoff,
    required this.difference,
    this.cutoff2025,
    this.cutoff2024,
    required this.isCompared,
    required this.onCompareSelect,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onViewDetails,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Title and University
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          faculty['faculty'],
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blueGrey[900],
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          faculty['university'],
                          style: GoogleFonts.cairo(
                            color: Colors.blueGrey[500],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onCompareSelect,
                    icon: Icon(
                      isCompared ? Icons.check_circle : Icons.add_circle_outline,
                      color: isCompared ? const Color(0xFF1E40AF) : Colors.grey,
                      size: 28,
                    ),
                    tooltip: 'أضف للمقارنة',
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Location, Type, and Duration Badges
              Row(
                children: [
                  _buildInfoBadge(Icons.location_on, faculty['city'], Colors.blueGrey[700]!),
                  const SizedBox(width: 8),
                  _buildInfoBadge(Icons.account_balance, faculty['educationType'], Colors.indigo[700]!),
                  const SizedBox(width: 8),
                  _buildInfoBadge(Icons.timer, '${faculty['duration']} سنوات', Colors.blue[800]!),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 8),

              // Predictions / Cutoff Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المجموع المتوقع (المرجح):',
                        style: GoogleFonts.cairo(fontSize: 11, color: Colors.grey[600]),
                      ),
                      Text(
                        '${predictedCutoff.toStringAsFixed(2)}%',
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.blueGrey[800],
                        ),
                      ),
                    ],
                  ),
                  // Delta Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: difference >= 0
                          ? const Color(0xFF10B981).withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      difference >= 0
                          ? '+${difference.toStringAsFixed(2)}% أعلى من التوقع'
                          : '${difference.toStringAsFixed(2)}% أقل من التوقع',
                      style: GoogleFonts.cairo(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: difference >= 0 ? Colors.green[800] : Colors.red[800],
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 10),

              // Historical min cutoffs
              Row(
                children: [
                  if (cutoff2025 != null) ...[
                    _buildYearBadge('2025', '$cutoff2025%'),
                    const SizedBox(width: 8),
                  ],
                  if (cutoff2024 != null) ...[
                    _buildYearBadge('2024', '$cutoff2024%'),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.cairo(fontSize: 11, fontWeight: FontWeight.bold, color: color),
          )
        ],
      ),
    );
  }

  Widget _buildYearBadge(String year, String percent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Text(
        'الحد الأدنى لـ $year: $percent',
        style: GoogleFonts.cairo(fontSize: 11, color: Colors.blueGrey[800]),
      ),
    );
  }
}
