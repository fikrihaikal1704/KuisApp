import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class CourseService {
  Future<List<CourseModel>> fetchCourses() async {
    final snapshot = await FirebaseFirestore.instance.collection('modules').get();
    return snapshot.docs.map((doc) => CourseModel.fromFirestore(doc)).toList();
  }
} 