import 'package:flutter/material.dart';
import 'auth/login_screen.dart';
import 'auth/register_customer_screen.dart';
import 'auth/register_provider_screen.dart';

enum UserRole { customer, serviceProvider }

class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  UserRole _selectedRole = UserRole.customer;

  void _onContinue() {
    if (_selectedRole == UserRole.customer) {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const RegisterCustomerScreen()));
    } else {
      Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const RegisterProviderScreen()));
    }
  }

  void _onLogin() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FF),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 40),

                        // ── Robot / Icon ──
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5EDFF),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.precision_manufacturing_rounded,
                              color: Color(0xFF1A56DB),
                              size: 36,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Title ──
                        const Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF111827),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Choose how you want to use the app',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        const SizedBox(height: 40),

                        // ── Customer Card ──
                        _RoleCard(
                          isSelected: _selectedRole == UserRole.customer,
                          title: 'Customer',
                          description:
                              'Book car services like repair, washing, oil change',
                          icon1: Icons.directions_car_rounded,
                          icon2: Icons.person_rounded,
                          onTap: () =>
                              setState(() => _selectedRole = UserRole.customer),
                        ),
                        const SizedBox(height: 20),

                        // ── Service Provider Card ──
                        _RoleCard(
                          isSelected: _selectedRole == UserRole.serviceProvider,
                          title: 'Service Provider',
                          description:
                              'Register your garage and offer services to customers',
                          icon1: Icons
                              .directions_car_rounded, // Matched to screenshot
                          icon2: Icons.build_rounded,
                          onTap: () => setState(
                            () => _selectedRole = UserRole.serviceProvider,
                          ),
                        ),

                        const Spacer(),
                        const SizedBox(height: 32),

                        // ── Continue Button ──
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _onContinue,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A56DB),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Continue',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── Login link ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Already have an account? ',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 14,
                              ),
                            ),
                            GestureDetector(
                              onTap: _onLogin,
                              child: const Text(
                                'Log in',
                                style: TextStyle(
                                  color: Color(0xFF1A56DB),
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final bool isSelected;
  final String title;
  final String description;
  final IconData icon1;
  final IconData icon2;
  final VoidCallback onTap;

  const _RoleCard({
    required this.isSelected,
    required this.title,
    required this.description,
    required this.icon1,
    required this.icon2,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF0F6FF) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF1A56DB) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isSelected ? 0.02 : 0.05),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Icons and Checkmark
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _IconBox(icon: icon1, isSelected: isSelected),
                    const SizedBox(width: 12),
                    _IconBox(icon: icon2, isSelected: isSelected),
                  ],
                ),
                if (isSelected)
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(
                      color: Color(0xFF1A56DB),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final bool isSelected;

  const _IconBox({required this.icon, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isSelected ? Colors.white : const Color(0xFFF3F6FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: const Color(0xFF1A56DB), size: 24),
    );
  }
}
