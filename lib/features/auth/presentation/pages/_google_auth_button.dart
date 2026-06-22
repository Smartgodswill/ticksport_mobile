import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/theme_barrel.dart';

class GoogleAuthButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;

  const GoogleAuthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 54.h,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.darkSurface,
          disabledBackgroundColor: AppColors.darkOverlay,
          side: BorderSide(color: AppColors.darkBorder, width: 1.5.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md.r),
          ),
        ),
        child: isLoading
            ? SizedBox(
                width: 22.r,
                height: 22.r,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.brandGreen,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomPaint(
                    size: Size(22.r, 22.r),
                    painter: const _GoogleGPainter(),
                  ),
                  SizedBox(width: 12.w),
                  Text(
                    label,
                    style: TextStyle(
                      color: AppColors.darkTextPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final sw = size.width * 0.15;
    final rect = Rect.fromCircle(center: Offset(cx, cy), radius: r - sw / 2);

    Paint arc(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = sw
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, _rad(300), _rad(120), false, arc(const Color(0xFFEA4335)));
    canvas.drawArc(rect, _rad(60), _rad(90), false, arc(const Color(0xFFFBBC05)));
    canvas.drawArc(rect, _rad(150), _rad(90), false, arc(const Color(0xFF34A853)));
    canvas.drawArc(rect, _rad(240), _rad(60), false, arc(const Color(0xFF4285F4)));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(cx, cy - sw / 2, size.width, cy + sw / 2),
        Radius.circular(sw / 2),
      ),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  double _rad(double deg) => deg * 3.141592653589793 / 180;

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
