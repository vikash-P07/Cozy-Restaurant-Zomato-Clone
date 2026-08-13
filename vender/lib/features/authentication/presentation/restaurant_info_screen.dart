import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/registration_provider.dart';
import '../../common/widgets/primary_button.dart';

class RestaurantInfoScreen extends ConsumerStatefulWidget {
  const RestaurantInfoScreen({super.key});

  @override
  ConsumerState<RestaurantInfoScreen> createState() => _RestaurantInfoScreenState();
}

class _RestaurantInfoScreenState extends ConsumerState<RestaurantInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _ownerNameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _ownerPasswordController;
  late TextEditingController _cityController;
  
  String _restaurantType = 'Both'; // Veg, Non-Veg, Both
  final List<String> _selectedCuisines = [];
  String _openingTime = '09:00';
  String _closingTime = '23:00';

  final List<String> _availableCuisines = [
    'Italian', 'Chinese', 'North Indian', 'South Indian', 
    'Mexican', 'Continental', 'Desserts', 'Beverages'
  ];

  @override
  void initState() {
    super.initState();
    final draft = ref.read(registrationProvider);
    _nameController = TextEditingController(text: draft.name);
    _ownerNameController = TextEditingController(text: draft.ownerName);
    _phoneController = TextEditingController(text: draft.ownerPhone);
    _emailController = TextEditingController(text: draft.ownerEmail);
    _ownerPasswordController = TextEditingController(text: draft.ownerPassword);
    _cityController = TextEditingController(text: draft.city);
    _selectedCuisines.addAll(draft.cuisineType.split(',').where((c) => c.isNotEmpty));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _ownerPasswordController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _saveDraft() {
    ref.read(registrationProvider.notifier).updateField(
      name: _nameController.text,
      ownerName: _ownerNameController.text,
      ownerPhone: _phoneController.text,
      ownerEmail: _emailController.text,
      ownerPassword: _ownerPasswordController.text,
      city: _cityController.text,
      cuisineType: _selectedCuisines.join(','),
      step: 1,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Onboarding draft saved successfully.')),
    );
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      ref.read(registrationProvider.notifier).updateField(
        name: _nameController.text,
        ownerName: _ownerNameController.text,
        ownerPhone: _phoneController.text,
        ownerEmail: _emailController.text,
        ownerPassword: _ownerPasswordController.text,
        city: _cityController.text,
        cuisineType: _selectedCuisines.join(','),
        step: 2,
      );
      context.push('/register/address');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primary),
          onPressed: () => context.pop(),
        ),
        title: const Text('Restaurant Onboarding'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Progress Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Step 2 of 7',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'Restaurant Information',
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: 2 / 7,
                      backgroundColor: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
            
            // Scrollable Forms
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Basic Details Card
                      _buildCard(
                        isDark: isDark,
                        title: 'Basic Details',
                        icon: Icons.store_rounded,
                        children: [
                          _buildTextField(
                            label: 'Restaurant Name',
                            controller: _nameController,
                            placeholder: 'e.g. The Spicy Bistro',
                            validator: (v) => v == null || v.isEmpty ? 'Restaurant Name is required' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'Owner Name',
                            controller: _ownerNameController,
                            placeholder: 'Full name as per ID',
                            validator: (v) => v == null || v.isEmpty ? 'Owner Name is required' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'Owner Mobile Number',
                            controller: _phoneController,
                            placeholder: 'e.g. 9876543210',
                            keyboardType: TextInputType.phone,
                            validator: (v) => v == null || v.isEmpty ? 'Owner mobile number is required' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'Owner Email Address',
                            controller: _emailController,
                            placeholder: 'e.g. owner@bistro.com',
                            keyboardType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Owner email is required';
                              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) {
                                return 'Enter a valid email address';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'Account Password',
                            controller: _ownerPasswordController,
                            placeholder: 'Minimum 6 characters',
                            obscureText: true,
                            validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            label: 'City',
                            controller: _cityController,
                            placeholder: 'e.g. Noida',
                            validator: (v) => v == null || v.isEmpty ? 'City is required' : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Restaurant Type Selector
                      _buildCard(
                        isDark: isDark,
                        title: 'Restaurant Type',
                        icon: Icons.restaurant_rounded,
                        children: [
                          Row(
                            children: [
                              _buildTypeButton('Veg', AppColors.success, isDark),
                              const SizedBox(width: 8),
                              _buildTypeButton('Non-Veg', AppColors.error, isDark),
                              const SizedBox(width: 8),
                              _buildTypeButton('Both', AppColors.secondary, isDark),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Cuisine Selection Chips
                      _buildCard(
                        isDark: isDark,
                        title: 'Cuisines',
                        icon: Icons.set_meal_rounded,
                        subtitle: 'Select all that apply',
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _availableCuisines.map((cuisine) {
                              final isSelected = _selectedCuisines.contains(cuisine);
                              return FilterChip(
                                label: Text(cuisine),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() {
                                    if (selected) {
                                      _selectedCuisines.add(cuisine);
                                    } else {
                                      _selectedCuisines.remove(cuisine);
                                    }
                                  });
                                },
                                selectedColor: AppColors.primary.withValues(alpha: 0.2),
                                checkmarkColor: AppColors.primary,
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Operating Hours
                      _buildCard(
                        isDark: isDark,
                        title: 'Operating Hours',
                        icon: Icons.schedule_rounded,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: _buildTimePicker(
                                  label: 'Opening Time',
                                  value: _openingTime,
                                  onChanged: (v) => setState(() => _openingTime = v),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildTimePicker(
                                  label: 'Closing Time',
                                  value: _closingTime,
                                  onChanged: (v) => setState(() => _closingTime = v),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          border: Border(top: BorderSide(color: isDark ? AppColors.borderDark : AppColors.borderLight)),
        ),
        child: Row(
          children: [
            InkWell(
              onTap: _saveDraft,
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.save_rounded, color: AppColors.primary),
                    Text('Save Progress', style: TextStyle(fontSize: 12, color: AppColors.primary)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                text: 'Continue',
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCard({
    required bool isDark,
    required String title,
    required IconData icon,
    String? subtitle,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppColors.primary, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? AppColors.textMutedDark : AppColors.textMutedLight,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String placeholder,
    TextInputType? keyboardType,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          obscureText: obscureText,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: placeholder,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }

  Widget _buildTypeButton(String label, Color color, bool isDark) {
    final isSelected = _restaurantType == label;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          side: BorderSide(
            color: isSelected ? AppColors.primary : (isDark ? AppColors.borderDark : AppColors.borderLight),
            width: isSelected ? 2 : 1,
          ),
          backgroundColor: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: () {
          setState(() {
            _restaurantType = label;
          });
        },
        child: Column(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? AppColors.primary : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePicker({
    required String label,
    required String value,
    required Function(String) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final timeParts = value.split(':');
            final initialTime = TimeOfDay(
              hour: int.parse(timeParts[0]),
              minute: int.parse(timeParts[1]),
            );
            final picked = await showTimePicker(
              context: context,
              initialTime: initialTime,
            );
            if (picked != null) {
              final formatted = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
              onChanged(formatted);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade400),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(value, style: const TextStyle(fontSize: 14)),
                const Icon(Icons.access_time_rounded, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
