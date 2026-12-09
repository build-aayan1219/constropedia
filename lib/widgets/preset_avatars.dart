import 'package:flutter/material.dart';

class PresetAvatar {
  final String id;
  final String label;
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;

  const PresetAvatar({
    required this.id,
    required this.label,
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
  });
}

class PresetAvatars {
  static const String defaultId = 'architect';

  static const List<PresetAvatar> all = [
    PresetAvatar(
      id: 'architect',
      label: 'Architect',
      icon: Icons.architecture_rounded,
      backgroundColor: Color(0xFFD96A1C),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'engineer',
      label: 'Site Engineer',
      icon: Icons.engineering_rounded,
      backgroundColor: Color(0xFF1E293B),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'builder',
      label: 'Builder',
      icon: Icons.construction_rounded,
      backgroundColor: Color(0xFF3D6B4F),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'surveyor',
      label: 'Surveyor',
      icon: Icons.straighten_rounded,
      backgroundColor: Color(0xFF0284C7),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'structural',
      label: 'Structural',
      icon: Icons.apartment_rounded,
      backgroundColor: Color(0xFF7C3AED),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'safety',
      label: 'Safety Lead',
      icon: Icons.health_and_safety_rounded,
      backgroundColor: Color(0xFFDC2626),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'materials',
      label: 'Materials Lab',
      icon: Icons.science_rounded,
      backgroundColor: Color(0xFF0F766E),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'finishing',
      label: 'Finishing',
      icon: Icons.format_paint_rounded,
      backgroundColor: Color(0xFFB45309),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'inspector',
      label: 'Inspector',
      icon: Icons.verified_user_rounded,
      backgroundColor: Color(0xFF4338CA),
      foregroundColor: Colors.white,
    ),
    PresetAvatar(
      id: 'scholar',
      label: 'Learner',
      icon: Icons.school_rounded,
      backgroundColor: Color(0xFF475569),
      foregroundColor: Colors.white,
    ),
  ];

  static PresetAvatar byId(String? id) {
    if (id == null || id.isEmpty) return all.first;
    return all.firstWhere(
      (a) => a.id == id,
      orElse: () => all.first,
    );
  }
}

class UserAvatarCircle extends StatelessWidget {
  final String? avatarId;
  final double radius;

  const UserAvatarCircle({
    super.key,
    this.avatarId,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    final avatar = PresetAvatars.byId(avatarId);
    return CircleAvatar(
      radius: radius,
      backgroundColor: avatar.backgroundColor,
      child: Icon(
        avatar.icon,
        color: avatar.foregroundColor,
        size: radius * 0.95,
      ),
    );
  }
}
