import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/models/service_model.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/shop_service.dart';
import '../../clinic/book_appointment_screen.dart';

class HealthcareService {
  final String id;
  final String title;
  final String description;
  final String price;
  final double? numericPrice;
  final String image;
  final IconData icon;

  const HealthcareService({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    this.numericPrice,
    required this.image,
    required this.icon,
  });
}

class HealthcareSection extends StatelessWidget {
  final VoidCallback onViewAllTap;

  const HealthcareSection({
    super.key,
    required this.onViewAllTap,
  });

  static const List<HealthcareService> services = [
    HealthcareService(
      id: 'h1',
      title: 'Vaccination',
      description: 'Protect your pet from common viral diseases.',
      price: 'From ₹499',
      numericPrice: 499,
      image: AppAssets.onboardingVet,
      icon: Icons.vaccines_rounded,
    ),
    HealthcareService(
      id: 'h2',
      title: 'General Checkup',
      description: 'Comprehensive health exam by certified vet.',
      price: 'From ₹799',
      numericPrice: 799,
      image: AppAssets.heroSlider3,
      icon: Icons.health_and_safety_rounded,
    ),
    HealthcareService(
      id: 'h3',
      title: 'Deworming Care',
      description: 'Essential parasite treatment & prevention.',
      price: 'From ₹299',
      numericPrice: 299,
      image: AppAssets.catDog,
      icon: Icons.medication_rounded,
    ),
    HealthcareService(
      id: 'h4',
      title: 'Grooming & Spa',
      description: 'Complete bath, haircut & nail trimming.',
      price: 'From ₹999',
      numericPrice: 999,
      image: AppAssets.catDog,
      icon: Icons.content_cut_rounded,
    ),
    HealthcareService(
      id: 'h5',
      title: 'Dental Care',
      description: 'Professional teeth cleaning & hygiene.',
      price: 'From ₹599',
      numericPrice: 599,
      image: AppAssets.catCat,
      icon: Icons.clean_hands_rounded,
    ),
  ];

  static IconData _getCategoryIcon(String categoryOrTitle) {
    final text = categoryOrTitle.toLowerCase();
    if (text.contains('consult')) return Icons.medical_information_rounded;
    if (text.contains('vaccin') || text.contains('prevent')) return Icons.vaccines_rounded;
    if (text.contains('deworm')) return Icons.medication_rounded;
    if (text.contains('groom') || text.contains('spa')) return Icons.content_cut_rounded;
    if (text.contains('dent')) return Icons.clean_hands_rounded;
    if (text.contains('surg')) return Icons.healing_rounded;
    if (text.contains('diagnos') || text.contains('lab')) return Icons.biotech_rounded;
    return Icons.health_and_safety_rounded;
  }

  void _handleBookService(BuildContext context, {required String serviceTitle, double? servicePrice}) {
    final user = AuthService.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please sign in to book a veterinary appointment'),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pushNamed(AppRoutes.login);
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookAppointmentScreen(
          preSelectedService: serviceTitle,
          servicePrice: (servicePrice != null && servicePrice > 0) ? servicePrice : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Row
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pet Healthcare',
                style: TextStyle(
                  color: AppColors.mainText,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              GestureDetector(
                onTap: onViewAllTap,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.sageGreen.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Text(
                        'View All',
                        style: TextStyle(
                          color: AppColors.sageGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 2),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: AppColors.sageGreen,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Dynamic Services Horizontal Carousel (falls back cleanly to defaults if empty)
        SizedBox(
          height: 158,
          child: StreamBuilder<List<ServiceModel>>(
            stream: ShopService.instance.streamServices(),
            builder: (context, snapshot) {
              final liveServices = snapshot.data ?? [];
              final displayServices = liveServices.isNotEmpty
                  ? liveServices
                      .map(
                        (s) => HealthcareService(
                          id: s.id,
                          title: s.name,
                          description: s.description.isNotEmpty
                              ? s.description
                              : 'Professional veterinary care by certified clinic specialists.',
                          price: s.formattedPrice,
                          numericPrice: s.price > 0 ? s.price : null,
                          image: s.image,
                          icon: _getCategoryIcon('${s.category} ${s.name}'),
                        ),
                      )
                      .toList()
                  : services;

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                scrollDirection: Axis.horizontal,
                itemCount: displayServices.length,
                itemBuilder: (context, index) {
                  final service = displayServices[index];

                  return Container(
                    width: 240,
                    margin: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.outlineVariant.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.mainText.withValues(alpha: 0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => _handleBookService(
                          context,
                          serviceTitle: service.title,
                          servicePrice: service.numericPrice,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 38,
                                    height: 38,
                                    decoration: BoxDecoration(
                                      color: AppColors.sageGreen.withValues(alpha: 0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      service.icon,
                                      size: 20,
                                      color: AppColors.sageGreen,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      service.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: AppColors.mainText,
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                service.description,
                                style: const TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 12,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    service.price,
                                    style: const TextStyle(
                                      color: AppColors.sageGreen,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => _handleBookService(
                                      context,
                                      serviceTitle: service.title,
                                      servicePrice: service.numericPrice,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: AppColors.sageGreen,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Book Now',
                                        style: TextStyle(
                                          color: AppColors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
