// import 'dart:async';
// import 'package:flutter/material.dart';
//
// void main() {
//   runApp(const AutoCareApp());
// }
//
// class AutoCareApp extends StatelessWidget {
//   const AutoCareApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'AutoCare',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A56DB)),
//         useMaterial3: true,
//         fontFamily: 'Roboto',
//       ),
//       home: const SplashScreen(),
//     );
//   }
// }
//
// // ─────────────────────────────────────────
// // SPLASH / LOADING SCREEN (Screen 4)
// // ─────────────────────────────────────────
// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});
//
//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }
//
// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _progressController;
//
//   @override
//   void initState() {
//     super.initState();
//     _progressController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     )..forward();
//
//     Future.delayed(const Duration(seconds: 3), () {
//       if (mounted) {
//         Navigator.of(context).pushReplacement(
//           MaterialPageRoute(builder: (_) => const OnboardingScreen()),
//         );
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _progressController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFE8EEF8),
//       body: SafeArea(
//         child: Column(
//           children: [
//             const SizedBox(height: 40),
//             // Logo + tagline
//             const Text(
//               'AutoCare',
//               style: TextStyle(
//                 fontSize: 36,
//                 fontWeight: FontWeight.w900,
//                 color: Color(0xFF1A56DB),
//                 letterSpacing: 0.5,
//               ),
//             ),
//             const SizedBox(height: 6),
//             const Text(
//               'PRECISION ENGINEERING. EFFORTLESS TRUST.',
//               style: TextStyle(
//                 fontSize: 10,
//                 fontWeight: FontWeight.w600,
//                 color: Color(0xFF6B7280),
//                 letterSpacing: 1.5,
//               ),
//             ),
//             const SizedBox(height: 30),
//             // Car image card
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: Stack(
//                   clipBehavior: Clip.none,
//                   children: [
//                     Container(
//                       width: double.infinity,
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(24),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.08),
//                             blurRadius: 20,
//                             offset: const Offset(0, 8),
//                           ),
//                         ],
//                       ),
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(24),
//                         child: Image.network(
//                           'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=600&q=80',
//                           fit: BoxFit.contain,
//                           errorBuilder: (_, __, ___) => Container(
//                             color: const Color(0xFFF1F5F9),
//                             child: const Icon(
//                               Icons.directions_car,
//                               size: 100,
//                               color: Color(0xFF1A56DB),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     // Badge
//                     Positioned(
//                       top: 16,
//                       right: -12,
//                       child: Container(
//                         width: 56,
//                         height: 56,
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(16),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withOpacity(0.1),
//                               blurRadius: 10,
//                             ),
//                           ],
//                         ),
//                         child: const Center(
//                           child: Icon(
//                             Icons.verified,
//                             color: Color(0xFF1A56DB),
//                             size: 28,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             const SizedBox(height: 40),
//             // Progress bar
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 24),
//               child: AnimatedBuilder(
//                 animation: _progressController,
//                 builder: (_, __) => LinearProgressIndicator(
//                   value: _progressController.value,
//                   backgroundColor: Colors.white,
//                   valueColor: const AlwaysStoppedAnimation(Color(0xFF1A56DB)),
//                   minHeight: 4,
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//             const Text(
//               'STATUS',
//               style: TextStyle(
//                 fontSize: 11,
//                 color: Color(0xFF9CA3AF),
//                 letterSpacing: 2,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             const SizedBox(height: 4),
//             const Text(
//               'Synchronizing Systems',
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Color(0xFF1A56DB),
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//             const SizedBox(height: 12),
//             const Text(
//               'Preparing your premium\nmaintenance journey with\nmeticulous care.',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 16,
//                 color: Color(0xFF1F2937),
//                 height: 1.5,
//               ),
//             ),
//             const SizedBox(height: 48),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────
// // ONBOARDING DATA MODEL
// // ─────────────────────────────────────────
// class OnboardingPageData {
//   final String imageUrl;
//   final String badgeLabel;
//   final String badgeSubtitle;
//   final String title;
//   final String description;
//
//   const OnboardingPageData({
//     required this.imageUrl,
//     required this.badgeLabel,
//     required this.badgeSubtitle,
//     required this.title,
//     required this.description,
//   });
// }
//
// const List<OnboardingPageData> onboardingPages = [
//   OnboardingPageData(
//     imageUrl:
//     'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=600&q=80',
//     badgeLabel: 'EASY BOOKING',
//     badgeSubtitle: 'Just a Few Clicks',
//     title: 'Easy Car Service\nBooking',
//     description:
//     'Book car services in just a few clicks. Our architectural concierge approach ensures your vehicle gets the premium care it deserves.',
//   ),
//   OnboardingPageData(
//     imageUrl:
//     'https://images.unsplash.com/photo-1580273916550-e323be2ae537?w=600&q=80',
//     badgeLabel: 'QUALITY ASSURANCE',
//     badgeSubtitle: 'Certified Expertise',
//     title: 'Trusted Service\nProviders',
//     description:
//     'Verified garages and experts dedicated to maintaining your vehicle with precision and care.',
//   ),
//   OnboardingPageData(
//     imageUrl:
//     'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=600&q=80',
//     badgeLabel: 'REAL-TIME TRACKING',
//     badgeSubtitle: 'Live Updates',
//     title: 'Track Your\nService Live',
//     description:
//     'Stay informed with real-time updates on your vehicle\'s service status. Transparency you can count on.',
//   ),
// ];
//
// // ─────────────────────────────────────────
// // ONBOARDING SCREEN
// // ─────────────────────────────────────────
// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({super.key});
//
//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }
//
// class _OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _pageController = PageController();
//   int _currentPage = 0;
//   Timer? _autoTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _startAutoScroll();
//   }
//
//   void _startAutoScroll() {
//     _autoTimer?.cancel();
//     _autoTimer = Timer.periodic(const Duration(seconds: 4), (_) {
//       if (_currentPage < onboardingPages.length - 1) {
//         _goToPage(_currentPage + 1);
//       } else {
//         _autoTimer?.cancel();
//       }
//     });
//   }
//
//   void _goToPage(int index) {
//     _pageController.animateToPage(
//       index,
//       duration: const Duration(milliseconds: 400),
//       curve: Curves.easeInOut,
//     );
//   }
//
//   void _onNext() {
//     _autoTimer?.cancel();
//     if (_currentPage < onboardingPages.length - 1) {
//       _goToPage(_currentPage + 1);
//       _startAutoScroll();
//     } else {
//       _navigateToLogin();
//     }
//   }
//
//   void _onBack() {
//     _autoTimer?.cancel();
//     if (_currentPage > 0) {
//       _goToPage(_currentPage - 1);
//       _startAutoScroll();
//     }
//   }
//
//   void _navigateToLogin() {
//     _autoTimer?.cancel();
//     Navigator.of(context).pushReplacement(
//       MaterialPageRoute(builder: (_) => const LoginScreen()),
//     );
//   }
//
//   @override
//   void dispose() {
//     _autoTimer?.cancel();
//     _pageController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF0F4FB),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // ── Top bar ──
//             Padding(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Row(
//                     children: const [
//                       Icon(Icons.directions_car_rounded,
//                           color: Color(0xFF1A56DB), size: 22),
//                       SizedBox(width: 8),
//                       Text(
//                         'AutoCare',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.w800,
//                           color: Color(0xFF1A56DB),
//                         ),
//                       ),
//                     ],
//                   ),
//                   GestureDetector(
//                     onTap: _navigateToLogin,
//                     child: const Text(
//                       'Skip',
//                       style: TextStyle(
//                         fontSize: 16,
//                         color: Color(0xFF6B7280),
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             // ── Page View ──
//             Expanded(
//               child: PageView.builder(
//                 controller: _pageController,
//                 itemCount: onboardingPages.length,
//                 onPageChanged: (i) => setState(() => _currentPage = i),
//                 itemBuilder: (_, index) =>
//                     _OnboardingPage(data: onboardingPages[index]),
//               ),
//             ),
//
//             // ── Dots ──
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(
//                 onboardingPages.length,
//                     (i) => AnimatedContainer(
//                   duration: const Duration(milliseconds: 300),
//                   margin: const EdgeInsets.symmetric(horizontal: 4),
//                   width: i == _currentPage ? 32 : 12,
//                   height: 4,
//                   decoration: BoxDecoration(
//                     color: i == _currentPage
//                         ? const Color(0xFF1A56DB)
//                         : const Color(0xFFD1D5DB),
//                     borderRadius: BorderRadius.circular(2),
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 24),
//
//             // ── Bottom Buttons ──
//             Padding(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
//               child: Row(
//                 children: [
//                   // BACK
//                   GestureDetector(
//                     onTap: _onBack,
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(
//                           Icons.arrow_back,
//                           color: _currentPage == 0
//                               ? const Color(0xFFD1D5DB)
//                               : const Color(0xFF6B7280),
//                           size: 22,
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           'BACK',
//                           style: TextStyle(
//                             fontSize: 12,
//                             fontWeight: FontWeight.w700,
//                             color: _currentPage == 0
//                                 ? const Color(0xFFD1D5DB)
//                                 : const Color(0xFF6B7280),
//                             letterSpacing: 1,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(width: 16),
//                   // NEXT
//                   Expanded(
//                     child: ElevatedButton.icon(
//                       onPressed: _onNext,
//                       icon: const Icon(Icons.arrow_forward,
//                           color: Colors.white, size: 20),
//                       label: Text(
//                         _currentPage == onboardingPages.length - 1
//                             ? 'GET STARTED'
//                             : 'NEXT',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w800,
//                           fontSize: 15,
//                           letterSpacing: 1,
//                         ),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF1A56DB),
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         elevation: 0,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────
// // SINGLE ONBOARDING PAGE WIDGET
// // ─────────────────────────────────────────
// class _OnboardingPage extends StatelessWidget {
//   final OnboardingPageData data;
//
//   const _OnboardingPage({required this.data});
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 24),
//       child: Column(
//         children: [
//           // Image Card
//           Expanded(
//             child: Stack(
//               clipBehavior: Clip.none,
//               children: [
//                 Container(
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(28),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.12),
//                         blurRadius: 24,
//                         offset: const Offset(0, 8),
//                       ),
//                     ],
//                   ),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(28),
//                     child: Image.network(
//                       data.imageUrl,
//                       fit: BoxFit.cover,
//                       width: double.infinity,
//                       errorBuilder: (_, __, ___) => Container(
//                         color: const Color(0xFFE5E7EB),
//                         child: const Center(
//                           child: Icon(Icons.directions_car,
//                               size: 80, color: Color(0xFF1A56DB)),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 // Badge overlay at bottom-left
//                 Positioned(
//                   bottom: 20,
//                   left: 12,
//                   right: 12,
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 12, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.92),
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     child: Row(
//                       children: [
//                         Container(
//                           width: 44,
//                           height: 44,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF1A56DB),
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Icon(Icons.verified,
//                               color: Colors.white, size: 24),
//                         ),
//                         const SizedBox(width: 12),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               data.badgeLabel,
//                               style: const TextStyle(
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.w700,
//                                 color: Color(0xFF1A56DB),
//                                 letterSpacing: 1,
//                               ),
//                             ),
//                             Text(
//                               data.badgeSubtitle,
//                               style: const TextStyle(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w800,
//                                 color: Color(0xFF111827),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(height: 28),
//           // Title
//           Text(
//             data.title,
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.w900,
//               color: Color(0xFF111827),
//               height: 1.2,
//             ),
//           ),
//           const SizedBox(height: 12),
//           // Description
//           Text(
//             data.description,
//             textAlign: TextAlign.center,
//             style: const TextStyle(
//               fontSize: 15,
//               color: Color(0xFF6B7280),
//               height: 1.55,
//             ),
//           ),
//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }
// }
//
// // ─────────────────────────────────────────
// // LOGIN SCREEN
// // ─────────────────────────────────────────
// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }
//
// class _LoginScreenState extends State<LoginScreen> {
//   bool _obscurePassword = true;
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//
//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF3F6FC),
//       body: SafeArea(
//         child: Column(
//           children: [
//             // ── Top bar ──
//             Padding(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//               child: Row(
//                 children: [
//                   GestureDetector(
//                     onTap: () => Navigator.of(context).maybePop(),
//                     child: const Icon(Icons.arrow_back,
//                         color: Color(0xFF1A56DB), size: 22),
//                   ),
//                   const SizedBox(width: 12),
//                   const Text(
//                     'Login',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFF111827),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 24),
//                 child: Column(
//                   children: [
//                     const SizedBox(height: 20),
//                     // Car icon
//                     Container(
//                       width: 80,
//                       height: 80,
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFE0E9FF),
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                       child: const Icon(
//                         Icons.directions_car_rounded,
//                         color: Color(0xFF1A56DB),
//                         size: 40,
//                       ),
//                     ),
//                     const SizedBox(height: 28),
//                     const Text(
//                       'Welcome Back',
//                       style: TextStyle(
//                         fontSize: 32,
//                         fontWeight: FontWeight.w900,
//                         color: Color(0xFF111827),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     const Text(
//                       "Your car's professional concierge is waiting.",
//                       textAlign: TextAlign.center,
//                       style: TextStyle(
//                         fontSize: 15,
//                         color: Color(0xFF6B7280),
//                         height: 1.4,
//                       ),
//                     ),
//                     const SizedBox(height: 40),
//
//                     // Email / Phone field
//                     _buildTextField(
//                       controller: _emailController,
//                       hint: 'Email or Phone',
//                       prefixIcon: Icons.email_outlined,
//                     ),
//                     const SizedBox(height: 14),
//
//                     // Password field
//                     _buildTextField(
//                       controller: _passwordController,
//                       hint: 'Password',
//                       prefixIcon: Icons.lock_outline,
//                       obscure: _obscurePassword,
//                       suffixIcon: GestureDetector(
//                         onTap: () => setState(
//                                 () => _obscurePassword = !_obscurePassword),
//                         child: Icon(
//                           _obscurePassword
//                               ? Icons.visibility_off_outlined
//                               : Icons.visibility_outlined,
//                           color: const Color(0xFF9CA3AF),
//                           size: 20,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//
//                     // Forgot Password
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () {},
//                         child: const Text(
//                           'Forgot Password?',
//                           style: TextStyle(
//                             color: Color(0xFF1A56DB),
//                             fontWeight: FontWeight.w600,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             // ── Bottom section (frosted) ──
//             Container(
//               padding:
//               const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.7),
//                 borderRadius:
//                 const BorderRadius.vertical(top: Radius.circular(32)),
//               ),
//               child: Column(
//                 children: [
//                   // Login button
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: () {},
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF1A56DB),
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                         elevation: 0,
//                       ),
//                       child: const Text(
//                         'Login',
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 17,
//                           fontWeight: FontWeight.w700,
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//
//                   // OR divider
//                   Row(
//                     children: const [
//                       Expanded(child: Divider(color: Color(0xFFD1D5DB))),
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 12),
//                         child: Text(
//                           'OR CONTINUE WITH',
//                           style: TextStyle(
//                             fontSize: 11,
//                             color: Color(0xFF9CA3AF),
//                             letterSpacing: 1,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                       Expanded(child: Divider(color: Color(0xFFD1D5DB))),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Google Sign-in
//                   SizedBox(
//                     width: double.infinity,
//                     child: OutlinedButton.icon(
//                       onPressed: () {},
//                       icon: Image.network(
//                         'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/48px-Google_%22G%22_logo.svg.png',
//                         width: 22,
//                         height: 22,
//                         errorBuilder: (_, __, ___) =>
//                         const Icon(Icons.g_mobiledata, size: 22),
//                       ),
//                       label: const Text(
//                         'Sign in with Google',
//                         style: TextStyle(
//                           color: Color(0xFF111827),
//                           fontSize: 15,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       style: OutlinedButton.styleFrom(
//                         padding: const EdgeInsets.symmetric(vertical: 14),
//                         side: const BorderSide(color: Color(0xFFE5E7EB)),
//                         backgroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14),
//                         ),
//                       ),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//
//                   // Sign up link
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Text(
//                         "Don't have an account? ",
//                         style: TextStyle(
//                             color: Color(0xFF6B7280), fontSize: 14),
//                       ),
//                       GestureDetector(
//                         onTap: () {},
//                         child: const Text(
//                           'Sign Up',
//                           style: TextStyle(
//                             color: Color(0xFF1A56DB),
//                             fontSize: 14,
//                             fontWeight: FontWeight.w700,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData prefixIcon,
//     bool obscure = false,
//     Widget? suffixIcon,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFFEFF2F8),
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: TextField(
//         controller: controller,
//         obscureText: obscure,
//         style: const TextStyle(
//           fontSize: 15,
//           color: Color(0xFF111827),
//         ),
//         decoration: InputDecoration(
//           hintText: hint,
//           hintStyle: const TextStyle(
//             color: Color(0xFF9CA3AF),
//             fontSize: 15,
//           ),
//           prefixIcon: Icon(prefixIcon,
//               color: const Color(0xFF9CA3AF), size: 20),
//           suffixIcon: suffixIcon,
//           border: InputBorder.none,
//           contentPadding: const EdgeInsets.symmetric(
//               horizontal: 16, vertical: 16),
//         ),
//       ),
//     );
//   }
// }
