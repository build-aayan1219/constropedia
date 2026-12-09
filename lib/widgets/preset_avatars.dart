import 'package:flutter/material.dart';

class PresetAvatar {
  final String id;
  final String label;
  final bool isGirl;
  final Color skinColor;
  final Color hairColor;
  final Color shirtColor;
  final Color backgroundColor;

  const PresetAvatar({
    required this.id,
    required this.label,
    required this.isGirl,
    required this.skinColor,
    required this.hairColor,
    required this.shirtColor,
    required this.backgroundColor,
  });
}

class PresetAvatars {
  static const String defaultId = 'boy_1';

  static const List<PresetAvatar> all = [
    // 5 Boy Learner Avatars
    PresetAvatar(
      id: 'boy_1',
      label: 'Aarav',
      isGirl: false,
      skinColor: Color(0xFFF2C6A0),
      hairColor: Color(0xFF1F1B18),
      shirtColor: Color(0xFFD9A326),
      backgroundColor: Color(0xFFFBF3DC),
    ),
    PresetAvatar(
      id: 'boy_2',
      label: 'Rohan',
      isGirl: false,
      skinColor: Color(0xFFC68642),
      hairColor: Color(0xFF2C1E16),
      shirtColor: Color(0xFF1E293B),
      backgroundColor: Color(0xFFE2E8F0),
    ),
    PresetAvatar(
      id: 'boy_3',
      label: 'Liam',
      isGirl: false,
      skinColor: Color(0xFFF8D9C0),
      hairColor: Color(0xFF6B4423),
      shirtColor: Color(0xFF2E6F4E),
      backgroundColor: Color(0xFFE3F0E8),
    ),
    PresetAvatar(
      id: 'boy_4',
      label: 'Noah',
      isGirl: false,
      skinColor: Color(0xFF8D5524),
      hairColor: Color(0xFF141414),
      shirtColor: Color(0xFF0284C7),
      backgroundColor: Color(0xFFE0F2FE),
    ),
    PresetAvatar(
      id: 'boy_5',
      label: 'Kenji',
      isGirl: false,
      skinColor: Color(0xFFF3CFA4),
      hairColor: Color(0xFF171717),
      shirtColor: Color(0xFFB38012),
      backgroundColor: Color(0xFFFEF3C7),
    ),
    // 5 Girl Learner Avatars
    PresetAvatar(
      id: 'girl_1',
      label: 'Ananya',
      isGirl: true,
      skinColor: Color(0xFFD9A077),
      hairColor: Color(0xFF1C1917),
      shirtColor: Color(0xFFD9A326),
      backgroundColor: Color(0xFFFBF3DC),
    ),
    PresetAvatar(
      id: 'girl_2',
      label: 'Maya',
      isGirl: true,
      skinColor: Color(0xFF8D5524),
      hairColor: Color(0xFF141414),
      shirtColor: Color(0xFF7C3AED),
      backgroundColor: Color(0xFFEDE9FE),
    ),
    PresetAvatar(
      id: 'girl_3',
      label: 'Sofia',
      isGirl: true,
      skinColor: Color(0xFFF5CBA7),
      hairColor: Color(0xFF5C3A21),
      shirtColor: Color(0xFF2E6F4E),
      backgroundColor: Color(0xFFE3F0E8),
    ),
    PresetAvatar(
      id: 'girl_4',
      label: 'Chloe',
      isGirl: true,
      skinColor: Color(0xFFFADBC8),
      hairColor: Color(0xFFA66E38),
      shirtColor: Color(0xFF0284C7),
      backgroundColor: Color(0xFFE0F2FE),
    ),
    PresetAvatar(
      id: 'girl_5',
      label: 'Zara',
      isGirl: true,
      skinColor: Color(0xFFC68642),
      hairColor: Color(0xFF261C15),
      shirtColor: Color(0xFF1E293B),
      backgroundColor: Color(0xFFE2E8F0),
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
    final size = radius * 2;
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        color: avatar.backgroundColor,
        child: CustomPaint(
          painter: _LearnerAvatarPainter(avatar),
          size: Size(size, size),
        ),
      ),
    );
  }
}

class _LearnerAvatarPainter extends CustomPainter {
  final PresetAvatar avatar;

  _LearnerAvatarPainter(this.avatar);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Shoulders / shirt
    final shirtPaint = Paint()..color = avatar.shirtColor;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.96),
        width: w * 0.78,
        height: h * 0.46,
      ),
      shirtPaint,
    );

    // Neck
    final skinPaint = Paint()..color = avatar.skinColor;
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.68),
        width: w * 0.18,
        height: h * 0.16,
      ),
      skinPaint,
    );

    // Back hair for girls
    final hairPaint = Paint()..color = avatar.hairColor;
    if (avatar.isGirl) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * 0.5, h * 0.50),
            width: w * 0.52,
            height: h * 0.50,
          ),
          Radius.circular(w * 0.24),
        ),
        hairPaint,
      );
    }

    // Head
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.44),
      w * 0.21,
      skinPaint,
    );

    // Top hair
    if (avatar.isGirl) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 0.42), radius: w * 0.22),
        3.14,
        3.14,
        true,
        hairPaint,
      );
    } else {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(w * 0.5, h * 0.40), radius: w * 0.22),
        3.0,
        3.4,
        true,
        hairPaint,
      );
    }

    // Eyes
    final eyePaint = Paint()..color = const Color(0xFF1F1F1F);
    canvas.drawCircle(Offset(w * 0.43, h * 0.45), w * 0.022, eyePaint);
    canvas.drawCircle(Offset(w * 0.57, h * 0.45), w * 0.022, eyePaint);

    // Subtle smile
    final smilePaint = Paint()
      ..color = const Color(0xFF5A3825)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.025).clamp(1.2, 2.5)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.50),
        width: w * 0.14,
        height: h * 0.09,
      ),
      0.2,
      2.7,
      false,
      smilePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LearnerAvatarPainter oldDelegate) =>
      oldDelegate.avatar.id != avatar.id;
}
