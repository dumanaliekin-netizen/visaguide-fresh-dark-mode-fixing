import 'package:cloud_firestore/cloud_firestore.dart';

class VerificationResult {
  final String id;
  final String applicationId;
  final String documentId;
  final bool isValid;
  final double confidence;
  final List<String> issues;
  final List<String> suggestions;
  final String rawAnalysis;
  final DateTime createdAt;

  const VerificationResult({
    required this.id,
    required this.applicationId,
    required this.documentId,
    required this.isValid,
    required this.confidence,
    required this.issues,
    required this.suggestions,
    required this.rawAnalysis,
    required this.createdAt,
  });

  factory VerificationResult.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return VerificationResult(
      id: doc.id,
      applicationId: data['applicationId'] as String,
      documentId: data['documentId'] as String,
      isValid: data['isValid'] as bool,
      confidence: (data['confidence'] as num).toDouble(),
      issues: List<String>.from(data['issues'] as List? ?? []),
      suggestions: List<String>.from(data['suggestions'] as List? ?? []),
      rawAnalysis: data['rawAnalysis'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}
