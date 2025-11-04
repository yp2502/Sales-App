import 'package:addmission_app/services/variables.dart';
import 'package:addmission_app/third_page/task_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods {
  Map<String, dynamic>? querySnapshot;

  Future addStudentDetails(Map<String, dynamic> studentInfoMap, String id) async {
    return await FirebaseFirestore.instance
        .collection(Variables.collectionName)
        .doc(id)
        .set(studentInfoMap);
  }

  Future<Stream<QuerySnapshot<Map<String, dynamic>>>> getStudentDetails() async {
    try {
      var querySnapshotStream = FirebaseFirestore.instance.collection(Variables.collectionName);
      return querySnapshotStream.snapshots();
    } catch (e) {
      print('Error fetching student details stream: $e');
      rethrow;
    }
  }

  Future deleteStudentDetail(String id) async {
    try {
      return await FirebaseFirestore.instance.collection(Variables.collectionName).doc(id).delete();
    } catch (e) {
      print('Error deleting student detail: $e');
      rethrow;
    }
  }

  Future<void> addCallHistory(String contactId, List<Map<String, dynamic>> callLogs) async {
    try {
      await FirebaseFirestore.instance.collection("CallLogs").doc(contactId).set({
        'callHistory': callLogs,
      });
    } catch (e) {
      print('Error adding call logs: $e');
      rethrow;
    }
  }

  Future<void> debugFirestoreCollection() async {
    try {
      var collection = FirebaseFirestore.instance.collection(Variables.collectionName);
      var snapshot = await collection.get();
      for (var doc in snapshot.docs) {
        print('Document ID: ${doc.id}, Data: ${doc.data()}');
      }
    } catch (e) {
      print('Error debugging Firestore collection: $e');
    }
  }


  final CollectionReference studentsCollection = FirebaseFirestore.instance.collection('students');

  Future<void> updateStudentDetails(Map<String, dynamic> studentData, String contactName) async {
    try {
      await studentsCollection.doc(contactName).set(studentData, SetOptions(merge: true));
    } catch (e) {
      print("Error updating student details: $e");
      throw e;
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
      throw e;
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
    await FirebaseFirestore.instance.collection('CallLogs').doc('${Variables.collectionName}').set({});
  } catch (e) {
    print('Error creating CallLogs collection: $e');
    rethrow;
  }
}

final CollectionReference callLogsCollection = FirebaseFirestore.instance.collection('CallLogs');

Future<void> addCallLogs(String contactId, List<Map<String, dynamic>> callLogs) async {
  try {
    await FirebaseFirestore.instance.collection("CallLogs").doc(contactId).set({
      'callLogs': callLogs,
    });
  } catch (e) {
    print('Error adding call logs: $e');
    rethrow;
  }
}

Future<Map<String, dynamic>> getCallLogs(String contactId) async {
  try {
    DocumentSnapshot snapshot = await FirebaseFirestore.instance.collection("CallLogs").doc(contactId).get();
    if (snapshot.exists) {
      return snapshot.data() as Map<String, dynamic>;
    }
    return {};
  } catch (e) {
    print('Error getting call logs: $e');
    rethrow;
  }
}
final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> saveTask(String contactId, Map<String, dynamic> taskData) async {
    try {
      // Create a new document reference to get an ID
      DocumentReference docRef = firestore
          .collection('contacts')
          .doc(contactId)
          .collection('tasks')
          .doc();

      // Add the ID to the task data
      taskData['id'] = docRef.id;

      // Save the task with the ID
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
          doc.id  // Pass the document ID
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
      // Get all contacts
      QuerySnapshot contactsSnapshot = await firestore
          .collection('contacts')
          .get();

      List<TaskModel> allTasks = [];

      // For each contact, get their tasks
      for (var contact in contactsSnapshot.docs) {
        QuerySnapshot tasksSnapshot = await firestore
            .collection('contacts')
            .doc(contact.id)
            .collection('tasks')
            .get();

        // Convert tasks to TaskModel objects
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

