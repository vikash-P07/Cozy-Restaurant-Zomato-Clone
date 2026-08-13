import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/theme/app_theme.dart';

class ReviewScreen extends StatefulWidget {
  final int orderId;

  const ReviewScreen({
    super.key,
    required this.orderId,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _restaurantRating = 0;
  int _riderRating = 0;
  int _foodRating = 0;
  bool _isAnonymous = false;
  final Set<String> _selectedTags = {};
  final List<String> _attachedPhotos = [];
  final TextEditingController _reviewController = TextEditingController();

  final List<String> _positiveTags = [
    'Delicious Food',
    'Fast Delivery',
    'Good Packaging',
    'Fresh Food',
    'Friendly Staff',
    'Value For Money'
  ];

  final List<String> _negativeTags = [
    'Late Delivery',
    'Cold Food',
    'Bad Packaging',
    'Wrong Order',
    'Poor Taste',
    'Missing Items'
  ];

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  void _submitReview() {
    if (_restaurantRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please rate the restaurant!'), backgroundColor: AppColors.error),
      );
      return;
    }

    // Simulate API call delay
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );

    Future.delayed(const Duration(seconds: 1, milliseconds: 500), () {
      if (!mounted) return;
      Navigator.pop(context); // Pop loader

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          icon: const Icon(LucideIcons.sparkles, color: Colors.amber, size: 48),
          title: const Text('Review Submitted!'),
          content: const Text('Thank you! You have earned 50 loyalty points for this review.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/home');
              },
              child: const Text('Back to Home'),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Rate Order #${widget.orderId}'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Restaurant Rating Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('How was the restaurant?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    const Text('The Burger Club', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 12),
                    _buildStarsSelector(_restaurantRating, (val) {
                      setState(() {
                        _restaurantRating = val;
                      });
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. Food Item Rating Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('Rate the Food items', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('🍔  Double Patty Gourmet Burger', style: TextStyle(fontSize: 13)),
                        const Spacer(),
                        _buildStarsSelector(_foodRating, (val) {
                          setState(() {
                            _foodRating = val;
                          });
                        }, size: 24),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. Delivery Rider Rating Section
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text('Rate Delivery Executive', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    const Text('Ramesh Kumar', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    const SizedBox(height: 12),
                    _buildStarsSelector(_riderRating, (val) {
                      setState(() {
                        _riderRating = val;
                      });
                    }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 4. Review Tags List
            const Text('What stood out? (Optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: (_restaurantRating >= 4 ? _positiveTags : _negativeTags).map((tag) {
                final isSelected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag, style: const TextStyle(fontSize: 11)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                  selectedColor: AppColors.primary.withValues(alpha: 0.15),
                  labelStyle: TextStyle(
                    color: isSelected ? AppColors.primary : Colors.grey,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // 5. Description inputs
            TextField(
              controller: _reviewController,
              maxLines: 4,
              maxLength: 1000,
              decoration: const InputDecoration(
                hintText: 'Share your dining experience, what did you like or dislike about the order?',
                labelText: 'Write a Review',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.all(12),
              ),
            ),
            const SizedBox(height: 16),

            // 6. Photo upload grid
            const Text('Add Photos (Max 5)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                ..._attachedPhotos.map((photo) => Container(
                      margin: const EdgeInsets.only(right: 8),
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Stack(
                        children: [
                          Center(child: Text(photo, style: const TextStyle(fontSize: 24))),
                          Positioned(
                            right: 0,
                            top: 0,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _attachedPhotos.remove(photo);
                                });
                              },
                              child: const CircleAvatar(
                                radius: 8,
                                backgroundColor: Colors.red,
                                child: Icon(Icons.close, size: 10, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                if (_attachedPhotos.length < 5)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _attachedPhotos.add('📸');
                      });
                    },
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.grey.shade100,
                      ),
                      child: const Icon(LucideIcons.camera, color: Colors.grey),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            // 7. Toggle Anonymous
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Post review anonymously', style: TextStyle(fontSize: 13)),
              value: _isAnonymous,
              activeColor: AppColors.primary,
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _isAnonymous = val;
                  });
                }
              },
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              onPressed: _submitReview,
              child: const Text('Submit Review & Ratings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStarsSelector(int activeStars, ValueChanged<int> onSelect, {double size = 32}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starVal = index + 1;
        final isSelected = starVal <= activeStars;
        return IconButton(
          icon: Icon(
            isSelected ? Icons.star : Icons.star_border,
            color: isSelected ? Colors.amber : Colors.grey,
            size: size,
          ),
          onPressed: () => onSelect(starVal),
        );
      }),
    );
  }
}
