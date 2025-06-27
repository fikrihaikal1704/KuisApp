import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'chapter_content_page.dart';
import 'quiz_page.dart';
import '../services/certificate_service.dart';
import 'package:url_launcher/url_launcher.dart';

class Chapter {
  final String title;
  final String duration;
  final String content;
  bool isCompleted;

  Chapter({
    required this.title,
    required this.duration,
    required this.content,
    this.isCompleted = false,
  });
}

class ModulePage extends StatefulWidget {
  final String moduleTitle;
  final List<Chapter> chapters;
  final String? videoUrl;

  const ModulePage({
    Key? key,
    required this.moduleTitle,
    required this.chapters,
    this.videoUrl,
  }) : super(key: key);

  @override
  State<ModulePage> createState() => _ModulePageState();
}

class _ModulePageState extends State<ModulePage> {
  late List<Chapter> _chapters;
  bool _allChaptersCompleted = false;
  bool _quizCompleted = false;
  double _quizScore = 0.0;
  String _userName = '';

  @override
  void initState() {
    super.initState();
    _chapters = List.from(widget.chapters);
    _loadCompletionStatus();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString('userName') ?? 'User';
    });
  }

  Future<void> _loadCompletionStatus() async {
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < _chapters.length; i++) {
      final isCompleted = prefs.getBool('${widget.moduleTitle}_chapter_$i') ?? false;
      _chapters[i].isCompleted = isCompleted;
    }
    _checkAllChaptersCompleted();
    _quizCompleted = prefs.getBool('allQuizzesCompleted') ?? false;
    _quizScore = prefs.getDouble('${widget.moduleTitle}_quiz_score') ?? 0.0;
    setState(() {});
  }

  Future<void> _updateChapterCompletion(int index, bool isCompleted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('${widget.moduleTitle}_chapter_$index', isCompleted);
    _chapters[index].isCompleted = isCompleted;
    _checkAllChaptersCompleted();
    setState(() {});
  }

  void _checkAllChaptersCompleted() {
    _allChaptersCompleted = _chapters.every((chapter) => chapter.isCompleted);
    if (_allChaptersCompleted) {
      _updateAllChaptersCompleted();
    }
  }

  Future<void> _updateAllChaptersCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('allChaptersCompleted', true);
  }

  double get _completionPercentage {
    if (_chapters.isEmpty) return 0;
    final completedChapters =
        _chapters.where((chapter) => chapter.isCompleted).length;
    return completedChapters / _chapters.length;
  }

  Future<void> _openChapter(int index) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChapterContentPage(
          chapter: _chapters[index],
          chapterIndex: index,
          totalChapters: _chapters.length,
          moduleTitle: widget.moduleTitle,
          onNavigateChapter: (newIndex) {
            Future.delayed(Duration(milliseconds: 200), () {
              _openChapter(newIndex);
            });
          },
        ),
      ),
    );
    await _loadCompletionStatus();
    setState(() {});
  }

  String? getYoutubeId(String url) {
    final regExp = RegExp(r'(?:v=|be/|embed/|shorts/|youtu.be/|watch\?v=)([\w-]{11})');
    final match = regExp.firstMatch(url);
    return match != null ? match.group(1) : null;
  }

  void _launchYoutube(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    print('Launching: $uri');
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak bisa membuka link YouTube')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canDownloadCertificate = _allChaptersCompleted && _quizCompleted && _quizScore >= 0.75;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: Text(
          widget.moduleTitle,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6C63FF), Color(0xFF4A45B1)],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 220),
            children: [
              if (widget.videoUrl != null && widget.videoUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Video Pembelajaran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      const SizedBox(height: 8),
                      Builder(
                        builder: (context) {
                          final videoId = getYoutubeId(widget.videoUrl!);
                          if (videoId == null) {
                            return Text(widget.videoUrl!, style: const TextStyle(color: Colors.blue));
                          }
                          final thumbUrl = 'https://img.youtube.com/vi/$videoId/0.jpg';
                          print('Thumb URL: $thumbUrl');
                          return GestureDetector(
                            onTap: () => _launchYoutube(context, widget.videoUrl!),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Stack(
                                children: [
                                  Image.network(
                                    thumbUrl,
                                    fit: BoxFit.cover,
                                    height: 200,
                                    width: double.infinity,
                                  ),
                                  const Positioned(
                                    top: 0,
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Center(
                                      child: Icon(Icons.play_circle_fill, color: Colors.white, size: 64),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ...List.generate(_chapters.length, (index) {
                final chapter = _chapters[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    leading: Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF4A45B1)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      chapter.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF2D3142),
                      ),
                    ),
                    subtitle: Text(
                      chapter.duration,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    onTap: () => _openChapter(index),
                  ),
                );
              }),
              // Quiz Button Section
              if (_completionPercentage == 1.0) ...[
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => QuizPage(
                              moduleTitle: widget.moduleTitle,
                            ),
                          ),
                        ).then((_) => _loadCompletionStatus());
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFF6C63FF).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.quiz_rounded,
                                color: Color(0xFF6C63FF),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Mulai Kuis',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3142),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Test pemahaman Anda tentang ${widget.moduleTitle}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: Color(0xFF6C63FF),
                              size: 20,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              decoration: BoxDecoration(
                color: Colors.white,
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Progres Belajar',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF2D3142),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF6C63FF).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${(_completionPercentage * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF6C63FF),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: _completionPercentage,
                      backgroundColor: const Color(0xFF6C63FF).withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                      minHeight: 8,
                    ),
                  ),
                  if (canDownloadCertificate) ...[
                    const SizedBox(height: 24),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          try {
                            await CertificateService().generateAndShareCertificate(
                              userName: _userName,
                              courseName: widget.moduleTitle,
                              completionDate: DateTime.now(),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Sertifikat berhasil dibuat dan siap dibagikan!')),
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Gagal membuat sertifikat: $e')),
                            );
                          }
                        },
                        icon: const Icon(Icons.download, color: Colors.white),
                        label: const Text(
                          'Download Sertifikat',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6C63FF),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                          elevation: 4,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}