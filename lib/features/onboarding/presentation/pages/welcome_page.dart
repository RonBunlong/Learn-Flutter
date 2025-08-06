import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vibebuy/core/app_router/app_routes.dart';
import 'package:vibebuy/core/constants/colors.dart';
import 'package:vibebuy/core/constants/dimensions.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Data for your onboarding screens
  final List<Map<String, String>> _onboardingData = [
    {
      'image': 'https://www.pngkey.com/png/full/284-2844044_fashion-toys-electrical-items-and-more-girl-with.png',
      'title': 'Discover Amazing Products',
      'subtitle': 'Explore thousands of products from the best brands.',
    },
    {
      'image': 'https://mir-s3-cdn-cf.behance.net/projects/404/967b94220864871.Y3JvcCwyMjc4LDE3ODIsMCww.png',
      'title': 'Easy & Secure Shopping',
      'subtitle': 'A seamless and secure checkout experience.',
    },
    {
      'image': 'https://img.freepik.com/free-vector/team-online-store-working-with-customer_1262-19368.jpg?semt=ais_hybrid&w=740',
      'title': 'Join the VibeBuy',
      'subtitle': 'Get started now and find your new favorite items!',
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _currentPage = _pageController.page?.round() ?? 0;
      });
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.p16),
          child: Column(
            children: [
              // Your App Logo and Name
              Icon(
                Icons.shopping_bag_outlined,
                size: 50,
                color: AppColors.primary,
              ),
              AppDimensions.verticalSpaceSmall,
              Text(
                'Welcome to VibeBuy',
                style: textTheme.headlineMedium,
              ),
              AppDimensions.verticalSpaceSmall,

              // PageView for swiping through onboarding screens
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _onboardingData.length,
                  itemBuilder: (context, index) {
                    final item = _onboardingData[index];
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.network(
                          item['image']!,
                          height: 300,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            height: 300,
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image, size: 50),
                          ),
                        ),
                        AppDimensions.verticalSpaceLarge,
                        Text(
                          item['title']!,
                          style: textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                          textAlign: TextAlign.center,
                        ),
                        AppDimensions.verticalSpaceSmall,
                        Text(
                          item['subtitle']!,
                          style: textTheme.bodyLarge
                              ?.copyWith(color: AppColors.textSecondary),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  },
                ),
              ),

              // Page Indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _onboardingData.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 24 : 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? AppColors.primary
                          : AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(AppDimensions.r8),
                    ),
                  ),
                ),
              ),
              AppDimensions.verticalSpaceLarge,

              // Continue Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Navigate to the login page when done
                    context.go(AppRoutes.login);
                  },
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
