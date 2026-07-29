import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tanseeq/core/utils/prediction_helper.dart';
import 'package:tanseeq/features/prediction/presentation/widgets/faculty_card_widget.dart';

class PredictionsScreen extends StatefulWidget {
  final List<Map<String, dynamic>> faculties;
  final double studentScore;
  final String selectedSection;
  final Function(Map<String, dynamic>) onCompareSelect;
  final List<Map<String, dynamic>?> compareList;
  final Function(Map<String, dynamic>) onViewDetails;

  const PredictionsScreen({
    super.key,
    required this.faculties,
    required this.studentScore,
    required this.selectedSection,
    required this.onCompareSelect,
    required this.compareList,
    required this.onViewDetails,
  });

  @override
  State<PredictionsScreen> createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedCity = 'الكل';
  String _selectedType = 'الكل';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const int maxScore = 320;
    final double studentPercent = (widget.studentScore / maxScore) * 100;

    // Filter available faculties based on chosen branch/section
    List<Map<String, dynamic>> filteredList = widget.faculties.where((fac) {
      final List<dynamic> sections = fac['availableSections'] ?? [];
      return sections.contains(widget.selectedSection);
    }).toList();

    // Map faculties to include predictions
    final List<Map<String, dynamic>> predictedFaculties = filteredList.map((fac) {
      final predictedCutoff = calculatePredictedCutoff(fac, widget.selectedSection);
      final difference = studentPercent - predictedCutoff;

      // Classification Categorization:
      // SAFE if diff >= 1.0
      // TARGET if -0.5 <= diff < 1.0
      // RISK if diff < -0.5
      String zone = 'RISK';
      if (difference >= 1.0) {
        zone = 'SAFE';
      } else if (difference >= -0.5) {
        zone = 'TARGET';
      }

      return {
        ...fac,
        'predictedCutoff': predictedCutoff,
        'difference': difference,
        'zone': zone,
      };
    }).toList();

    // Apply Search Query & Filter Badges
    List<Map<String, dynamic>> searchFiltered = predictedFaculties.where((fac) {
      final nameMatches = fac['faculty'].toString().contains(_searchQuery) ||
          fac['university'].toString().contains(_searchQuery);
      final cityMatches = _selectedCity == 'الكل' || fac['city'] == _selectedCity;
      final typeMatches = _selectedType == 'الكل' || fac['educationType'] == _selectedType;
      return nameMatches && cityMatches && typeMatches;
    }).toList();

    // Split into 3 Zones
    final safeList = searchFiltered.where((f) => f['zone'] == 'SAFE').toList();
    final targetList = searchFiltered.where((f) => f['zone'] == 'TARGET').toList();
    final riskList = searchFiltered.where((f) => f['zone'] == 'RISK').toList();

    // Extract unique cities and types for dropdowns
    final cities = ['الكل', ...predictedFaculties.map((f) => f['city'] as String).toSet().toList()];
    final types = ['الكل', ...predictedFaculties.map((f) => f['educationType'] as String).toSet().toList()];

    return Column(
      children: [
        // Live Score Banner
        Container(
          color: const Color(0xFF1E40AF).withOpacity(0.05),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'النسبة المئوية: ${studentPercent.toStringAsFixed(2)}% | الشعبة: ${_getSectionNameArabic(widget.selectedSection)}',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13, color: const Color(0xFF1E40AF)),
              ),
            ],
          ),
        ),

        // Search and Filters Bar
        Padding(
          padding: const EdgeInsets.all(12.0),
          child: Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'ابحث عن كلية أو جامعة...',
                      hintStyle: GoogleFonts.cairo(fontSize: 13),
                      prefixIcon: const Icon(Icons.search),
                      border: InputBorder.none,
                    ),
                    onChanged: (val) => setState(() => _searchQuery = val),
                  ),
                  const Divider(height: 1),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedCity,
                            items: cities.map((c) {
                              return DropdownMenuItem<String>(
                                value: c,
                                child: Text('المحافظة: $c', style: GoogleFonts.cairo(fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedCity = val!),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _selectedType,
                            items: types.map((t) {
                              return DropdownMenuItem<String>(
                                value: t,
                                child: Text('النوع: $t', style: GoogleFonts.cairo(fontSize: 12)),
                              );
                            }).toList(),
                            onChanged: (val) => setState(() => _selectedType = val!),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),

        // 3 Zones Tab Bar
        TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF1E40AF),
          unselectedLabelColor: Colors.blueGrey[400],
          labelStyle: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 13),
          indicatorColor: const Color(0xFF1E40AF),
          tabs: [
            Tab(text: '🟢 آمنة (${safeList.length})'),
            Tab(text: '🟡 مستهدفة (${targetList.length})'),
            Tab(text: '🔴 مخاطرة (${riskList.length})'),
          ],
        ),

        // List View of predicted items
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildZoneList(safeList, studentPercent),
              _buildZoneList(targetList, studentPercent),
              _buildZoneList(riskList, studentPercent),
            ],
          ),
        ),
      ],
    );
  }

  String _getSectionNameArabic(String section) {
    switch (section) {
      case 'science_nature':
        return 'علمي علوم';
      case 'science_math':
        return 'علمي رياضة';
      case 'literary':
        return 'أدبي';
      default:
        return section;
    }
  }

  Widget _buildZoneList(List<Map<String, dynamic>> list, double studentPercent) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.layers_clear, size: 64, color: Colors.blueGrey[200]),
            const SizedBox(height: 12),
            Text(
              'لا يوجد كليات تطابق خياراتك في هذه المنطقة',
              style: GoogleFonts.cairo(color: Colors.blueGrey[400], fontSize: 14),
            )
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final faculty = list[index];
        final predictedCutoff = faculty['predictedCutoff'] as double;
        final difference = faculty['difference'] as double;
        final double? cutoff2025 = _getCutoffForYear(faculty, widget.selectedSection, 2025);
        final double? cutoff2024 = _getCutoffForYear(faculty, widget.selectedSection, 2024);

        final facultyId = faculty['id'] ?? faculty['_id'];
        final isACompared = widget.compareList[0] != null &&
            (widget.compareList[0]!['id'] ?? widget.compareList[0]!['_id']) == facultyId;
        final isBCompared = widget.compareList[1] != null &&
            (widget.compareList[1]!['id'] ?? widget.compareList[1]!['_id']) == facultyId;
        final isCompared = isACompared || isBCompared;

        return FacultyCardWidget(
          faculty: faculty,
          predictedCutoff: predictedCutoff,
          difference: difference,
          cutoff2025: cutoff2025,
          cutoff2024: cutoff2024,
          isCompared: isCompared,
          onCompareSelect: () => widget.onCompareSelect(faculty),
          onViewDetails: () => widget.onViewDetails(faculty),
        );
      },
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
}
