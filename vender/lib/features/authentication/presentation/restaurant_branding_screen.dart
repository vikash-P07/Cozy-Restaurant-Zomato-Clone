import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/config/constants.dart';
import '../providers/registration_provider.dart';
import '../../common/widgets/primary_button.dart';

class RestaurantBrandingScreen extends ConsumerStatefulWidget {
  const RestaurantBrandingScreen({super.key});

  @override
  ConsumerState<RestaurantBrandingScreen> createState() => _RestaurantBrandingScreenState();
}

class _RestaurantBrandingScreenState extends ConsumerState<RestaurantBrandingScreen> {
  final ImagePicker _picker = ImagePicker();
  bool _isLogoUploading = false;
  bool _isCoverUploading = false;

  Future<void> _pickLogo() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
      if (image != null) {
        setState(() {
          _isLogoUploading = true;
        });
        
        final success = await ref.read(registrationProvider.notifier).uploadLogo(File(image.path));
        
        if (!mounted) return;
        setState(() {
          _isLogoUploading = false;
        });

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Logo uploaded successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload logo.')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLogoUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking logo: $e')),
      );
    }
  }

  Future<void> _pickCover() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image != null) {
        setState(() {
          _isCoverUploading = true;
        });
        
        final success = await ref.read(registrationProvider.notifier).uploadCover(File(image.path));
        
        if (!mounted) return;
        setState(() {
          _isCoverUploading = false;
        });

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Cover image uploaded successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload cover image.')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isCoverUploading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking cover: $e')),
      );
    }
  }

  Future<void> _pickGallery() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(imageQuality: 80);
      if (images.isNotEmpty) {
        final files = images.map((x) => File(x.path)).toList();
        final success = await ref.read(registrationProvider.notifier).uploadGallery(files);

        if (!mounted) return;

        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Gallery images uploaded successfully!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload gallery images.')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking gallery images: $e')),
      );
    }
  }

  void _saveDraft() {
    ref.read(registrationProvider.notifier).updateField(
      step: 4,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Onboarding draft saved successfully.')),
    );
  }

  void _submit() {
    final state = ref.read(registrationProvider);
    if (state.logoUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a Restaurant Logo to proceed.'), backgroundColor: AppColors.error),
      );
      return;
    }
    if (state.coverUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a Cover Image to proceed.'), backgroundColor: AppColors.error),
      );
      return;
    }

    ref.read(registrationProvider.notifier).updateField(
      step: 5,
    );
    context.push('/register/bank');
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final registrationState = ref.watch(registrationProvider);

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
                        'Step 5 of 7',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      Text(
                        'Restaurant Branding',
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
                      value: 5 / 7,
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Primary Assets',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Logo & Cover Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo Box
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Restaurant Logo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: _pickLogo,
                              child: Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  color: isDark ? AppColors.surfaceDark : Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    if (registrationState.logoUrl.isNotEmpty)
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(12),
                                        child: CachedNetworkImage(
                                          imageUrl: registrationState.logoUrl.startsWith('http') 
                                              ? registrationState.logoUrl 
                                              : '${AppConstants.serverBaseUrl}${registrationState.logoUrl}',
                                          width: double.infinity,
                                          height: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                    else
                                      const Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add_a_photo_rounded, color: AppColors.primary, size: 24),
                                          SizedBox(height: 4),
                                          Text('1:1 Ratio', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                        ],
                                      ),
                                    if (_isLogoUploading)
                                      Container(
                                        color: Colors.black.withValues(alpha: 0.5),
                                        child: const Center(child: CircularProgressIndicator()),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        
                        // Cover Box
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Cover Image', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 8),
                              InkWell(
                                onTap: _pickCover,
                                child: Container(
                                  height: 110,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: isDark ? AppColors.surfaceDark : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: isDark ? AppColors.borderDark : AppColors.borderLight),
                                  ),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      if (registrationState.coverUrl.isNotEmpty)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: CachedNetworkImage(
                                            imageUrl: registrationState.coverUrl.startsWith('http') 
                                                ? registrationState.coverUrl 
                                                : '${AppConstants.serverBaseUrl}${registrationState.coverUrl}',
                                            width: double.infinity,
                                            height: double.infinity,
                                            fit: BoxFit.cover,
                                          ),
                                        )
                                      else
                                        const Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.image_rounded, color: AppColors.primary, size: 28),
                                            SizedBox(height: 4),
                                            Text('16:9 Banner Image', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                          ],
                                        ),
                                      if (_isCoverUploading)
                                        Container(
                                          color: Colors.black.withValues(alpha: 0.5),
                                          child: const Center(child: CircularProgressIndicator()),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Gallery Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Photo Gallery', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text('Showcase menu, ambiance (min. 4 photos)', style: TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                        ElevatedButton.icon(
                          onPressed: _pickGallery,
                          icon: const Icon(Icons.upload_rounded, size: 16),
                          label: const Text('Add Photos', style: TextStyle(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                            foregroundColor: AppColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(99)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Gallery grid
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemCount: registrationState.galleryUrls.length + 1,
                      itemBuilder: (context, index) {
                        if (index == registrationState.galleryUrls.length) {
                          // Add button
                          return InkWell(
                            onTap: _pickGallery,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.surfaceDark : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                              ),
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, color: Colors.grey),
                                  SizedBox(height: 4),
                                  Text('Add More', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                ],
                              ),
                            ),
                          );
                        }

                        final url = registrationState.galleryUrls[index];
                        return Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: url.startsWith('http') ? url : '${AppConstants.serverBaseUrl}$url',
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: InkWell(
                                onTap: () {
                                  // Local gallery image removal simulation
                                  setState(() {
                                    registrationState.galleryUrls.removeAt(index);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 100),
                  ],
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
}
