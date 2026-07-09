import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../../../domain/repositories/review_repository.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_text_field.dart';

class RatingScreen extends StatefulWidget {
  final String orderId;

  const RatingScreen({super.key, required this.orderId});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  double _foodRating = 5;
  double _serviceRating = 5;
  final _reviewController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      setState(() => _isSubmitting = true);

      try {
        final reviewRepository = getIt<ReviewRepository>();
        await reviewRepository.createReview(
          orderId: widget.orderId,
          userId: authState.user.id,
          userName: authState.user.fullName,
          restaurantId: '', // Would get from order
          foodRating: _foodRating.round(),
          serviceRating: _serviceRating.round(),
          comment: _reviewController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Thank you for your review!'),
              backgroundColor: AppColors.success,
            ),
          );
          context.go('/orders');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isSubmitting = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Rate Your Order'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      gradient: AppColors.warmGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.rate_review_rounded,
                      size: 40,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'How was your food?',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Food Rating
                  const Text(
                    'Food Rating',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RatingBar.builder(
                    initialRating: _foodRating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemSize: 44,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                    itemBuilder: (context, index) {
                      if (index < _foodRating.round()) {
                        return ShaderMask(
                          shaderCallback: (bounds) =>
                              AppColors.warmGradient.createShader(bounds),
                          child: const Icon(
                            Icons.star_rounded,
                            color: Colors.white,
                          ),
                        );
                      }
                      return const Icon(
                        Icons.star_rounded,
                        color: AppColors.border,
                      );
                    },
                    onRatingUpdate: (rating) {
                      setState(() => _foodRating = rating);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Service Rating
                  const Text(
                    'Service Rating',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RatingBar.builder(
                    initialRating: _serviceRating,
                    minRating: 1,
                    direction: Axis.horizontal,
                    allowHalfRating: false,
                    itemCount: 5,
                    itemSize: 44,
                    itemPadding: const EdgeInsets.symmetric(horizontal: 4),
                    itemBuilder: (context, index) {
                      if (index < _serviceRating.round()) {
                        return ShaderMask(
                          shaderCallback: (bounds) =>
                              AppColors.warmGradient.createShader(bounds),
                          child: const Icon(
                            Icons.star_rounded,
                            color: Colors.white,
                          ),
                        );
                      }
                      return const Icon(
                        Icons.star_rounded,
                        color: AppColors.border,
                      );
                    },
                    onRatingUpdate: (rating) {
                      setState(() => _serviceRating = rating);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Review Text
                  AppTextField(
                    label: 'Write a review (Optional)',
                    hint: 'Share your experience...',
                    controller: _reviewController,
                    maxLines: 4,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Submit Review',
              isLoading: _isSubmitting,
              onPressed: _submitReview,
              width: double.infinity,
              icon: Icons.send_rounded,
            ),
          ],
        ),
      ),
    );
  }
}
