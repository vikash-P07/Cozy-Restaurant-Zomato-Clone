import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/config/constants.dart';
import '../../../core/theme/app_theme.dart';
import '../data/models/menu_models.dart';
import '../data/repositories/menu_repository.dart';
import '../providers/menu_providers.dart';

class AddFoodScreen extends ConsumerStatefulWidget {
  final FoodItemModel? food;
  const AddFoodScreen({super.key, this.food});

  @override
  ConsumerState<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends ConsumerState<AddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _discountController;
  late TextEditingController _prepTimeController;
  late TextEditingController _gstController;
  late TextEditingController _packingController;
  late TextEditingController _ingredientsController;

  int? _selectedCategoryId;
  bool _isVeg = true;
  bool _isAvailable = true;
  String? _uploadedImagePath;

  // Variants & Add-ons lists
  final List<Map<String, dynamic>> _variants = [];
  final List<Map<String, dynamic>> _addons = [];
  final List<String> _galleryPaths = [];

  final ImagePicker _imagePicker = ImagePicker();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final f = widget.food;
    
    _nameController = TextEditingController(text: f?.name);
    _descController = TextEditingController(text: f?.description);
    _priceController = TextEditingController(text: f?.price.toString());
    _discountController = TextEditingController(text: f?.discountPrice.toString() ?? '0.0');
    _prepTimeController = TextEditingController(text: f?.preparationTime.toString() ?? '15');
    _gstController = TextEditingController(text: f?.gst.toString() ?? '0.0');
    _packingController = TextEditingController(text: f?.packingCharges.toString() ?? '0.0');
    _ingredientsController = TextEditingController(text: f?.ingredients);

    if (f != null) {
      _selectedCategoryId = f.foodCategoryId;
      _isVeg = f.isVeg;
      _isAvailable = f.isAvailable;
      _uploadedImagePath = f.image;
      
      // Load variants
      for (final v in f.variants) {
        _variants.add({
          'name': v.name,
          'price': v.price,
          'is_available': v.isAvailable,
        });
      }

      // Load addons
      for (final a in f.addons) {
        _addons.add({
          'name': a.name,
          'price': a.price,
          'is_available': a.isAvailable,
        });
      }
      
      // Load gallery
      for (final img in f.images) {
        _galleryPaths.add(img.imagePath);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _discountController.dispose();
    _prepTimeController.dispose();
    _gstController.dispose();
    _packingController.dispose();
    _ingredientsController.dispose();
    super.dispose();
  }

  Future<void> _pickBaseImage() async {
    final file = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (file != null) {
      setState(() => _isSaving = true);
      try {
        final repository = ref.read(menuRepositoryProvider);
        final path = await repository.uploadBaseImage(file.path);
        setState(() {
          _uploadedImagePath = path;
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'), backgroundColor: AppColors.error));
        }
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickGalleryImages() async {
    final files = await _imagePicker.pickMultiImage(imageQuality: 70);
    if (files.isNotEmpty) {
      setState(() => _isSaving = true);
      try {
        final repository = ref.read(menuRepositoryProvider);
        final paths = await repository.uploadGallery(files.map((e) => e.path).toList());
        setState(() {
          _galleryPaths.addAll(paths);
        });
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e'), backgroundColor: AppColors.error));
        }
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  void _addVariant() {
    setState(() {
      _variants.add({
        'name': '',
        'price': 0.0,
        'is_available': true,
      });
    });
  }

  void _addAddon() {
    setState(() {
      _addons.add({
        'name': '',
        'price': 0.0,
        'is_available': true,
      });
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a food category'), backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isSaving = true);
    
    final payload = {
      'food_category_id': _selectedCategoryId,
      'name': _nameController.text.trim(),
      'description': _descController.text.trim(),
      'price': double.parse(_priceController.text.trim()),
      'discount_price': double.parse(_discountController.text.trim()),
      'preparation_time': int.parse(_prepTimeController.text.trim()),
      'gst': double.parse(_gstController.text.trim()),
      'packing_charges': double.parse(_packingController.text.trim()),
      'ingredients': _ingredientsController.text.trim().isEmpty ? null : _ingredientsController.text.trim(),
      'image': _uploadedImagePath,
      'is_veg': _isVeg,
      'is_available': _isAvailable,
      'variants': _variants,
      'addons': _addons,
      'gallery': _galleryPaths,
    };

    try {
      final notifier = ref.read(menuListProvider.notifier);
      if (widget.food == null) {
        await notifier.addFoodItem(payload);
      } else {
        await notifier.updateFoodItem(widget.food!.id, payload);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error));
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final menuState = ref.watch(menuListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.bgDark : AppColors.bgLight,
      appBar: AppBar(
        backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
        title: Text(
          widget.food == null ? 'Add Food Item' : 'Edit Food Item',
          style: TextStyle(color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
        ),
        elevation: 0.5,
        actions: [
          if (_isSaving)
            const Center(child: Padding(padding: EdgeInsets.only(right: 16.0), child: CircularProgressIndicator(color: AppColors.primary)))
          else
            IconButton(
              icon: const Icon(LucideIcons.check, color: AppColors.primary),
              onPressed: _save,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Picker section
              _buildImagePickerSection(isDark),
              const SizedBox(height: 16),
              
              // Basic Form Fields
              _buildBasicFields(menuState.categories, isDark),
              const SizedBox(height: 24),
              
              // Variants list
              _buildVariantsSection(isDark),
              const SizedBox(height: 24),

              // Addons list
              _buildAddonsSection(isDark),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePickerSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Base Image', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: _pickBaseImage,
          child: Container(
            height: 120,
            width: double.infinity,
            decoration: BoxDecoration(
              color: isDark ? Colors.white10 : Colors.grey[200],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
            ),
            child: _uploadedImagePath != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      AppConstants.resolveImageUrl(_uploadedImagePath),
                      fit: BoxFit.cover,
                    ),
                  )
                : const Center(child: Icon(LucideIcons.camera, size: 36, color: Colors.grey)),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Gallery Images', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _galleryPaths.length + 1,
            itemBuilder: (context, index) {
              if (index == _galleryPaths.length) {
                return GestureDetector(
                  onTap: _pickGalleryImages,
                  child: Container(
                    width: 80,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.white10 : Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(LucideIcons.plus, color: Colors.grey),
                  ),
                );
              }
              final path = _galleryPaths[index];
              return Container(
                width: 80,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    AppConstants.resolveImageUrl(path),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBasicFields(List<FoodCategoryModel> categories, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          initialValue: _selectedCategoryId,
          decoration: const InputDecoration(labelText: 'Food Category'),
          items: categories.map((c) {
            return DropdownMenuItem<int>(
              value: c.id,
              child: Text(c.name),
            );
          }).toList(),
          onChanged: (val) {
            setState(() {
              _selectedCategoryId = val;
            });
          },
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(labelText: 'Dish Name'),
          validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _descController,
          decoration: const InputDecoration(labelText: 'Description'),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Base Price (₹)'),
                keyboardType: TextInputType.number,
                validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _discountController,
                decoration: const InputDecoration(labelText: 'Discount Price (₹)'),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _prepTimeController,
                decoration: const InputDecoration(labelText: 'Prep Time (mins)'),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _gstController,
                decoration: const InputDecoration(labelText: 'GST (%)'),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _packingController,
          decoration: const InputDecoration(labelText: 'Packing Charges (₹)'),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _ingredientsController,
          decoration: const InputDecoration(labelText: 'Ingredients (Comma separated)'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            const Text('Is Veg?', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            Switch(
              value: _isVeg,
              activeThumbColor: Colors.green,
              onChanged: (val) => setState(() => _isVeg = val),
            ),
            const Spacer(),
            const Text('In Stock?', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 12),
            Switch(
              value: _isAvailable,
              activeThumbColor: AppColors.primary,
              onChanged: (val) => setState(() => _isAvailable = val),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVariantsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Variants (e.g. Half, Full)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            TextButton.icon(
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Add Variant'),
              onPressed: _addVariant,
            ),
          ],
        ),
        ...List.generate(_variants.length, (index) {
          final variant = _variants[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    initialValue: variant['name'],
                    decoration: const InputDecoration(labelText: 'Name'),
                    onChanged: (val) => variant['name'] = val,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    initialValue: variant['price'].toString(),
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => variant['price'] = double.tryParse(val) ?? 0.0,
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash_2, color: AppColors.error, size: 20),
                  onPressed: () => setState(() => _variants.removeAt(index)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildAddonsSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Addons (e.g. Extra Cheese)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            TextButton.icon(
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Add Addon'),
              onPressed: _addAddon,
            ),
          ],
        ),
        ...List.generate(_addons.length, (index) {
          final addon = _addons[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    initialValue: addon['name'],
                    decoration: const InputDecoration(labelText: 'Name'),
                    onChanged: (val) => addon['name'] = val,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    initialValue: addon['price'].toString(),
                    decoration: const InputDecoration(labelText: 'Price'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => addon['price'] = double.tryParse(val) ?? 0.0,
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash_2, color: AppColors.error, size: 20),
                  onPressed: () => setState(() => _addons.removeAt(index)),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
