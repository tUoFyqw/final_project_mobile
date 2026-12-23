import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/task.dart';

/// All the Cloud Firestore work for one signed-in user.
///
/// The data is stored as:
///   users/{uid}                     -> the profile document
///   users/{uid}/tasks/{taskId}      -> one document per task
///
/// Putting the tasks *inside* the user document means a security rule as
/// short as "uid must match" already stops any user reading another user's
/// tasks (see firestore.rules).
class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Which user's tasks this object works on.
  final String uid;

  TaskService(this.uid);

  /// The tasks sub-collection of the current user.
  CollectionReference<Map<String, dynamic>> get _tasks {
    return _db.collection('users').doc(uid).collection('tasks');
  }

  /// The profile document of the current user.
  DocumentReference<Map<String, dynamic>> get _profile {
    return _db.collection('users').doc(uid);
  }

  // ---- READ ----------------------------------------------------------------

  /// A live list of tasks, newest deadline last.
  ///
  /// `snapshots()` is a Stream: Firestore pushes a new list every time a
  /// document is added, edited or deleted, so the UI updates by itself.
  /// `.map(...)` converts the raw documents into real Task objects, so the
  /// rest of the app works with objects and never with Maps.
  Stream<List<Task>> watchTasks() {
    return _tasks.orderBy('dueDate').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Task.fromFirestore(doc.id, doc.data());
      }).toList();
    });
  }

  /// A live view of the profile document (name, country, ...).
  Stream<Map<String, dynamic>> watchProfile() {
    return _profile.snapshots().map((doc) => doc.data() ?? <String, dynamic>{});
  }

  /// Reads the profile document one single time, instead of watching it.
  /// Used at start-up to find out which country the holidays belong to.
  Future<Map<String, dynamic>> getProfileOnce() async {
    final DocumentSnapshot<Map<String, dynamic>> doc = await _profile.get();
    return doc.data() ?? <String, dynamic>{};
  }

  // ---- WRITE ---------------------------------------------------------------

  /// Adds a new document. Firestore creates the id for us.
  Future<void> addTask(Task task) async {
    await _tasks.add(task.toMap());
  }

  /// Overwrites the document that has the same id as the task.
  Future<void> updateTask(Task task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }

  /// Changes one field only — used by the checkbox in the list.
  Future<void> setDone(String taskId, bool isDone) async {
    await _tasks.doc(taskId).update({'isDone': isDone});
  }

  Future<void> deleteTask(String taskId) async {
    await _tasks.doc(taskId).delete();
  }

  /// Saves the country used for the holiday API request.
  Future<void> setCountry(String countryCode) async {
    await _profile.update({'countryCode': countryCode});
  }
}
