import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:bakery_mobile/src/core/theme/app_radius.dart';
import 'package:bakery_mobile/src/core/theme/app_spacing.dart';

/// "Đăng nhập bằng Google" with the Google logo; disabled when [onPressed]
/// is null.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2C1810),
        minimumSize: const Size.fromHeight(50),
        side: BorderSide(color: Colors.brown.withValues(alpha: 0.25)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: const [
          _GoogleLogo(size: 18),
          Gap(AppSpacing.xs),
          Flexible(
            child: Text(
              'Đăng nhập bằng Google',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo({this.size = 20});
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: const _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final bluePaint = Paint()..color = const Color(0xFF4285F4);
    final greenPaint = Paint()..color = const Color(0xFF34A853);
    final yellowPaint = Paint()..color = const Color(0xFFFBBC05);
    final redPaint = Paint()..color = const Color(0xFFEA4335);

    // Blue horizontal bar
    final bluePath = Path()
      ..moveTo(w * 0.95, h * 0.5)
      ..lineTo(w * 0.5, h * 0.5)
      ..lineTo(w * 0.5, h * 0.35)
      ..lineTo(w * 0.93, h * 0.35)
      ..arcToPoint(
        Offset(w * 0.88, h * 0.72),
        radius: Radius.circular(w * 0.45),
      )
      ..close();
    canvas.drawPath(bluePath, bluePaint);

    // Green bottom arc
    final greenPath = Path()
      ..moveTo(w * 0.88, h * 0.72)
      ..arcToPoint(
        Offset(w * 0.28, h * 0.82),
        radius: Radius.circular(w * 0.45),
      )
      ..lineTo(w * 0.38, h * 0.64)
      ..arcToPoint(
        Offset(w * 0.76, h * 0.60),
        radius: Radius.circular(w * 0.28),
      )
      ..close();
    canvas.drawPath(greenPath, greenPaint);

    // Yellow left arc
    final yellowPath = Path()
      ..moveTo(w * 0.28, h * 0.82)
      ..arcToPoint(
        Offset(w * 0.28, h * 0.18),
        radius: Radius.circular(w * 0.45),
      )
      ..lineTo(w * 0.38, h * 0.36)
      ..arcToPoint(
        Offset(w * 0.38, h * 0.64),
        radius: Radius.circular(w * 0.28),
      )
      ..close();
    canvas.drawPath(yellowPath, yellowPaint);

    // Red top arc
    final redPath = Path()
      ..moveTo(w * 0.28, h * 0.18)
      ..arcToPoint(
        Offset(w * 0.78, h * 0.22),
        radius: Radius.circular(w * 0.45),
      )
      ..lineTo(w * 0.65, h * 0.38)
      ..arcToPoint(
        Offset(w * 0.38, h * 0.36),
        radius: Radius.circular(w * 0.28),
      )
      ..close();
    canvas.drawPath(redPath, redPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
