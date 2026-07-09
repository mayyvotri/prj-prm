import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../../../domain/repositories/order_repository.dart';
import '../../../../domain/entities/order.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_text_field.dart';

class PickupVerificationScreen extends StatefulWidget {
  const PickupVerificationScreen({super.key});

  @override
  State<PickupVerificationScreen> createState() => _PickupVerificationScreenState();
}

class _PickupVerificationScreenState extends State<PickupVerificationScreen> {
  final _otpController = TextEditingController();
  final _orderIdController = TextEditingController();
  bool _isVerifying = false;
  bool _isVerified = false;

  @override
  void dispose() {
    _otpController.dispose();
    _orderIdController.dispose();
    super.dispose();
  }

  Future<void> _verifyOTP() async {
    final orderId = _orderIdController.text.trim();
    final otpCode = _otpController.text.trim();
    if (orderId.isEmpty || otpCode.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter both order ID and OTP code'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isVerifying = true);
    try {
      final orderRepository = getIt<OrderRepository>();
      final isValid = await orderRepository.verifyPickup(orderId, otpCode);
      if (isValid) {
        await orderRepository.updateOrderStatus(orderId, OrderStatus.pickedUp);
        if (mounted) {
          setState(() {
            _isVerified = true;
            _isVerifying = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pickup verified successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } else {
        if (mounted) {
          setState(() => _isVerifying = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Invalid pickup code'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isVerifying = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification failed: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Verify Pickup'),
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
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppColors.cardShadow,
              ),
              child: Column(
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      gradient: _isVerified
                          ? LinearGradient(
                              colors: [AppColors.success, AppColors.success.withValues(alpha: 0.7)],
                            )
                          : AppColors.warmGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (_isVerified ? AppColors.success : AppColors.primary)
                              .withValues(alpha: 0.35),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Icon(
                      _isVerified ? Icons.check_rounded : Icons.qr_code_scanner_rounded,
                      size: 56,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _isVerified ? 'Pickup Verified!' : 'Scan QR or Enter OTP',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isVerified
                        ? 'Customer has picked up the order'
                        : 'Ask the customer to show their QR code or enter the OTP',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!_isVerified) ...[
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.secondary,
                            AppColors.background,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 90,
                            height: 90,
                            decoration: BoxDecoration(
                              gradient: AppColors.warmGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.qr_code_scanner_rounded,
                              size: 44,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'QR Scanner',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Position the QR code within the frame',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                color: AppColors.primary,
                                width: 1.5,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            icon: const Icon(Icons.camera_alt_rounded),
                            label: const Text('Open Scanner'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'OR',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppTextField(
                      label: 'Order ID',
                      hint: 'Enter order ID',
                      controller: _orderIdController,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Enter OTP',
                      hint: '6-digit OTP code',
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    AppButton(
                      text: 'Verify OTP',
                      isLoading: _isVerifying,
                      onPressed: _verifyOTP,
                      width: double.infinity,
                      icon: Icons.verified_user_rounded,
                    ),
                  ] else ...[
                    const SizedBox(height: 24),
                    AppButton(
                      text: 'Done',
                      onPressed: () => Navigator.pop(context),
                      width: double.infinity,
                      icon: Icons.check_rounded,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
