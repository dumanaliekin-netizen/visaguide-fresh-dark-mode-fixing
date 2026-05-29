import 'package:flutter/material.dart';

class VerificationResultScreen extends StatelessWidget {
  const VerificationResultScreen({
    super.key,
    required this.applicationId,
    required this.docId,
  });

  final String applicationId;
  final String docId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verification Result')),
      body: Center(child: Text('Verification for document: $docId')),
    );
  }
}
