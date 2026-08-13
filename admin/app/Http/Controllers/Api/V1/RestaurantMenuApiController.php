<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Models\Food;
use App\Models\FoodCategory;
use App\Models\FoodVariant;
use App\Models\FoodAddon;
use App\Models\FoodImage;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Facades\Cache;

class RestaurantMenuApiController extends Controller
{
    /**
     * GET /api/restaurant/categories
     */
    public function indexCategories(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $categories = FoodCategory::where('restaurant_id', $restaurant->id)
            ->withCount('foods')
            ->orderBy('id', 'asc')
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Categories retrieved successfully',
            'data' => $categories
        ], 200);
    }

    /**
     * POST /api/restaurant/categories
     */
    public function storeCategory(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'description' => 'nullable|string|max:500',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Check duplicate
        $exists = FoodCategory::where('restaurant_id', $restaurant->id)
            ->where('name', $request->name)
            ->exists();

        if ($exists) {
            return response()->json([
                'success' => false,
                'message' => 'A category with this name already exists'
            ], 400);
        }

        $category = FoodCategory::create([
            'restaurant_id' => $restaurant->id,
            'name' => $request->name,
            'description' => $request->description
        ]);

        if ($restaurant) {
            Cache::forget("customer_restaurant_menu_{$restaurant->id}");
            \App\Http\Controllers\Api\V1\CustomerApiController::clearCache();
        }

        return response()->json([
            'success' => true,
            'message' => 'Category created successfully',
            'data' => $category
        ], 201);
    }

    /**
     * PUT /api/restaurant/categories/{id}
     */
    public function updateCategory(Request $request, $id)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $category = FoodCategory::where('restaurant_id', $restaurant->id)->find($id);
        if (!$category) {
            return response()->json(['success' => false, 'message' => 'Category not found'], 404);
        }

        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'description' => 'nullable|string|max:500',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Check duplicate name excluding self
        $exists = FoodCategory::where('restaurant_id', $restaurant->id)
            ->where('name', $request->name)
            ->where('id', '!=', $id)
            ->exists();

        if ($exists) {
            return response()->json([
                'success' => false,
                'message' => 'A category with this name already exists'
            ], 400);
        }

        $category->update([
            'name' => $request->name,
            'description' => $request->description
        ]);

        if ($restaurant) {
            Cache::forget("customer_restaurant_menu_{$restaurant->id}");
            \App\Http\Controllers\Api\V1\CustomerApiController::clearCache();
        }

        return response()->json([
            'success' => true,
            'message' => 'Category updated successfully',
            'data' => $category
        ], 200);
    }

    /**
     * DELETE /api/restaurant/categories/{id}
     */
    public function destroyCategory(Request $request, $id)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $category = FoodCategory::where('restaurant_id', $restaurant->id)->find($id);
        if (!$category) {
            return response()->json(['success' => false, 'message' => 'Category not found'], 404);
        }

        $category->delete();

        if ($restaurant) {
            Cache::forget("customer_restaurant_menu_{$restaurant->id}");
            \App\Http\Controllers\Api\V1\CustomerApiController::clearCache();
        }

        return response()->json([
            'success' => true,
            'message' => 'Category deleted successfully',
            'data' => null
        ], 200);
    }

    /**
     * GET /api/restaurant/menu
     */
    public function indexMenu(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        // Return food categories nested with foods, variants, addons, images
        $menu = FoodCategory::where('restaurant_id', $restaurant->id)
            ->with(['foods' => function($query) {
                $query->with(['variants', 'addons', 'images']);
            }])
            ->get();

        return response()->json([
            'success' => true,
            'message' => 'Menu loaded successfully',
            'data' => $menu
        ], 200);
    }

    /**
     * POST /api/restaurant/menu
     */
    public function storeMenu(Request $request)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $validator = Validator::make($request->all(), [
            'food_category_id' => 'required|exists:food_categories,id',
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'price' => 'required|numeric|min:0',
            'discount_price' => 'nullable|numeric|min:0',
            'preparation_time' => 'nullable|integer|min:1',
            'gst' => 'nullable|numeric|min:0|max:100',
            'packing_charges' => 'nullable|numeric|min:0',
            'ingredients' => 'nullable|string',
            'image' => 'nullable|string',
            'is_veg' => 'required|boolean',
            'is_available' => 'required|boolean',
            'variants' => 'nullable|array',
            'variants.*.name' => 'required|string',
            'variants.*.price' => 'required|numeric|min:0',
            'variants.*.is_available' => 'required|boolean',
            'addons' => 'nullable|array',
            'addons.*.name' => 'required|string',
            'addons.*.price' => 'required|numeric|min:0',
            'addons.*.is_available' => 'required|boolean',
            'gallery' => 'nullable|array',
            'gallery.*' => 'required|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Verify category belongs to restaurant
        $category = FoodCategory::where('restaurant_id', $restaurant->id)->find($request->food_category_id);
        if (!$category) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid category selected'
            ], 400);
        }

        // Check duplicate food name in category
        $exists = Food::where('restaurant_id', $restaurant->id)
            ->where('food_category_id', $request->food_category_id)
            ->where('name', $request->name)
            ->exists();

        if ($exists) {
            return response()->json([
                'success' => false,
                'message' => 'A food item with this name already exists in the selected category'
            ], 400);
        }

        DB::beginTransaction();
        try {
            $food = Food::create([
                'restaurant_id' => $restaurant->id,
                'food_category_id' => $request->food_category_id,
                'name' => $request->name,
                'description' => $request->description,
                'price' => $request->price,
                'discount_price' => $request->discount_price ?? 0.00,
                'preparation_time' => $request->preparation_time ?? 15,
                'gst' => $request->gst ?? 0.00,
                'packing_charges' => $request->packing_charges ?? 0.00,
                'ingredients' => $request->ingredients,
                'image' => $request->image,
                'is_veg' => $request->is_veg,
                'is_available' => $request->is_available
            ]);

            // Save variants
            if ($request->variants) {
                foreach ($request->variants as $variantData) {
                    FoodVariant::create([
                        'food_id' => $food->id,
                        'name' => $variantData['name'],
                        'price' => $variantData['price'],
                        'is_available' => $variantData['is_available']
                    ]);
                }
            }

            // Save addons
            if ($request->addons) {
                foreach ($request->addons as $addonData) {
                    FoodAddon::create([
                        'food_id' => $food->id,
                        'name' => $addonData['name'],
                        'price' => $addonData['price'],
                        'is_available' => $addonData['is_available']
                    ]);
                }
            }

            // Save gallery images
            if ($request->gallery) {
                foreach ($request->gallery as $imagePath) {
                    FoodImage::create([
                        'food_id' => $food->id,
                        'image_path' => $imagePath
                    ]);
                }
            }

            DB::commit();
            $food->load(['variants', 'addons', 'images']);

            Cache::forget("customer_restaurant_menu_{$restaurant->id}");
            CustomerApiController::clearCache();

            return response()->json([
                'success' => true,
                'message' => 'Food item added successfully',
                'data' => $food
            ], 201);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Failed to save food item: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * PUT /api/restaurant/menu/{id}
     */
    public function updateMenu(Request $request, $id)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $food = Food::where('restaurant_id', $restaurant->id)->find($id);
        if (!$food) {
            return response()->json(['success' => false, 'message' => 'Food item not found'], 404);
        }

        $validator = Validator::make($request->all(), [
            'food_category_id' => 'required|exists:food_categories,id',
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'price' => 'required|numeric|min:0',
            'discount_price' => 'nullable|numeric|min:0',
            'preparation_time' => 'nullable|integer|min:1',
            'gst' => 'nullable|numeric|min:0|max:100',
            'packing_charges' => 'nullable|numeric|min:0',
            'ingredients' => 'nullable|string',
            'image' => 'nullable|string',
            'is_veg' => 'required|boolean',
            'is_available' => 'required|boolean',
            'variants' => 'nullable|array',
            'variants.*.name' => 'required|string',
            'variants.*.price' => 'required|numeric|min:0',
            'variants.*.is_available' => 'required|boolean',
            'addons' => 'nullable|array',
            'addons.*.name' => 'required|string',
            'addons.*.price' => 'required|numeric|min:0',
            'addons.*.is_available' => 'required|boolean',
            'gallery' => 'nullable|array',
            'gallery.*' => 'required|string'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        // Check duplicate name excluding self
        $exists = Food::where('restaurant_id', $restaurant->id)
            ->where('food_category_id', $request->food_category_id)
            ->where('name', $request->name)
            ->where('id', '!=', $id)
            ->exists();

        if ($exists) {
            return response()->json([
                'success' => false,
                'message' => 'A food item with this name already exists in this category'
            ], 400);
        }

        DB::beginTransaction();
        try {
            $food->update([
                'food_category_id' => $request->food_category_id,
                'name' => $request->name,
                'description' => $request->description,
                'price' => $request->price,
                'discount_price' => $request->discount_price ?? 0.00,
                'preparation_time' => $request->preparation_time ?? 15,
                'gst' => $request->gst ?? 0.00,
                'packing_charges' => $request->packing_charges ?? 0.00,
                'ingredients' => $request->ingredients,
                'image' => $request->image,
                'is_veg' => $request->is_veg,
                'is_available' => $request->is_available
            ]);

            // Reconcile variants (simple clean delete and recreate)
            FoodVariant::where('food_id', $food->id)->delete();
            if ($request->variants) {
                foreach ($request->variants as $variantData) {
                    FoodVariant::create([
                        'food_id' => $food->id,
                        'name' => $variantData['name'],
                        'price' => $variantData['price'],
                        'is_available' => $variantData['is_available']
                    ]);
                }
            }

            // Reconcile addons
            FoodAddon::where('food_id', $food->id)->delete();
            if ($request->addons) {
                foreach ($request->addons as $addonData) {
                    FoodAddon::create([
                        'food_id' => $food->id,
                        'name' => $addonData['name'],
                        'price' => $addonData['price'],
                        'is_available' => $addonData['is_available']
                    ]);
                }
            }

            // Reconcile gallery
            FoodImage::where('food_id', $food->id)->delete();
            if ($request->gallery) {
                foreach ($request->gallery as $imagePath) {
                    FoodImage::create([
                        'food_id' => $food->id,
                        'image_path' => $imagePath
                    ]);
                }
            }

            DB::commit();
            $food->load(['variants', 'addons', 'images']);

            Cache::forget("customer_restaurant_menu_{$restaurant->id}");
            CustomerApiController::clearCache();

            return response()->json([
                'success' => true,
                'message' => 'Food item updated successfully',
                'data' => $food
            ], 200);

        } catch (\Exception $e) {
            DB::rollBack();
            return response()->json([
                'success' => false,
                'message' => 'Failed to update food item: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * DELETE /api/restaurant/menu/{id}
     */
    public function destroyMenu(Request $request, $id)
    {
        $restaurant = $request->attributes->get('restaurant');
        if (!$restaurant) {
            return response()->json(['success' => false, 'message' => 'Unauthorized'], 401);
        }

        $food = Food::where('restaurant_id', $restaurant->id)->find($id);
        if (!$food) {
            return response()->json(['success' => false, 'message' => 'Food item not found'], 404);
        }

        $food->delete();

        Cache::forget("customer_restaurant_menu_{$restaurant->id}");
        CustomerApiController::clearCache();

        return response()->json([
            'success' => true,
            'message' => 'Food item deleted successfully',
            'data' => null
        ], 200);
    }

    /**
     * POST /api/restaurant/menu/upload-image
     */
    public function uploadImage(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'image' => 'required|image|mimes:jpeg,png,jpg,webp|max:2048'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        if ($request->hasFile('image')) {
            $path = $request->file('image')->store('uploads/menu', 'public');
            $url = asset('storage/' . $path);
            $fileName = basename($path);
            return response()->json([
                'status'    => true,
                'success'   => true,
                'message'   => 'Image uploaded successfully',
                'data'      => [
                    'url'       => $url,
                    'path'      => $path,
                    'file_name' => $fileName
                ],
                'url'       => $url,
                'path'      => $path,
                'file_name' => $fileName
            ], 200);
        }

        return response()->json(['success' => false, 'message' => 'No image file uploaded'], 400);
    }

    /**
     * POST /api/restaurant/menu/upload-gallery
     */
    public function uploadGallery(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'images' => 'required|array',
            'images.*' => 'required|image|mimes:jpeg,png,jpg,webp|max:2048'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        $urls = [];
        if ($request->hasFile('images')) {
            foreach ($request->file('images') as $file) {
                $path = $file->store('uploads/menu/gallery', 'public');
                $urls[] = [
                    'url' => asset('storage/' . $path),
                    'path' => 'storage/' . $path
                ];
            }
        }

        return response()->json([
            'success' => true,
            'message' => 'Gallery images uploaded successfully',
            'data' => $urls
        ], 200);
    }

    /**
     * POST /api/restaurant/menu/update-stock
     */
    public function updateStock(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'type' => 'required|in:food,variant,addon',
            'id' => 'required|integer',
            'is_available' => 'required|boolean'
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $validator->errors()
            ], 422);
        }

        $restaurant = $request->attributes->get('restaurant');

        if ($request->type == 'food') {
            $item = Food::where('restaurant_id', $restaurant->id)->find($request->id);
            if (!$item) return response()->json(['success' => false, 'message' => 'Item not found'], 404);
            $item->update(['is_available' => $request->is_available]);
        } elseif ($request->type == 'variant') {
            $item = FoodVariant::whereHas('food', function($query) use ($restaurant) {
                $query->where('restaurant_id', $restaurant->id);
            })->find($request->id);
            if (!$item) return response()->json(['success' => false, 'message' => 'Variant not found'], 404);
            $item->update(['is_available' => $request->is_available]);
        } else {
            $item = FoodAddon::whereHas('food', function($query) use ($restaurant) {
                $query->where('restaurant_id', $restaurant->id);
            })->find($request->id);
            if (!$item) return response()->json(['success' => false, 'message' => 'Addon not found'], 404);
            $item->update(['is_available' => $request->is_available]);
        }

        if ($restaurant) {
            Cache::forget("customer_restaurant_menu_{$restaurant->id}");
            CustomerApiController::clearCache();
        }

        return response()->json([
            'success' => true,
            'message' => 'Stock status updated successfully',
            'data' => $item
        ], 200);
    }
}
