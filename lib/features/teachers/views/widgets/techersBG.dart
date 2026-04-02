import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lms/gen/assets.gen.dart';

class TeacherBG extends StatelessWidget {
  const TeacherBG({
    super.key,
    required this.child,
    this.bottomNav,
  });

  final Widget child;
  final Widget? bottomNav;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: Assets.pngs.teacherBG.image(
              fit: BoxFit.cover,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(top: 44).h,
            child: child,
          ),
        ],
      ),
      floatingActionButton: bottomNav,
    );
  }
}
