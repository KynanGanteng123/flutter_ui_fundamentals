import 'package:flutter/material.dart';

import '../constants/student_identity.dart';

/// Menampilkan identitas mahasiswa (NIM & Nama) secara konsisten di seluruh screen.
class IdentityBanner extends StatelessWidget {
  const IdentityBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Text(
        '$studentId • $studentName',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0D3B66),
        ),
      ),
    );
  }
}
