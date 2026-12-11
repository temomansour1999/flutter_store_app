import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/get_navigation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:store2/Auth/Login.dart';
import 'package:lottie/lottie.dart';


import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../Controller/themecontroller.dart';


class OnboardingPage extends StatefulWidget {
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final themeController = Get.find<ThemeController>();

  final PageController _controller = PageController();
  int _currentIndex = 0;

  List<Widget> get _pages => [
    OnboardItem(
        title: 'Welcome  ',
        description: 'This is TechGens!',
        lottieAsset: 'assets/lottie/loader.json',
        color: Colors.blue),
    OnboardItem(
        title: 'Easy to Use',
        description: 'Simple and intuitive.',
        lottieAsset: 'assets/lottie/easy.json',
        color: Colors.teal),
    OnboardItem(
        title: 'Get Started',
        description: 'Let\'s begin!',
        lottieAsset: 'assets/lottie/start.json',
        color: Colors.tealAccent),
  ];

  void _finishOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('seenOnboarding', true);
    themeController.toggleThemeMode();
    Get.changeThemeMode(themeController.themeMode);
    Get.changeTheme(themeController.currentTheme);
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute(builder: (_) => Login()));
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (_, index) => _pages[index],
          ),
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Center(
              child: SmoothPageIndicator(
                controller: _controller,
                count: _pages.length,
                effect: WormEffect(
                  dotHeight: 10,
                  dotWidth: 10,
                  activeDotColor: Colors.white,
                  dotColor: Colors.white54,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomSheet: AnimatedSwitcher(
        duration: Duration(milliseconds: 300),
        child: _currentIndex == _pages.length - 1
            ? Container(
          height: 60,
          width: double.infinity,
          color: Colors.teal,
          child: TextButton(
            onPressed: _finishOnboarding,
            child: const Text("Get Started",
                style: TextStyle(fontSize: 18, color: Colors.white ,)),
          ),
        )
            : Container(
          height: 60,
          width: double.infinity,
          color: _currentIndex == _pages.length - 2
              ? Colors.teal : Colors.blue,
          child: Container(

            child: TextButton(
              onPressed: () {
                _controller.nextPage(
                    duration: Duration(milliseconds: 500),
                    curve: Curves.easeInOut);
              },
              child: const Text("Next",
                  style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
        ),
      ),
    );
  }
}



class OnboardItem extends StatefulWidget {
  final String title;
  final String description;
  final String lottieAsset; // <-- new
  final Color color;

  const OnboardItem({
    required this.title,
    required this.description,
    required this.lottieAsset,
    required this.color,
  });

  @override
  State<OnboardItem> createState() => _OnboardItemState();
}

class _OnboardItemState extends State<OnboardItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: Duration(milliseconds: 800));
    _slideAnimation = Tween<Offset>(begin: Offset(0, 0.3), end: Offset.zero)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color? baseColor = widget.color;
    final Color second = Theme.of(context).cardColor;

    return Container(
      decoration:  BoxDecoration(
        gradient: LinearGradient(

          colors: [baseColor!, second], // Green Gradient Example
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),

      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: SlideTransition(
            position: _slideAnimation,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView (
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Lottie.asset(widget.lottieAsset, height: 200),

                    const SizedBox(height: 30),
                    Text(widget.title,
                        style: const TextStyle(
                            fontSize: 32,
                            color: Colors.white,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Text(widget.description,
                        textAlign: TextAlign.center,
                        style:
                        const TextStyle(fontSize: 18, color: Colors.white70)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}



