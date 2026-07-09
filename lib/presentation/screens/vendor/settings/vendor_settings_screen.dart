import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../injection.dart';
import '../../../../domain/entities/vendor.dart';
import '../../../../domain/repositories/vendor_repository.dart';
import '../../../blocs/auth/auth_bloc.dart';
import '../../../widgets/common/app_card.dart';
import '../../../widgets/common/loading_widget.dart';

class VendorSettingsScreen extends StatefulWidget {
  const VendorSettingsScreen({super.key});

  @override
  State<VendorSettingsScreen> createState() => _VendorSettingsScreenState();
}

class _VendorSettingsScreenState extends State<VendorSettingsScreen> {
  Vendor? _vendor;
  bool _isLoading = true;
  Timer? _autoRefreshTimer;

  @override
  void initState() {
    super.initState();
    _loadVendorProfile();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _autoRefreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _autoRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) _loadVendorProfile();
    });
  }

  Future<void> _loadVendorProfile() async {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      try {
        final vendorRepo = getIt<VendorRepository>();
        final vendor = await vendorRepo.getVendorByUserId(authState.user.id);
        if (mounted) {
          setState(() {
            _vendor = vendor;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _showEditDialog({
    required String title,
    required String currentValue,
    required Function(String) onSave,
    int maxLines = 1,
  }) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: 'Enter $title',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onSave(controller.text);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showTimePicker({required String currentValue, required Function(String) onSave}) async {
    final parts = currentValue.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 9,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );

    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (time != null) {
      final formatted = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      onSave(formatted);
    }
  }

  Future<void> _updateVendor(Vendor updatedVendor) async {
    try {
      final vendorRepo = getIt<VendorRepository>();
      await vendorRepo.updateVendor(updatedVendor);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings updated successfully')),
        );
        _loadVendorProfile();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: LoadingWidget());
    }

    if (_vendor == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Store Settings'),
          backgroundColor: AppColors.surface,
          elevation: 0,
        ),
        body: const Center(child: Text('Vendor profile not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Store Settings'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadVendorProfile,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadVendorProfile,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Store Info Card
              AppCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: AppColors.warmGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(Icons.store_rounded, color: AppColors.surface, size: 32),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _vendor!.businessName,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              Text(
                                _vendor!.isApproved ? 'Verified Vendor' : 'Pending Verification',
                                style: TextStyle(
                                  color: _vendor!.isApproved ? AppColors.success : AppColors.warning,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: () => _showEditDialog(
                            title: 'Business Name',
                            currentValue: _vendor!.businessName,
                            onSave: (value) => _updateVendor(_vendor!.copyWith(businessName: value)),
                          ),
                          child: const Text('Edit'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildStatChip(Icons.star_rounded, '${_vendor!.rating}', 'Rating'),
                        const SizedBox(width: 8),
                        _buildStatChip(Icons.receipt_rounded, '${_vendor!.totalOrders}', 'Orders'),
                        const SizedBox(width: 8),
                        _buildStatChip(
                          Icons.circle,
                          _vendor!.isActive ? 'Open' : 'Closed',
                          'Status',
                          color: _vendor!.isActive ? AppColors.success : AppColors.error,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Store Details
              const Text(
                'Store Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildSettingsItem(
                icon: Icons.location_on_outlined,
                title: 'Address',
                subtitle: (_vendor!.address?.isEmpty ?? true) ? 'Not set' : _vendor!.address!,
                onTap: () => _showEditDialog(
                  title: 'Address',
                    currentValue: _vendor!.address ?? '',
                  onSave: (value) => _updateVendor(_vendor!.copyWith(address: value)),
                ),
              ),
              _buildSettingsItem(
                icon: Icons.phone_outlined,
                title: 'Phone',
                subtitle: _vendor!.phone ?? 'Not set',
                onTap: () => _showEditDialog(
                  title: 'Phone',
                  currentValue: _vendor!.phone ?? '',
                  onSave: (value) => _updateVendor(_vendor!.copyWith(phone: value)),
                ),
              ),
              _buildSettingsItem(
                icon: Icons.email_outlined,
                title: 'Email',
                subtitle: _vendor!.email ?? 'Not set',
                onTap: () => _showEditDialog(
                  title: 'Email',
                  currentValue: _vendor!.email ?? '',
                  onSave: (value) => _updateVendor(_vendor!.copyWith(email: value)),
                ),
              ),
              _buildSettingsItem(
                icon: Icons.access_time,
                title: 'Opening Hours',
                subtitle: '${_vendor!.openingTime} - ${_vendor!.closingTime}',
                onTap: () => _showOpeningHoursDialog(),
              ),
              _buildSettingsItem(
                icon: Icons.description_outlined,
                title: 'Description',
                subtitle: _vendor!.description ?? 'Not set',
                onTap: () => _showEditDialog(
                  title: 'Description',
                  currentValue: _vendor!.description ?? '',
                  onSave: (value) => _updateVendor(_vendor!.copyWith(description: value)),
                  maxLines: 3,
                ),
              ),

              const SizedBox(height: 24),

              // Store Status
              const Text(
                'Store Status',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              AppCard(
                margin: EdgeInsets.zero,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (_vendor!.isActive ? AppColors.success : AppColors.error).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.power_settings_new,
                        color: _vendor!.isActive ? AppColors.success : AppColors.error,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Store Open/Closed',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            _vendor!.isActive ? 'Your store is open for orders' : 'Your store is currently closed',
                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _vendor!.isActive,
                      activeColor: AppColors.success,
                      onChanged: (value) => _updateVendor(_vendor!.copyWith(isActive: value)),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Account
              const Text(
                'Account',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildSettingsItem(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: '',
                onTap: () {},
              ),
              _buildSettingsItem(
                icon: Icons.logout,
                title: 'Logout',
                subtitle: '',
                onTap: () => _showLogoutConfirmation(),
                isDestructive: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(IconData icon, String value, String label, {Color? color}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: (color ?? AppColors.primary).withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: color ?? AppColors.primary),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(fontWeight: FontWeight.bold, color: color ?? AppColors.primary),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  void _showOpeningHoursDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Opening Hours'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Opening Time'),
              subtitle: Text(_vendor!.openingTime),
              trailing: const Icon(Icons.edit),
              onTap: () {
                Navigator.pop(context);
                _showTimePicker(
                  currentValue: _vendor!.openingTime,
                  onSave: (value) => _updateVendor(_vendor!.copyWith(openingTime: value)),
                );
              },
            ),
            ListTile(
              title: const Text('Closing Time'),
              subtitle: Text(_vendor!.closingTime),
              trailing: const Icon(Icons.edit),
              onTap: () {
                Navigator.pop(context);
                _showTimePicker(
                  currentValue: _vendor!.closingTime,
                  onSave: (value) => _updateVendor(_vendor!.copyWith(closingTime: value)),
                );
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: AppCard(
        margin: EdgeInsets.zero,
        onTap: onTap,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (isDestructive ? AppColors.error : AppColors.primary).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: isDestructive ? AppColors.error : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: isDestructive ? AppColors.error : AppColors.textPrimary,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isDestructive ? AppColors.error : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
