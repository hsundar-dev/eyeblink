import 'package:flutter/material.dart';
import 'dart:async';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: EmoRobotEyes(),
        ),
      ),
    );
  }
}

class EmoRobotEyes extends StatefulWidget {
  @override
  _EmoRobotEyesState createState() => _EmoRobotEyesState();
}

class _EmoRobotEyesState extends State<EmoRobotEyes>
    with TickerProviderStateMixin {
  late AnimationController _blinkController;
  late AnimationController _angryController;
  late Animation<double> _blinkAnimation;
  late Animation<double> _angryAnimation;

  Timer? _blinkTimer;
  bool _isAngry = false;

  @override
  void initState() {
    super.initState();

    // Blink controller
    _blinkController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
    _blinkAnimation = Tween<double>(
      begin: 1.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _blinkController,
      curve: Curves.easeInOut,
    ));

    // Angry expression controller
    _angryController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );
    _angryAnimation = Tween<double>(
      begin: 0.0,
      end: 20.0,
    ).animate(CurvedAnimation(
      parent: _angryController,
      curve: Curves.easeInOut,
    ));

    // Start automatic blinking
    _startBlinking();

    // Demo angry expression after 3 seconds
    Timer(Duration(seconds: 3), _showAngryExpression);
  }

  void _startBlinking() {
    _blinkTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (!_isAngry) {
        _blink();
      }
    });
  }

  void _blink() async {
    await _blinkController.forward();
    await _blinkController.reverse();
  }

  void _showAngryExpression() async {
    setState(() => _isAngry = true);
    await _angryController.forward();
    await Future.delayed(Duration(seconds: 1));
    await _angryController.reverse();
    setState(() => _isAngry = false);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _showAngryExpression,
      child: AnimatedBuilder(
        animation: Listenable.merge([_blinkAnimation, _angryAnimation]),
        builder: (context, child) {
          return ClipPath(
            clipper: _angryAnimation.value > 0
                ? BezierClipper(_angryAnimation.value)
                : null,
            child: CustomPaint(
              painter: CleanEmoEyesPainter(
                blinkScale: _blinkAnimation.value,
                angryOffset: _angryAnimation.value,
              ),
              child: SizedBox(width: 400, height: 200),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _blinkController.dispose();
    _angryController.dispose();
    _blinkTimer?.cancel();
    super.dispose();
  }
}

// A BiezerCurve Clipper Animation to make the eyes look more dynamic
class BezierClipper extends CustomClipper<Path> {
  final double controlPointHeight;

  BezierClipper(this.controlPointHeight);

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height);
    path.quadraticBezierTo(
        size.width / 2, controlPointHeight, size.width, size.height);
    path.lineTo(size.width, 0);
    path.lineTo(0, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant BezierClipper oldClipper) =>
      oldClipper.controlPointHeight != controlPointHeight;
}

class CleanEmoEyesPainter extends CustomPainter {
  final double blinkScale;
  final double angryOffset;

  CleanEmoEyesPainter({
    required this.blinkScale,
    required this.angryOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
    // if angry then red else blue
      ..color = angryOffset > 0 ? Colors.red : Color(0xFF00BFFF)
      ..style = PaintingStyle.fill;

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final eyeWidth = 100.0;
    final eyeHeight = 60.0 * blinkScale; // Scale for blinking
    final eyeSpacing = 140.0; // Clean spacing between eyes
    final cornerRadius = 20.0;

    // Left Eye - Simple RRect (no artifacts)
    final leftEyeRect = RRect.fromRectAndCorners(
      Rect.fromLTRB(
        centerX - eyeSpacing / 2 - eyeWidth / 2,
        centerY + angryOffset - eyeHeight / 2,
        centerX - eyeSpacing / 2 + eyeWidth / 2,
        centerY + angryOffset + eyeHeight / 2,
      ),
      topLeft: Radius.circular(cornerRadius),
      topRight: Radius.circular(cornerRadius),
      bottomLeft: angryOffset > 0 ? Radius.circular(0) : Radius.circular(cornerRadius),
      bottomRight: angryOffset > 0 ? Radius.circular(0) : Radius.circular(cornerRadius)
    );

    final rightEyeRect = RRect.fromRectAndCorners(
      Rect.fromCenter(
        center: Offset(centerX + eyeSpacing / 2, centerY + angryOffset),
        width: eyeWidth,
        height: eyeHeight,
      ),
      topLeft: Radius.circular(cornerRadius),
      topRight: Radius.circular(cornerRadius),
        bottomLeft: angryOffset > 0 ? Radius.circular(0) : Radius.circular(cornerRadius),
        bottomRight: angryOffset > 0 ? Radius.circular(0) : Radius.circular(cornerRadius)
    );

    // Draw clean eyes without blur effects
    canvas.drawRRect(leftEyeRect, paint);
    canvas.drawRRect(rightEyeRect, paint);
  }

  @override
  bool shouldRepaint(covariant CleanEmoEyesPainter oldDelegate) =>
      oldDelegate.blinkScale != blinkScale ||
          oldDelegate.angryOffset != angryOffset;
}
