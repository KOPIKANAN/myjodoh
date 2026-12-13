import 'package:flutter/material.dart';

class CandidateProfile {
  final String id;
  final String name;
  final int age;
  final String city;
  final String distance;
  final String bio;
  final List<String> interests;
  final Color cardColor;
  final bool isMutualLike;
  final String? photoUrl;
  final List<String> photos;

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
    this.photoUrl,
    this.photos = const [],
  });
}
