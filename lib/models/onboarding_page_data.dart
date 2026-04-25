class OnboardingPageData {
  final String imageUrl;
  final String badgeLabel;
  final String badgeSubtitle;
  final String title;
  final String description;

  const OnboardingPageData({
    required this.imageUrl,
    required this.badgeLabel,
    required this.badgeSubtitle,
    required this.title,
    required this.description,
  });
}

const List<OnboardingPageData> onboardingPages = [
  OnboardingPageData(
    imageUrl:
        'https://images.unsplash.com/photo-1492144534655-ae79c964c9d7?w=600&q=80',
    badgeLabel: 'EASY BOOKING',
    badgeSubtitle: 'Just a Few Clicks',
    title: 'Easy Car Service\nBooking',
    description:
        'Book car services in just a few clicks. Our architectural concierge approach ensures your vehicle gets the premium care it deserves.',
  ),
  OnboardingPageData(
    imageUrl:
        'https://images.unsplash.com/photo-1580273916550-e323be2ae537?w=600&q=80',
    badgeLabel: 'QUALITY ASSURANCE',
    badgeSubtitle: 'Certified Expertise',
    title: 'Trusted Service\nProviders',
    description:
        'Verified garages and experts dedicated to maintaining your vehicle with precision and care.',
  ),
  OnboardingPageData(
    imageUrl:
        'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=600&q=80',
    badgeLabel: 'REAL-TIME TRACKING',
    badgeSubtitle: 'Live Updates',
    title: 'Track Your\nService Live',
    description:
        'Stay informed with real-time updates on your vehicle\'s service status. Transparency you can count on.',
  ),
];
