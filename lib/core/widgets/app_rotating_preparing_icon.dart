import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:spenza/core/utils/app_assets.dart';

class AppRotatingPreparingIcon extends StatefulWidget {
  final String iconPath;
  final double width;
  final double height;
  final ColorFilter? colorFilter;

  const AppRotatingPreparingIcon({
    super.key,
    this.iconPath = AppAssets.preparingIcon,
    this.width = 34.0,
    this.height = 34.0,
    this.colorFilter,
  });

  @override
  State<AppRotatingPreparingIcon> createState() =>
      _AppRotatingPreparingIconState();
}

class _AppRotatingPreparingIconState extends State<AppRotatingPreparingIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _rotationController;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _rotationAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.0, end: 2.0).chain(
          CurveTween(curve: Curves.easeInOutCubic),
        ),
        weight: 14,
      ),
      TweenSequenceItem(
        tween: ConstantTween<double>(2.0),
        weight: 10,
      ),
    ]).animate(_rotationController);

    _rotationController.repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _rotationAnimation,
      child: SvgPicture.asset(
        widget.iconPath,
        width: widget.width,
        height: widget.height,
        colorFilter: widget.colorFilter,
      ),
    );
  }
}
