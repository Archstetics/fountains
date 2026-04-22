import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CustomIcons {
  static Widget userIcon() {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        border: Border.all(
          color: const Color.fromARGB(255, 181, 253, 183),
          width: 10,            
        ),
        shape: BoxShape.circle,
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/icons/user_avatar.png',
          width: 40,
          height: 40,
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  static Widget goodFountainIcon() {
    return SvgPicture.asset(
      'assets/icons/good_fountain.svg',
      width: 40,
      height: 40,
      fit: BoxFit.cover,
    );
  }

  static Widget faultyFountainIcon() {
    return SvgPicture.asset(
      'assets/icons/faulty_fountain.svg', 
      width: 40,
      height: 40,
      fit: BoxFit.cover,
    );
  }
}