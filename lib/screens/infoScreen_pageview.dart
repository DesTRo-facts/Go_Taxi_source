import 'package:flutter/material.dart';
import 'package:newproject/screens/infoScreen_1.dart';
import 'package:newproject/screens/infoScreen_2.dart';
import 'package:newproject/screens/infoScreen_3.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class InfoScreenPageView extends StatelessWidget {
  InfoScreenPageView({super.key});

  final PageController pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Flexible(
            flex: 5,
            child: PageView(
              controller: pageController,
              children: [InfoScreen1(), InfoScreen2(), InfoScreen3()],
            ),
          ),
          Expanded(
            flex: 1,
            child: SmoothPageIndicator(controller: pageController, count: 3,
              effect: ExpandingDotsEffect(
                activeDotColor: Color(0xff4CE5B1),
                dotColor: Colors.grey
              ),
            ),
          ),
        ],
      ),
    );
  }
}
