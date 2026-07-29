import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ExploreScreen extends StatefulWidget {
  final List<Map<String, dynamic>> faculties;
  final String selectedSection;
  final Function(Map<String, dynamic>) onViewDetails;

  const ExploreScreen({
    super.key,
    required this.faculties,
    required this.selectedSection,
    required this.onViewDetails,
  });

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _selectedCity = 'الكل';
  String _selectedType = 'الكل';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> searchFiltered = widget.faculties.where((fac) {
      final nameMatches = fac['faculty'].toString().contains(_searchQuery) ||
          fac['university'].toString().contains(_searchQuery);
      final cityMatches = _selectedCity == 'الكل' || fac['city'] == _selectedCity;
      final typeMatches = _selectedType == 'الكل' || fac['educationType'] == _selectedType;
      return nameMatches && cityMatches && typeMatches;
    }).toList();

    final cities = ['الكل', ...widget.faculties.map((f) => f['city'] as String).toSet().toList()];
    final types = ['الكل', ...widget.faculties.map((f) => f['educationType'] as String).toSet().toList()];

    return Column(
      children: [
        // Search & filter card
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
                      hintText: 'ابحث عن كليات أو جامعات...',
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

        Expanded(
          child: searchFiltered.isEmpty
              ? Center(child: Text('لا توجد نتائج مطابقة', style: GoogleFonts.cairo()))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: searchFiltered.length,
                  itemBuilder: (context, index) {
                    final fac = searchFiltered[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 10),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      child: ListTile(
                        title: Text(fac['faculty'], style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Text('${fac['university']} | ${fac['city']}', style: GoogleFonts.cairo(fontSize: 12)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E40AF).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            fac['educationType'],
                            style: GoogleFonts.cairo(fontSize: 10, fontWeight: FontWeight.bold, color: const Color(0xFF1E40AF)),
                          ),
                        ),
                        onTap: () => widget.onViewDetails(fac),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
