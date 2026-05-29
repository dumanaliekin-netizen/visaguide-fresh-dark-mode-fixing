import 'package:cloud_firestore/cloud_firestore.dart';

enum DocumentStatus { pending, uploaded, pendingVerification, verified, rejected }

class DocumentSubmission {
  final String id;
  final String documentId;
  final String applicationId;
  final DocumentStatus status;
  final String? storageUrl;
  final String? storagePath;
  final DateTime? uploadedAt;
  final DateTime createdAt;
  final Map<String, dynamic>? verificationResult;

  const DocumentSubmission({
    required this.id,
    required this.documentId,
    required this.applicationId,
    required this.status,
    this.storageUrl,
    this.storagePath,
    this.uploadedAt,
    required this.createdAt,
    this.verificationResult,
  });

  factory DocumentSubmission.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return DocumentSubmission(
      id: doc.id,
      documentId: data['documentId'] as String,
      applicationId: data['applicationId'] as String,
      status: DocumentStatus.values.firstWhere(
        (e) => e.name == data['status'],
        orElse: () => DocumentStatus.pending,
      ),
      storageUrl: data['storageUrl'] as String?,
      storagePath: data['storagePath'] as String?,
      uploadedAt: data['uploadedAt'] != null
          ? (data['uploadedAt'] as Timestamp).toDate()
          : null,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      verificationResult: data['verificationResult'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toFirestore() => {
    'documentId': documentId,
    'applicationId': applicationId,
    'status': status.name,
    if (storageUrl != null) 'storageUrl': storageUrl,
    if (uploadedAt != null) 'uploadedAt': Timestamp.fromDate(uploadedAt!),
    'createdAt': Timestamp.fromDate(createdAt),
    if (verificationResult != null) 'verificationResult': verificationResult,
  };
}
