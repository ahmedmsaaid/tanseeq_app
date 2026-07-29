import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:tanseeq/core/constants/api_endpoints.dart';
import 'package:tanseeq/core/constants/local_data.dart';
import 'package:tanseeq/core/theme/app_theme.dart';
import 'package:tanseeq/features/compare/presentation/screens/compare_screen.dart';
import 'package:tanseeq/features/explore/presentation/screens/explore_screen.dart';
import 'package:tanseeq/features/explore/presentation/screens/faculty_details_screen.dart';
import 'package:tanseeq/features/home/presentation/screens/home_screen.dart';
import 'package:tanseeq/features/prediction/presentation/screens/predictions_screen.dart';
import 'package:tanseeq/features/developer/presentation/screens/developer_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:tanseeq/features/splash/splash_screen.dart';

class TanseeqApp extends StatelessWidget {
  const TanseeqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تنسيقي - متنبئ القبول بالجامعات',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  bool _isOnline = false;
  List<Map<String, dynamic>> _faculties = [];
  bool _isLoading = true;

  // Selected comparison items
  Map<String, dynamic>? _compareFacultyA;
  Map<String, dynamic>? _compareFacultyB;

  // Selected student parameters for live prediction
  String _selectedSection = 'science_nature'; // 'science_nature', 'science_math', 'literary'
  double _studentScore = 290.0;

  @override
  void initState() {
    super.initState();
    _fetchFaculties();
  }

  Future<void> _fetchFaculties() async {
    setState(() => _isLoading = true);
    final url = '${ApiEndpoints.baseUrl}/faculties?limit=50';
    try {
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 4));
      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        if (body['success'] == true) {
          final List<dynamic> list = body['data'];
          setState(() {
            _faculties = list.map((item) {
              final map = Map<String, dynamic>.from(item);
              if (map.containsKey('_id') && !map.containsKey('id')) {
                map['id'] = map['_id'];
              }
              return map;
            }).toList();
            _isOnline = true;
            _isLoading = false;
          });
          return;
        }
      }
    } catch (_) {}

    // Fallback to local static data
    setState(() {
      _faculties = List<Map<String, dynamic>>.from(localFacultiesData);
      _isOnline = false;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF1F5F9), // Slate Grey background
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E40AF),
          foregroundColor: Colors.white,
          elevation: 2,
          title: Row(
            children: [
              const Icon(Icons.school, size: 28),
              const SizedBox(width: 10),
              Text(
                'تنسيقي',
                style: GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 24),
              ),
            ],
          ),
          actions: [
            Container(
              margin: const EdgeInsets.only(left: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _isOnline ? const Color(0xFF10B981).withOpacity(0.2) : Colors.amber.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _isOnline ? const Color(0xFF10B981) : Colors.amber,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _isOnline ? const Color(0xFF10B981) : Colors.amber,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _isOnline ? 'متصل بالخادم' : 'بيانات محلية',
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _isOnline ? Colors.green[100] : Colors.amber[100],
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _fetchFaculties,
              tooltip: 'تحديث البيانات',
            )
          ],
        ),
        body: _isLoading
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.network(
                      'https://assets5.lottiefiles.com/packages/lf20_a3yl1g1x.json',
                      width: 180,
                      height: 180,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const CircularProgressIndicator();
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'جاري تحميل البيانات الذكية...',
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E40AF),
                      ),
                    ),
                  ],
                ),
              )
            : IndexedStack(
                index: _currentIndex,
                children: [
                  HomeScreen(
                    selectedSection: _selectedSection,
                    studentScore: _studentScore,
                    onSectionChanged: (sec) => setState(() => _selectedSection = sec),
                    onScoreChanged: (score) => _studentScore = score,
                    onCalculatePressed: () {
                      setState(() => _currentIndex = 1); // Move to predictions tab
                    },
                  ),
                  PredictionsScreen(
                    faculties: _faculties,
                    studentScore: _studentScore,
                    selectedSection: _selectedSection,
                    onCompareSelect: (faculty) {
                      _toggleCompare(faculty);
                    },
                    compareList: [_compareFacultyA, _compareFacultyB],
                    onViewDetails: (faculty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FacultyDetailsScreen(
                            faculty: faculty,
                            selectedSection: _selectedSection,
                            onCompareSelect: (fac) {
                              _toggleCompare(fac);
                              setState(() {});
                            },
                            compareList: [_compareFacultyA, _compareFacultyB],
                          ),
                        ),
                      );
                    },
                  ),
                  ExploreScreen(
                    faculties: _faculties,
                    selectedSection: _selectedSection,
                    onViewDetails: (faculty) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FacultyDetailsScreen(
                            faculty: faculty,
                            selectedSection: _selectedSection,
                            onCompareSelect: (fac) {
                              _toggleCompare(fac);
                              setState(() {});
                            },
                            compareList: [_compareFacultyA, _compareFacultyB],
                          ),
                        ),
                      );
                    },
                  ),
                  CompareScreen(
                    compareFacultyA: _compareFacultyA,
                    compareFacultyB: _compareFacultyB,
                    selectedSection: _selectedSection,
                    onRemoveA: () => setState(() => _compareFacultyA = null),
                    onRemoveB: () => setState(() => _compareFacultyB = null),
                  ),
                  const DeveloperScreen(),
                ],
              ),
        bottomNavigationBar: SafeArea(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            height: 70,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1E40AF).withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: const Color(0xFFE2E8F0),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(0, Icons.home_rounded, Icons.home_outlined, 'الرئيسية'),
                _buildNavItem(1, Icons.analytics_rounded, Icons.analytics_outlined, 'التوقعات'),
                _buildNavItem(2, Icons.search_rounded, Icons.search_outlined, 'استكشف'),
                _buildNavItem(3, Icons.compare_arrows_rounded, Icons.compare_arrows_outlined, 'المقارنة', showBadge: true),
                _buildNavItem(4, Icons.contact_support_rounded, Icons.contact_support_outlined, 'المطور'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData selectedIcon, IconData unselectedIcon, String label, {bool showBadge = false}) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? const Color(0xFF1E40AF) : Colors.grey[400];
    final bool hasBadge = showBadge && (_compareFacultyA != null || _compareFacultyB != null);

    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(
                  isSelected ? selectedIcon : unselectedIcon,
                  color: color,
                  size: 22,
                ),
                if (hasBadge)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 9,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _toggleCompare(Map<String, dynamic> faculty) {
    final facultyId = faculty['id'] ?? faculty['_id'];
    if (_compareFacultyA != null && (_compareFacultyA!['id'] ?? _compareFacultyA!['_id']) == facultyId) {
      setState(() => _compareFacultyA = null);
      _showToast('تمت إزالة الكلية من المقارنة');
      return;
    }
    if (_compareFacultyB != null && (_compareFacultyB!['id'] ?? _compareFacultyB!['_id']) == facultyId) {
      setState(() => _compareFacultyB = null);
      _showToast('تمت إزالة الكلية من المقارنة');
      return;
    }

    if (_compareFacultyA == null) {
      setState(() => _compareFacultyA = faculty);
      _showToast('تمت إضافة الكلية كـ خيار أول للمقارنة');
    } else if (_compareFacultyB == null) {
      setState(() => _compareFacultyB = faculty);
      _showToast('تمت إضافة الكلية كـ خيار ثان للمقارنة');
    } else {
      _showToast('تم امتلاء قائمة المقارنة (أزل كلية أولاً)');
    }
  }

  void _showToast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.cairo(color: Colors.white),
          textDirection: TextDirection.rtl,
        ),
        backgroundColor: const Color(0xFF1E40AF),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
