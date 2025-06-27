import 'package:cloud_firestore/cloud_firestore.dart';
import '../pages/module_page.dart';

class CourseModel {
  final String id;
  final String? _title;
  final String? deskripsi;
  final String? imageUrl;
  final String? instructor;
  final double? rating;
  final Map<String, dynamic>? levels;
  final String? videoUrl;

  CourseModel({
    required this.id,
    String? title,
    this.deskripsi,
    this.imageUrl,
    this.instructor,
    this.rating,
    this.levels,
    this.videoUrl,
  }) : _title = title;

  String get title => _title ?? id;

  factory CourseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CourseModel(
      id: doc.id,
      title: data['title'],
      deskripsi: data['deskripsi'],
      imageUrl: data['imageUrl'],
      instructor: data['instructor'] ?? data['pencipta'],
      rating: (data['rating'] is int)
          ? (data['rating'] as int).toDouble()
          : (data['rating'] as double?) ?? 0.0,
      levels: data['levels'],
      videoUrl: data['videoUrl'],
    );
  }

  List<Chapter> getChapters() {
    if (levels == null) return [];
    final List<Chapter> chapters = [];
    
    // Convert entries to list for sorting
    final entries = levels!.entries.toList();
    
    print('Original entries: ${entries.map((e) => '${e.key}: ${e.value}').toList()}');
    
    // Try different sorting strategies
    entries.sort((a, b) {
      final aValue = a.value as Map<String, dynamic>;
      final bValue = b.value as Map<String, dynamic>;
      
      // Strategy 1: Check for explicit 'order' field
      final aOrder = aValue['order'];
      final bOrder = bValue['order'];
      
      if (aOrder != null && bOrder != null) {
        print('Using order field: $aOrder vs $bOrder');
        if (aOrder is int && bOrder is int) {
          return aOrder.compareTo(bOrder);
        }
        return aOrder.toString().compareTo(bOrder.toString());
      }
      
      // Strategy 2: Check for 'level' field
      final aLevel = aValue['level'];
      final bLevel = bValue['level'];
      
      if (aLevel != null && bLevel != null) {
        print('Using level field: $aLevel vs $bLevel');
        if (aLevel is int && bLevel is int) {
          return aLevel.compareTo(bLevel);
        }
        return aLevel.toString().compareTo(bLevel.toString());
      }
      
      // Strategy 3: Try to parse keys as numbers
      final aKeyNum = int.tryParse(a.key);
      final bKeyNum = int.tryParse(b.key);
      
      if (aKeyNum != null && bKeyNum != null) {
        print('Using numeric keys: $aKeyNum vs $bKeyNum');
        return aKeyNum.compareTo(bKeyNum);
      }
      
      // Strategy 4: Check if keys contain numbers
      final aKeyMatch = RegExp(r'(\d+)').firstMatch(a.key);
      final bKeyMatch = RegExp(r'(\d+)').firstMatch(b.key);
      
      if (aKeyMatch != null && bKeyMatch != null) {
        final aNum = int.parse(aKeyMatch.group(1)!);
        final bNum = int.parse(bKeyMatch.group(1)!);
        print('Using extracted numbers: $aNum vs $bNum');
        return aNum.compareTo(bNum);
      }
      
      // Strategy 5: Alphabetical sorting as fallback
      print('Using alphabetical sorting: ${a.key} vs ${b.key}');
      return a.key.compareTo(b.key);
    });
    
    print('Sorted entries: ${entries.map((e) => e.key).toList()}');
    
    // Create chapters from sorted entries
    entries.forEach((entry) {
      final key = entry.key;
      final value = entry.value as Map<String, dynamic>;
      chapters.add(
        Chapter(
          title: key,
          duration: value['durasi'] ?? '-',
          content: value['isi'] ?? '-',
        ),
      );
    });
    
    print('Final chapter order: ${chapters.map((c) => c.title).toList()}');
    
    return chapters;
  }
} 