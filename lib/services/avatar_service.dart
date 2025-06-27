import 'package:cloud_firestore/cloud_firestore.dart';

class AvatarService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<String>> fetchAvatarUrls() async {
    try {
      final docSnapshot =
          await _firestore.collection('avatar').doc('image').get();
      if (docSnapshot.exists) {
        final data = docSnapshot.data() as Map<String, dynamic>;
        // The values are the URLs, so we just need to extract them and sort by key.
        final sortedEntries = data.entries.toList()
          ..sort((a, b) => a.key.compareTo(b.key));
        return sortedEntries.map((entry) => entry.value.toString()).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching avatar URLs: $e');
      rethrow;
    }
  }
} 