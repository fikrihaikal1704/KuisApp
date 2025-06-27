import 'package:flutter/material.dart';
import '../widgets/course_card.dart';
import 'module_page.dart';
import '../services/certificate_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../provider/course_provider.dart';
import '../provider/profile_provider.dart';
import '../models/quiz_question_model.dart';
import '../services/quiz_question_service.dart';
import '../models/course_model.dart';


class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final CertificateService _certificateService = CertificateService();
  final ScrollController _scrollController = ScrollController();
  List<CourseModel> _filteredCourses = [];
  bool _isSearching = false;

  final List<Map<String, dynamic>> courses = const [
    {
      'title': 'Flutter Development for Beginners',
      'instructor': 'Jane Doe',
      'imageUrl':
          'https://images.pexels.com/photos/1181677/pexels-photo-1181677.jpeg',
      'rating': 4.7,
    },
    {
      'title': 'Advanced Dart Programming',
      'instructor': 'John Smith',
      'imageUrl':
          'https://images.pexels.com/photos/3861969/pexels-photo-3861969.jpeg',
      'rating': 4.8,
    },
    {
      'title': 'UI/UX Design Principles',
      'instructor': 'Anna Lee',
      'imageUrl':
          'https://images.pexels.com/photos/3184465/pexels-photo-3184465.jpeg',
      'rating': 4.6,
    },
    {
      'title': 'Fullstack Mobile App Development',
      'instructor': 'David Kim',
      'imageUrl':
          'https://images.pexels.com/photos/1181300/pexels-photo-1181300.jpeg',
      'rating': 4.9,
    },
  ];

  final List<Map<String, String>> carouselItems = const [
    {
      'imageUrl':
          'https://images.pexels.com/photos/1181677/pexels-photo-1181677.jpeg',
      'text': 'Master Flutter Development',
    },
    {
      'imageUrl':
          'https://images.pexels.com/photos/3861969/pexels-photo-3861969.jpeg',
      'text': 'Advanced Dart Techniques',
    },
    {
      'imageUrl':
          'https://images.pexels.com/photos/3184465/pexels-photo-3184465.jpeg',
      'text': 'Design Like a Pro',
    },
  ];

  late final List<Map<String, String>> loopedCarouselItems;
  late final PageController _pageController;
  final TextEditingController _searchController = TextEditingController();
  int _currentCarouselIndex = 0;

  @override
  void initState() {
    super.initState();
    loopedCarouselItems = [
      carouselItems.last,
      ...carouselItems,
      carouselItems.first,
    ];
    _pageController = PageController(initialPage: 1, viewportFraction: 0.9);
    // Fetch all courses from provider
    Future.microtask(() =>
      Provider.of<CourseProvider>(context, listen: false).fetchCourses()
    );
    // Fetch user profile from provider
    Future.microtask(() =>
      Provider.of<ProfileProvider>(context, listen: false).fetchCurrentUserProfile()
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _filterCourses(String query) {
    setState(() {
      _isSearching = query.isNotEmpty;
      if (query.isEmpty) {
        _filteredCourses = [];
      } else {
        final courses = Provider.of<CourseProvider>(context, listen: false).courses;
        _filteredCourses = courses.where((course) {
          final title = course.title.toLowerCase();
          final instructor = (course.instructor ?? '').toLowerCase();
          final deskripsi = (course.deskripsi ?? '').toLowerCase();
          final searchQuery = query.toLowerCase();
          
          return title.contains(searchQuery) || 
                 instructor.contains(searchQuery) || 
                 deskripsi.contains(searchQuery);
        }).toList();
      }
    });
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _isSearching = false;
      _filteredCourses = [];
    });
  }

  void _scrollToAllCourses() {
    // Scroll to all courses section
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent * 0.8, // Scroll to near bottom
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    );
  }

  void _handlePageChanged(int page) {
    int itemCount = carouselItems.length;
    if (page == 0) {
      _pageController.jumpToPage(itemCount);
      setState(() {
        _currentCarouselIndex = itemCount - 1;
      });
    } else if (page == itemCount + 1) {
      _pageController.jumpToPage(1);
      setState(() {
        _currentCarouselIndex = 0;
      });
    } else {
      setState(() {
        _currentCarouselIndex = page - 1;
      });
    }
  }

  void _openModulePage(String moduleTitle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ModulePage(
          moduleTitle: moduleTitle,
          chapters: [
            Chapter(
              title: 'Introduction',
              duration: '10 min',
              content: 'Welcome to this course! In this chapter, we will introduce you to the basic concepts and get you started with your learning journey.',
            ),
            Chapter(
              title: 'Setup & Installation',
              duration: '15 min',
              content: 'Learn how to set up your development environment and install all necessary tools to begin your development journey.',
            ),
            Chapter(
              title: 'Widgets Basics',
              duration: '20 min',
              content: 'Understanding the fundamental building blocks of Flutter applications - Widgets. Learn about different types of widgets and how to use them effectively.',
              isCompleted: true,
            ),
            Chapter(
              title: 'State Management',
              duration: '25 min',
              content: 'Master the art of managing state in Flutter applications. Learn about different state management solutions and when to use them.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarousel() {
    return Column(
      children: [
        Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF6C63FF).withOpacity(0.15),
                blurRadius: 25,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: PageView.builder(
            controller: _pageController,
            itemCount: loopedCarouselItems.length,
            onPageChanged: _handlePageChanged,
            itemBuilder: (context, index) {
              final item = loopedCarouselItems[index];
              return GestureDetector(
                onTap: () {
                  // Scroll to all courses section
                  _scrollToAllCourses();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          item['imageUrl']!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color(0xFF6C63FF), Color(0xFF4A45B1)],
                                ),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => Container(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF6C63FF), Color(0xFF4A45B1)],
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Icon(
                              Icons.image_rounded,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        // Enhanced gradient overlay
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.4),
                                Colors.black.withOpacity(0.7),
                              ],
                              stops: const [0.0, 0.6, 1.0],
                            ),
                          ),
                        ),
                        // Content overlay
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: const Text(
                                    'MULAI BELAJAR',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  item['text']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                    shadows: [
                                      Shadow(
                                        blurRadius: 8,
                                        color: Colors.black54,
                                        offset: Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.play_circle_filled_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    const Text(
                                      'Lihat Semua Kursus',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        // Enhanced pagination dots
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(carouselItems.length, (index) {
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentCarouselIndex == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentCarouselIndex == index
                    ? const Color(0xFF6C63FF)
                    : const Color(0xFF6C63FF).withOpacity(0.3),
                borderRadius: BorderRadius.circular(4),
                boxShadow: _currentCarouselIndex == index
                    ? [
                        BoxShadow(
                          color: const Color(0xFF6C63FF).withOpacity(0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildAllCoursesList() {
    return Consumer<CourseProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.error != null) {
          return Center(child: Text('Error: ${provider.error}'));
        }
        
        // Determine which courses to show
        final coursesToShow = _isSearching ? _filteredCourses : provider.courses;
        
        if (coursesToShow.isEmpty) {
          if (_isSearching) {
            return Column(
              children: [
                const SizedBox(height: 40),
                Icon(
                  Icons.search_off_rounded,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tidak ada kursus yang ditemukan',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Coba kata kunci yang berbeda',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[500],
                  ),
                ),
              ],
            );
          } else {
            return const Center(child: Text('No course found'));
          }
        }
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_isSearching) ...[
              Text(
                'Hasil Pencarian (${coursesToShow.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2D3142),
                ),
              ),
              const SizedBox(height: 16),
            ],
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: coursesToShow.length,
              itemBuilder: (context, index) {
                final course = coursesToShow[index];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ModulePage(
                          moduleTitle: course.title,
                          chapters: course.getChapters(),
                          videoUrl: course.videoUrl,
                        ),
                      ),
                    );
                  },
                  child: CourseCard(
                    title: course.title,
                    instructor: course.instructor ?? 'No Instructor',
                    imageUrl: course.imageUrl ?? 'https://images.pexels.com/photos/1181677/pexels-photo-1181677.jpeg',
                    deskripsi: course.deskripsi,
                    lessonCount: course.getChapters().length,
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Future<Map<String, dynamic>?> fetchCourse() async {
    final doc = await FirebaseFirestore.instance.collection('modules').doc('flutter').get();
    if (doc.exists) {
      return doc.data();
    }
    return null;
  }

  Widget _buildFirestoreCourseCard() {
    return FutureBuilder<Map<String, dynamic>?>(
      future: fetchCourse(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text('No course found'));
        }
        final data = snapshot.data!;
        // Calculate lesson count from levels if available
        int lessonCount = 0;
        if (data['levels'] != null) {
          lessonCount = (data['levels'] as Map<String, dynamic>).length;
        }
        return CourseCard(
          title: data['title'] ?? 'No Title',
          instructor: data['instructor'] ?? 'No Instructor',
          imageUrl: data['imageUrl'] ?? 'https://images.pexels.com/photos/1181677/pexels-photo-1181677.jpeg',
          lessonCount: lessonCount,
        );
      },
    );
  }

  Widget _buildPopularCourses() {
    return Consumer<CourseProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (provider.error != null) {
          return Center(child: Text('Error: ${provider.error}'));
        }
        final courses = provider.courses;
        if (courses.isEmpty) {
          return const Center(child: Text('No course found'));
        }
        // Sort by rating descending, ambil 3 teratas
        final popularCourses = List.of(courses)
          ..sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
        final top3 = popularCourses.take(3).toList();
        return SizedBox(
          height: 340, // Increased height for larger cards
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: top3.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final course = top3[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ModulePage(
                        moduleTitle: course.title,
                        chapters: course.getChapters(),
                        videoUrl: course.videoUrl,
                      ),
                    ),
                  );
                },
                child: CourseCard(
                  title: course.title,
                  instructor: course.instructor ?? 'No Instructor',
                  imageUrl: course.imageUrl ?? 'https://images.pexels.com/photos/1181677/pexels-photo-1181677.jpeg',
                  deskripsi: course.deskripsi,
                  lessonCount: course.getChapters().length,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ProfileProvider>(
        builder: (context, profileProvider, child) {
          // Get username from ProfileProvider, fallback to 'User' if not available
          final String displayName = profileProvider.userProfile?.username ?? 'User';
          
          // Get avatar URL from ProfileProvider, fallback to default avatar
          final String avatarUrl = (profileProvider.userProfile?.avatar.isNotEmpty ?? false)
              ? profileProvider.userProfile!.avatar
              : "https://i.pravatar.cc/150?img=3";
          
    return SingleChildScrollView(
      controller: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section with Gradient
          Container(
            padding: EdgeInsets.fromLTRB(24, MediaQuery.of(context).padding.top + 20, 24, 32),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6C63FF), Color(0xFF4A45B1)],
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section
                Row(
                  children: [
                          GestureDetector(
                            onTap: () {
                              // Navigate to profile page
                              Navigator.pushNamed(context, '/profile');
                            },
                            child: Container(
                              padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 10,
                                    spreadRadius: 2,
                                  ),
                                ],
                      ),
                              child: CircleAvatar(
                                radius: 24,
                                backgroundImage: NetworkImage(avatarUrl),
                                backgroundColor: Colors.white,
                              ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                                  'Halo, $displayName',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const Text(
                            'Selamat datang kembali!',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'KuisApp',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Platform pembelajaran interaktif terbaik',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          
          // Content Section
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Carousel Section
                _buildCarousel(),
                const SizedBox(height: 32),
                
                // Popular Courses Section
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.trending_up_rounded,
                        color: Color(0xFF6C63FF),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Popular Courses',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kursus terpopuler yang dipilih oleh ribuan pelajar',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                _buildPopularCourses(),
                const SizedBox(height: 32),
                
                // Search Section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6C63FF).withOpacity(0.08),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterCourses,
                    decoration: InputDecoration(
                      hintText: 'Cari kursus yang ingin dipelajari...',
                      hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
                      prefixIcon: Container(
                        margin: const EdgeInsets.all(12),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.search_rounded,
                          color: Color(0xFF6C63FF),
                          size: 20,
                        ),
                      ),
                      suffixIcon: _isSearching ? IconButton(
                        onPressed: _clearSearch,
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: Colors.grey,
                            size: 16,
                          ),
                        ),
                      ) : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // All Courses Section
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF6C63FF).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.school_rounded,
                        color: Color(0xFF6C63FF),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'All Courses',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                const Text(
                  'Jelajahi semua kursus yang tersedia',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 20),
                _buildAllCoursesList(),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
        },
      ),
      backgroundColor: const Color(0xFFF5F6FA),
    );
  }
}

class QuizQuestionProvider with ChangeNotifier {
  final QuizQuestionService _service = QuizQuestionService();
  List<QuizQuestionModel> _questions = [];
  bool _isLoading = false;
  String? _error;

  List<QuizQuestionModel> get questions => _questions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchQuestionsForModule(String moduleId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _questions = await _service.fetchQuestionsForModule(moduleId);
      if (_questions.isEmpty) {
        _error = 'Kuis belum tersedia';
      }
    } catch (e) {
      _error = 'Kuis belum tersedia';
    }
    _isLoading = false;
    notifyListeners();
  }
}
