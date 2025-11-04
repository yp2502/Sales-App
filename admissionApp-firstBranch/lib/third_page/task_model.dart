class TaskModel {
  String? id;  // Added id field
  final String followUpDate;
  final String refClient;
  final String workType;
  final String workDetails;
  final String priority;
  final String remindLater;
  final String startTime;
  final String endTime;
  final String assign;
  final String accompaniedBy;
  final String deadline;
  final String reference;
  final String workStatus;
  final String remark;

  TaskModel({
    this.id,  // Added to constructor
    required this.followUpDate,
    required this.refClient,
    required this.workType,
    required this.workDetails,
    required this.priority,
    required this.remindLater,
    required this.startTime,
    required this.endTime,
    required this.assign,
    required this.accompaniedBy,
    required this.deadline,
    required this.reference,
    required this.workStatus,
    required this.remark,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,  // Added to map
      'followUpDate': followUpDate,
      'refClient': refClient,
      'workType': workType,
      'workDetails': workDetails,
      'priority': priority,
      'remindLater': remindLater,
      'startTime': startTime,
      'endTime': endTime,
      'assign': assign,
      'accompaniedBy': accompaniedBy,
      'deadline': deadline,
      'reference': reference,
      'workStatus': workStatus,
      'remark': remark,
    };
  }

  factory TaskModel.fromMap(Map<String, dynamic> map, String documentId) {
    return TaskModel(
      id: documentId,  // Use document ID from Firestore
      followUpDate: map['followUpDate'] ?? '',
      refClient: map['refClient'] ?? '',
      workType: map['workType'] ?? '',
      workDetails: map['workDetails'] ?? '',
      priority: map['priority'] ?? '',
      remindLater: map['remindLater'] ?? '',
      startTime: map['startTime'] ?? '',
      endTime: map['endTime'] ?? '',
      assign: map['assign'] ?? '',
      accompaniedBy: map['accompaniedBy'] ?? '',
      deadline: map['deadline'] ?? '',
      reference: map['reference'] ?? '',
      workStatus: map['workStatus'] ?? '',
      remark: map['remark'] ?? '',
    );
  }
}