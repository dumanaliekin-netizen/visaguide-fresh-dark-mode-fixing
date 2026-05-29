import 'package:cloud_firestore/cloud_firestore.dart';

enum ApplicationStatus { draft, inProgress, submitted, approved, rejected }

class Application {
  final String id;
  final String userId;
  final String visaTypeId;
  final ApplicationStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, bool> documentChecklist;
  final DateTime? appointmentDate;

  // Sentinel used by copyWith to distinguish "caller passed null explicitly"
  // from "caller did not pass the parameter at all".
  static const Object _unset = Object();

  const Application({
    required this.id,
    required this.userId,
    required this.visaTypeId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.documentChecklist,
    this.appointmentDate,
  });

  factory Application.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Application(
      id: doc.id,
      userId: data['userId'] as String,
      visaTypeId: data['visaTypeId'] as String,
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => ApplicationStatus.draft,
      ),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      documentChecklist: Map<String, bool>.from(data['documentChecklist'] as Map? ?? {}),
      appointmentDate: data['appointmentDate'] != null
          ? (data['appointmentDate'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'userId': userId,
    'visaTypeId': visaTypeId,
    'status': status.name,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'documentChecklist': documentChecklist,
    if (appointmentDate != null)
      'appointmentDate': Timestamp.fromDate(appointmentDate!),
  };

  Application copyWith({
    ApplicationStatus? status,
    DateTime? updatedAt,
    Map<String, bool>? documentChecklist,
    Object? appointmentDate = _unset,
  }) => Application(
    id: id,
    userId: userId,
    visaTypeId: visaTypeId,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    documentChecklist: documentChecklist ?? this.documentChecklist,
    appointmentDate: identical(appointmentDate, _unset)
        ? this.appointmentDate
        : appointmentDate as DateTime?,
  );
}
