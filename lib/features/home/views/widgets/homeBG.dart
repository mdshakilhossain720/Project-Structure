import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:lms/gen/assets.gen.dart';

class HomeBG extends StatelessWidget {
  const HomeBG({super.key, required this.child});

  final Widget child;



  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height*0.25;

    // Condition:
    // screen height > 250.h হলে 300.h
    // otherwise 250.h
    final double bgHeight = screenHeight > 250.h ? 320.h : 320.h;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        SvgPicture.asset(
          Assets.svgs.homeBG,
          width: double.infinity,
          height:  bgHeight,
          fit: BoxFit.cover,
        ),
        Container(
          margin: const EdgeInsets.only(top: 44, bottom: 55).h,
          child: child,
        ),
      ],
    );
  }
}
