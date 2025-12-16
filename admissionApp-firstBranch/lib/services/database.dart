import 'package:addmission_app/services/variables.dart';
import 'package:addmission_app/third_page/task_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  Map<String, dynamic>? querySnapshot;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  
  // Use 'students' explicitly as the main leads collection for consistency with Home.dart
  final CollectionReference studentsCollection = FirebaseFirestore.instance.collection('students');
  final CollectionReference callLogsCollection = FirebaseFirestore.instance.collection('CallLogs');

  // --- CORE STUDENT/LEAD METHODS ---

  Future addStudentDetails(Map<String, dynamic> studentInfoMap, String id) async {
    // Uses studentsCollection ('students')
    return await studentsCollection
        .doc(id)
        .set(studentInfoMap);
  }

  Future<Stream<QuerySnapshot<Map<String, dynamic>>>> getStudentDetails() async {
    try {
      // Uses studentsCollection ('students')
      return studentsCollection.snapshots() as Stream<QuerySnapshot<Map<String, dynamic>>>;
    } catch (e) {
      print('Error fetching student details stream: $e');
      rethrow;
    }
  }

  Future deleteStudentDetail(String id) async {
    try {
      // Uses studentsCollection ('students')
      return await studentsCollection.doc(id).delete();
    } catch (e) {
      print('Error deleting student detail: $e');
      rethrow;
    }
  }

  Future<void> updateStudentDetails(Map<String, dynamic> studentData, String contactName) async {
    try {
      // Uses studentsCollection ('students')
      await studentsCollection.doc(contactName).set(studentData, SetOptions(merge: true));
    } catch (e) {
      print("Error updating student details: $e");
      rethrow;
    }
  }
  
  Future<Map<String, dynamic>?> fetchStudentDetailById(String contactName) async {
    try {
      DocumentSnapshot documentSnapshot = await studentsCollection.doc(contactName).get();
      
      if (documentSnapshot.exists) {
        return documentSnapshot.data() as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print("Error fetching student details: $e");
      rethrow;
    }
  }
  
  // Debug method uses the explicit studentsCollection reference
  Future<void> debugFirestoreCollection() async {
    try {
      var snapshot = await studentsCollection.get();
      for (var doc in snapshot.docs) {
        print('Document ID: ${doc.id}, Data: ${doc.data()}');
      }
    } catch (e) {
      print('Error debugging Firestore collection: $e');
    }
  }

  // --- CALL LOGS METHODS ---

  Future<void> addCallHistory(String contactId, List<Map<String, dynamic>> callLogs) async {
    try {
      await firestore.collection("CallLogs").doc(contactId).set({
        'callHistory': callLogs,
      });
    } catch (e) {
      print('Error adding call logs: $e');
      rethrow;
    }
  }

  Future<void> addSingleCallLog(String contactId, Map<String, dynamic> callLogData) async {
    try {
      await callLogsCollection.doc(contactId).update({
        'callLogs': FieldValue.arrayUnion([callLogData]),
      });
    } catch (e) {
      print('Error adding call log: $e');
      rethrow;
    }
  }
  
  Future<void> createCallLogsCollection() async {
    try {
      await firestore.collection('CallLogs').doc('${Variables.collectionName}').set({});
    } catch (e) {
      print('Error creating CallLogs collection: $e');
      rethrow;
    }
  }

  Future<void> addCallLogs(String contactId, List<Map<String, dynamic>> callLogs) async {
    try {
      await firestore.collection("CallLogs").doc(contactId).set({
        'callLogs': callLogs,
      });
    } catch (e) {
      print('Error adding call logs: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCallLogs(String contactId) async {
    try {
      DocumentSnapshot snapshot = await firestore.collection("CallLogs").doc(contactId).get();
      if (snapshot.exists) {
        return snapshot.data() as Map<String, dynamic>;
      }
      return {};
    } catch (e) {
      print('Error getting call logs: $e');
      rethrow;
    }
  }
  
  // --- TASK METHODS ---
  
  Future<void> saveTask(String contactId, Map<String, dynamic> taskData) async {
    try {
      DocumentReference docRef = firestore
          .collection('contacts')
          .doc(contactId)
          .collection('tasks')
          .doc();

      taskData['id'] = docRef.id;

      await docRef.set(taskData);
    } catch (e) {
      print('Error saving task: $e');
      throw e;
    }
  }

  Future<List<TaskModel>> fetchTasks(String contactId) async {
    try {
      QuerySnapshot querySnapshot = await firestore
          .collection('contacts')
          .doc(contactId)
          .collection('tasks')
          .get();

      return querySnapshot.docs.map((doc) {
        return TaskModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id 
        );
      }).toList();
    } catch (e) {
      print('Error fetching tasks: $e');
      throw e;
    }
  }

  Future<void> deleteTask(String contactId, String taskId) async {
    try {
      await firestore
          .collection('contacts')
          .doc(contactId)
          .collection('tasks')
          .doc(taskId)
          .delete();
    } catch (e) {
      print('Error deleting task: $e');
      throw e;
    }
  }
  
  Future<List<TaskModel>> fetchAllTasks() async {
    try {
      QuerySnapshot contactsSnapshot = await firestore
          .collection('contacts')
          .get();

      List<TaskModel> allTasks = [];

      for (var contact in contactsSnapshot.docs) {
        QuerySnapshot tasksSnapshot = await firestore
            .collection('contacts')
            .doc(contact.id)
            .collection('tasks')
            .get();

        var contactTasks = tasksSnapshot.docs.map((doc) {
          return TaskModel.fromMap(
            doc.data() as Map<String, dynamic>,
            doc.id
          );
        }).toList();

        allTasks.addAll(contactTasks);
      }

      return allTasks;
    } catch (e) {
      print('Error fetching all tasks: $e');
      throw e;
    }
  }

  getAllStudentDetails() {}

  getLAStudentDetails() {}

  getFilteredStudentDetails(String leadType) {}
}