import 'package:englifyar/features/wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animated_splash/flutter_animated_splash.dart';

class Onboarding extends StatelessWidget {
  const Onboarding({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedSplash(
        type: Transition.rightToLeftWithFade,
        child: Image(
          image: NetworkImage(
              'https://flutter.github.io/assets-for-api-docs/assets/widgets/owl.jpg'),
        ),
        curve: Curves.easeIn,
        backgroundColor: Colors.white,
        navigator: Wrapper(),
        durationInSeconds: 2);
  }
}
