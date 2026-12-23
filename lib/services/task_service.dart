import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final String uid;

  TaskService(this.uid);

  CollectionReference<Map<String, dynamic>> get _tasks {
    return _db.collection('users').doc(uid).collection('tasks');
  }

  DocumentReference<Map<String, dynamic>> get _profile {
    return _db.collection('users').doc(uid);
  }

  Stream<List<Task>> watchTasks() {
    return _tasks.orderBy('dueDate').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Task.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  Stream<Map<String, dynamic>> watchProfile() {
    return _profile.snapshots().map((doc) => doc.data() ?? <String, dynamic>{});
  }

  Future<Map<String, dynamic>> getProfileOnce() async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _profile.get();
    return doc.data() ?? <String, dynamic>{};
  }

  Future<void> addTask(Task task) async {
    await _tasks.add(task.toMap());
  }

  Future<void> updateTask(Task task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }

  Future<void> setDone(String taskId, bool isDone) async {
    await _tasks.doc(taskId).update({'isDone': isDone});
  }

  Future<void> deleteTask(String taskId) async {
    await _tasks.doc(taskId).delete();
  }

  Future<void> setCountry(String countryCode) async {
    await _profile.update({'countryCode': countryCode});
  }
}
