import 'package:flutter/material.dart';

class CandidateProfile {
  final String id;
  final String name;
  final int age;
  final String city;
  final String distance;
  final String bio;
  final List<String> interests;
  final Color cardColor; // Warna avatar sementara sebelum foto asli dari server
  final bool isMutualLike; // Simulasi apakah dia juga sudah like kita

  const CandidateProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.city,
    required this.distance,
    required this.bio,
    required this.interests,
    required this.cardColor,
    this.isMutualLike = false,
  });
}
