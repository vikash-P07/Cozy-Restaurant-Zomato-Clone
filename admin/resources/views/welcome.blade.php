<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
    <title>COZY - Order Food Online</title>
    <script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700;900&amp;display=swap" rel="stylesheet"/>
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&amp;display=swap" rel="stylesheet"/>
    <script id="tailwind-config">
        tailwind.config = {
            darkMode: "class",
            theme: {
                extend: {
                    "colors": {
                        "tertiary-fixed-dim": "#71d7cf",
                        "on-primary": "#ffffff",
                        "primary-fixed-dim": "#ffb3b1",
                        "text-secondary": "#6E6E6E",
                        "inverse-primary": "#ffb3b1",
                        "primary": "#b7122a",
                        "success": "#2E7D32",
                        "on-background": "#271717",
                        "on-secondary-container": "#5f2b00",
                        "on-tertiary": "#ffffff",
                        "secondary-container": "#fd811a",
                        "on-tertiary-container": "#f3fffd",
                        "on-primary-fixed-variant": "#92001c",
                        "surface-dim": "#f0d3d2",
                        "surface-variant": "#f9dcda",
                        "border": "#E5E5E5",
                        "primary-fixed": "#ffdad8",
                        "error-container": "#ffdad6",
                        "tertiary": "#006762",
                        "outline": "#8f6f6e",
                        "surface-tint": "#bb162c",
                        "secondary-fixed": "#ffdbc8",
                        "background": "#fff8f7",
                        "on-secondary-fixed": "#311300",
                        "on-tertiary-fixed-variant": "#00504c",
                        "on-error": "#ffffff",
                        "secondary": "#984800",
                        "on-secondary-fixed-variant": "#733500",
                        "tertiary-container": "#00837c",
                        "on-primary-container": "#fffbff",
                        "on-surface-variant": "#5b403f",
                        "surface-container-low": "#fff0ef",
                        "surface-container-highest": "#f9dcda",
                        "inverse-on-surface": "#ffedeb",
                        "primary-dark": "#C81E2A",
                        "inverse-surface": "#3e2c2b",
                        "on-primary-fixed": "#410007",
                        "warning": "#F5A623",
                        "on-surface": "#271717",
                        "text-primary": "#1C1C1C",
                        "error": "#D32F2F",
                        "secondary-fixed-dim": "#ffb689",
                        "on-error-container": "#93000a",
                        "on-tertiary-fixed": "#00201e",
                        "outline-variant": "#e4bebc",
                        "text-muted": "#9E9E9E",
                        "surface-container-high": "#ffe1e0",
                        "on-secondary": "#ffffff",
                        "surface": "#F8F8F8",
                        "surface-container": "#ffe9e8",
                        "primary-container": "#db313f",
                        "tertiary-fixed": "#8ef4eb",
                        "surface-container-lowest": "#ffffff",
                        "surface-bright": "#fff8f7"
                    },
                    "borderRadius": {
                        "DEFAULT": "0.25rem",
                        "lg": "0.5rem",
                        "xl": "0.75rem",
                        "full": "9999px"
                    },
                    "spacing": {
                        "xs": "4px",
                        "card-padding": "12px",
                        "section-gap": "24px",
                        "lg": "16px",
                        "xl": "24px",
                        "sm": "8px",
                        "base": "4px",
                        "screen-margin": "16px",
                        "xxl": "32px",
                        "md": "12px"
                    },
                    "fontFamily": {
                        "headline-md": ["Inter"],
                        "headline-sm": ["Inter"],
                        "body-md": ["Inter"],
                        "caption": ["Inter"],
                        "label-md": ["Inter"],
                        "headline-lg": ["Inter"]
                    },
                    "fontSize": {
                        "headline-md": ["20px", { "lineHeight": "28px", "fontWeight": "600" }],
                        "headline-sm": ["16px", { "lineHeight": "24px", "fontWeight": "600" }],
                        "body-md": ["14px", { "lineHeight": "20px", "fontWeight": "400" }],
                        "caption": ["12px", { "lineHeight": "16px", "fontWeight": "400" }],
                        "label-md": ["14px", { "lineHeight": "20px", "fontWeight": "600" }],
                        "headline-lg": ["24px", { "lineHeight": "32px", "fontWeight": "700" }],
                        "hero": ["48px", { "lineHeight": "56px", "fontWeight": "900" }]
                    }
                }
            }
        }
    </script>
    <style>
        body { font-family: 'Inter', sans-serif; background-color: #fff8f7; color: #271717; }
        .hide-scrollbar::-webkit-scrollbar { display: none; }
        .hide-scrollbar { -ms-overflow-style: none; scrollbar-width: none; }
        
        @keyframes float {
            0% { transform: translateY(0px); }
            50% { transform: translateY(-10px); }
            100% { transform: translateY(0px); }
        }
        .hero-float { animation: float 6s ease-in-out infinite; }
    </style>
</head>
<body class="bg-background min-h-screen flex flex-col">
    <!-- TopNavBar -->
    <header class="w-full top-0 left-0 fixed z-50 bg-white/70 backdrop-blur-md border-b border-border/30 shadow-sm">
        <div class="flex justify-between items-center px-screen-margin py-sm max-w-7xl mx-auto">
            <div class="font-headline-lg text-headline-lg font-bold text-primary">
                COZY
            </div>
            <nav class="hidden md:flex gap-lg items-center">
                <a class="bg-[#E23744] text-white px-lg py-sm rounded-lg font-label-md text-label-md scale-95 active:opacity-80 transition-all hover:bg-[#c92e39]" href="/admin/login">Admin Login</a>
            </nav>
        </div>
    </header>

    <!-- Main Content Canvas -->
    <main class="flex-grow">
        <!-- 1. Hero Section -->
        <section class="relative pt-16 pb-8 md:pt-20 md:pb-12 overflow-hidden">
            <!-- Background Decoration -->
            <div class="absolute top-[-10%] right-[-5%] w-[800px] h-[800px] bg-primary-fixed rounded-full mix-blend-multiply filter blur-3xl opacity-50 z-0"></div>
            <div class="absolute bottom-[-10%] left-[-10%] w-[600px] h-[600px] bg-secondary-fixed rounded-full mix-blend-multiply filter blur-3xl opacity-30 z-0"></div>
            <div class="max-w-7xl mx-auto px-screen-margin relative z-10">
                <div class="grid grid-cols-1 lg:grid-cols-2 gap-xl items-center">
                    <!-- Left: Content -->
                    <div class="flex flex-col gap-lg md:gap-xl max-w-2xl">
                        <h1 class="text-5xl md:text-[64px] leading-tight font-black text-on-surface tracking-tight">
                            {{ $hero['title'] ?? "Craving something? We've got it delivered" }}
                        </h1>
                        <p class="font-body-md text-body-md md:text-lg text-text-secondary max-w-lg">
                            {{ $hero['subtitle'] ?? 'Get fresh meals delivered fast. Discover top-rated local eats and exclusive deals tailored to your cravings.' }}
                        </p>
                        <!-- Search Bar -->
                        <div class="bg-surface rounded-full p-sm flex items-center shadow-sm border border-border focus-within:border-primary transition-colors mt-sm">
                            <span class="material-symbols-outlined text-text-muted ml-md" style="font-variation-settings: 'FILL' 0;">location_on</span>
                            <input class="bg-transparent border-none focus:ring-0 w-full font-body-md text-body-md text-on-surface px-md placeholder:text-text-muted outline-none h-10" placeholder="Enter your delivery location" type="text"/>
                            <button class="bg-primary text-on-primary rounded-full px-lg py-sm font-label-md text-label-md h-12 hover:bg-primary-dark transition-colors whitespace-nowrap shrink-0 flex items-center gap-xs">
                                {{ $hero['cta_text'] ?? 'Find Food' }}
                            </button>
                        </div>
                        <!-- App Badges -->
                        <div class="flex gap-md mt-sm items-center flex-wrap">
                            <p class="font-caption text-caption text-text-muted w-full mb-1">Download Apps:</p>
                            
                            <!-- Customer App Button -->
                            @if(isset($customerApp) && !$customerApp->is_download_enabled && !$customerApp->play_store_url)
                                <div class="h-12 px-4 bg-gray-300 text-gray-500 rounded-lg flex items-center justify-center gap-sm cursor-not-allowed opacity-60 shadow-sm" title="Customer App is currently unavailable for download">
                                    <span class="material-symbols-outlined text-gray-500 text-xl">shopping_bag</span>
                                    <div class="flex flex-col text-left">
                                        <span class="text-[9px] leading-none text-gray-500">Customer App</span>
                                        <span class="text-xs font-bold leading-tight">Unavailable</span>
                                    </div>
                                </div>
                            @else
                                <a href="/downloads/customer.apk" class="h-12 px-4 bg-primary text-white rounded-lg flex items-center justify-center gap-sm cursor-pointer hover:bg-primary-dark transition-all scale-95 active:opacity-90 shadow-sm">
                                    <span class="material-symbols-outlined text-white text-xl">shopping_bag</span>
                                    <div class="flex flex-col text-left">
                                        <span class="text-[9px] leading-none text-pink-200">Customer App</span>
                                        <span class="text-xs font-bold leading-tight">{{ isset($customerApp) && $customerApp->play_store_url ? 'Google Play' : 'Download APK' }}</span>
                                    </div>
                                </a>
                            @endif
                            
                            <!-- Restaurant Partner App Button -->
                            @if(isset($restaurantApp) && !$restaurantApp->is_download_enabled && !$restaurantApp->play_store_url)
                                <div class="h-12 px-4 bg-gray-300 text-gray-500 rounded-lg flex items-center justify-center gap-sm cursor-not-allowed opacity-60 shadow-sm" title="Restaurant App is currently unavailable for download">
                                    <span class="material-symbols-outlined text-gray-500 text-xl">store</span>
                                    <div class="flex flex-col text-left">
                                        <span class="text-[9px] leading-none text-gray-500">Restaurant Partner</span>
                                        <span class="text-xs font-bold leading-tight">Unavailable</span>
                                    </div>
                                </div>
                            @else
                                <a href="/downloads/vender.apk" class="h-12 px-4 bg-[#fd811a] text-white rounded-lg flex items-center justify-center gap-sm cursor-pointer hover:bg-orange-600 transition-all scale-95 active:opacity-90 shadow-sm">
                                    <span class="material-symbols-outlined text-white text-xl">store</span>
                                    <div class="flex flex-col text-left">
                                        <span class="text-[9px] leading-none text-orange-100">Restaurant Partner</span>
                                        <span class="text-xs font-bold leading-tight">{{ isset($restaurantApp) && $restaurantApp->play_store_url ? 'Google Play' : 'Download APK' }}</span>
                                    </div>
                                </a>
                            @endif

                            <!-- Delivery Partner App Button -->
                            @if(isset($deliveryApp) && !$deliveryApp->is_download_enabled && !$deliveryApp->play_store_url)
                                <div class="h-12 px-4 bg-gray-300 text-gray-500 rounded-lg flex items-center justify-center gap-sm cursor-not-allowed opacity-60 shadow-sm" title="Delivery App is currently unavailable for download">
                                    <span class="material-symbols-outlined text-gray-500 text-xl">directions_bike</span>
                                    <div class="flex flex-col text-left">
                                        <span class="text-[9px] leading-none text-gray-500">Delivery Partner</span>
                                        <span class="text-xs font-bold leading-tight">Unavailable</span>
                                    </div>
                                </div>
                            @else
                                <a href="/downloads/delivery.apk" class="h-12 px-4 bg-success text-white rounded-lg flex items-center justify-center gap-sm cursor-pointer hover:bg-emerald-700 transition-all scale-95 active:opacity-90 shadow-sm">
                                    <span class="material-symbols-outlined text-white text-xl">directions_bike</span>
                                    <div class="flex flex-col text-left">
                                        <span class="text-[9px] leading-none text-emerald-100">Delivery Partner</span>
                                        <span class="text-xs font-bold leading-tight">{{ isset($deliveryApp) && $deliveryApp->play_store_url ? 'Google Play' : 'Download APK' }}</span>
                                    </div>
                                </a>
                            @endif
                        </div>
                    </div>
                    <!-- Right: Image -->
                    <div class="relative hidden lg:block h-[600px]">
                        <div class="absolute inset-0 bg-surface-container rounded-full w-[500px] h-[500px] m-auto blur-2xl opacity-60"></div>
                        <img class="object-cover w-[550px] h-[550px] rounded-full mx-auto relative z-10 shadow-2xl hero-float border-8 border-white" src="{{ !empty($hero['image_url']) ? $hero['image_url'] : 'https://lh3.googleusercontent.com/aida-public/AB6AXuALyaxuvOQXjMB4VV9thgCIOSlki3faudk1QuCT2zygdJ4hBZ-Kfm8QZ8fb2mnWHsrdg-WeTA270-pCOaxhmgfSdCaUu1PDk2_EdG0xmsnVGl9P2LfANvtlawUBOMKtmLtn900_t-8GI213I_dWTQrpIyE3ogeny5NesU7sT7tlyXOTUW8qb6qrk8vEj7yIfuoMpxqBrlxgKQKG3FSRprVuULFRz6j3g6PSUlm0gpYJ8jp9DlSOm-bRng' }}"/>
                        <!-- Floating Badges -->
                        <div class="absolute top-20 left-0 bg-white p-sm pr-lg rounded-full shadow-lg flex items-center gap-sm z-20 animate-bounce" style="animation-duration: 3s;">
                            <div class="w-10 h-10 rounded-full bg-success/10 flex items-center justify-center">
                                <span class="material-symbols-outlined text-success">stars</span>
                            </div>
                            <div class="flex flex-col">
                                <span class="font-label-md text-label-md">Top Rated</span>
                                <span class="font-caption text-caption text-text-muted">4.9 ★</span>
                            </div>
                        </div>
                        <div class="absolute bottom-20 right-0 bg-white p-sm pr-lg rounded-full shadow-lg flex items-center gap-sm z-20 animate-bounce" style="animation-duration: 4s; animation-delay: 1s;">
                            <div class="w-10 h-10 rounded-full bg-warning/10 flex items-center justify-center">
                                <span class="material-symbols-outlined text-warning">timer</span>
                            </div>
                            <div class="flex flex-col">
                                <span class="font-label-md text-label-md">Fast Delivery</span>
                                <span class="font-caption text-caption text-text-muted">&lt; 30 mins</span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </section>

        <!-- 2. Popular Restaurants Section -->
        <section class="py-xxl bg-surface">
            <div class="max-w-7xl mx-auto px-screen-margin">
                <div class="flex justify-between items-end mb-lg">
                    <h2 class="font-headline-lg text-headline-lg text-on-surface">Popular Restaurants Near You</h2>
                </div>
                <div class="flex gap-lg overflow-x-auto snap-x snap-mandatory hide-scrollbar pb-md pt-xs px-xs -mx-xs">
                    @foreach($popularRestaurants as $restaurant)
                    <div class="snap-start shrink-0 w-[280px] md:w-[320px] bg-white rounded-xl overflow-hidden shadow-sm hover:shadow-md transition-shadow border border-surface-variant group cursor-pointer">
                        <div class="relative aspect-video overflow-hidden">
                            <img alt="{{ $restaurant->name }}" class="w-full h-full object-cover group-hover:scale-105 transition-transform duration-300" src="{{ $restaurant->logo ?: 'https://lh3.googleusercontent.com/aida-public/AB6AXuAC3jKTP9c7bUhD3WbJGZxXclmKFDKfYflMjq9brlutfH4eygX-qMtOtC-Kn8UFfscljVCpdymNnww_nAqhXGaHbHXwaLLabvkYZdgiTuGCryD4SS3pBKyYP6-tE1P7xHn14j_4lUM0TAK0iLTJFWltwEbEeAOnx5Heb_2epf3dmrke9M_9ZqkKJSV9jTLiSUyrnEgwcfF5h6ffbVb1dz4_YN74FXSkVRXY-omF42YSA0rMqxSsoWLpuQ' }}"/>
                            <div class="absolute top-sm right-sm bg-success text-white px-xs py-[2px] rounded text-xs font-bold flex items-center gap-xs">
                                {{ number_format($restaurant->rating, 1) }} <span class="material-symbols-outlined text-[10px]" style="font-variation-settings: 'FILL' 1;">star</span>
                            </div>
                        </div>
                        <div class="p-md">
                            <h3 class="font-headline-sm text-headline-sm text-on-surface mb-xs">{{ $restaurant->name }}</h3>
                            <p class="font-body-md text-body-md text-text-secondary mb-sm">{{ $restaurant->cuisine_type }}</p>
                            <div class="flex items-center gap-xs text-caption text-text-muted">
                                <span class="material-symbols-outlined text-sm">schedule</span>
                                <span>30 mins • {{ $restaurant->city }}</span>
                            </div>
                        </div>
                    </div>
                    @endforeach
                </div>
            </div>
        </section>

        <!-- 3. "Explore Cuisines" Section -->
        <section class="py-xxl bg-surface-container-low">
            <div class="max-w-7xl mx-auto px-screen-margin">
                <div class="flex justify-between items-end mb-lg">
                    <h2 class="font-headline-lg text-headline-lg text-on-surface">Explore Cuisines</h2>
                </div>
                <!-- Horizontal Scroll Container -->
                <div class="flex gap-lg overflow-x-auto snap-x snap-mandatory hide-scrollbar pb-md pt-xs px-xs -mx-xs">
                    @foreach($cuisines as $cuisine)
                    <div class="snap-start shrink-0 flex flex-col items-center gap-sm cursor-pointer group">
                        <div class="w-24 h-24 md:w-32 md:h-32 rounded-full overflow-hidden shadow-sm group-hover:shadow-md transition-all group-hover:scale-105 border-4 border-white bg-white">
                            <img class="w-full h-full object-cover" src="{{ $cuisine['image_url'] }}"/>
                        </div>
                        <span class="font-label-md text-label-md text-on-surface group-hover:text-primary transition-colors">{{ $cuisine['name'] }}</span>
                    </div>
                    @endforeach
                </div>
            </div>
        </section>

        <!-- 4. "Why Choose COZY" Section -->
        <section class="py-xxl bg-surface-bright">
            <div class="max-w-7xl mx-auto px-screen-margin">
                <div class="text-center mb-xl">
                    <h2 class="font-headline-lg text-headline-lg text-on-surface mb-sm">Why Choose COZY?</h2>
                    <p class="font-body-md text-body-md text-text-secondary max-w-2xl mx-auto">Experience the best in food delivery with our premium features designed to make your dining seamless and satisfying.</p>
                </div>
                <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-lg">
                    @foreach($whyChooseUs as $card)
                    <div class="bg-white p-lg rounded-xl shadow-sm hover:shadow-md transition-shadow border border-surface-variant flex flex-col items-center text-center group">
                        <div class="w-16 h-16 rounded-full bg-primary-fixed flex items-center justify-center mb-md group-hover:bg-primary transition-colors">
                            <span class="material-symbols-outlined text-primary text-3xl group-hover:text-white transition-colors" style="font-variation-settings: 'FILL' 1;">{{ $card['icon'] }}</span>
                        </div>
                        <h3 class="font-headline-sm text-headline-sm text-on-surface mb-xs">{{ $card['title'] }}</h3>
                        <p class="font-body-md text-body-md text-text-secondary">{{ $card['description'] }}</p>
                    </div>
                    @endforeach
                </div>
            </div>
        </section>
    </main>

    <!-- Footer -->
    <!-- Footer -->
    <footer class="w-full bg-[#181111] text-white border-t border-outline-variant/30 flat no shadows">
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-xl px-screen-margin py-xxl max-w-7xl mx-auto">
            <!-- Company Info / Brand -->
            <div class="flex flex-col gap-sm lg:col-span-1">
                <div class="font-headline-lg text-headline-lg font-black text-white mb-sm">
                    COZY
                </div>
                <p class="font-body-md text-body-md text-gray-300 mb-md">
                    Delivering happiness to your doorstep, one meal at a time.
                </p>
                <!-- App Badges -->
                <div class="flex flex-col gap-xs">
                    <div class="h-10 w-32 bg-black border border-outline-variant/50 rounded-lg flex items-center justify-center gap-xs cursor-pointer hover:bg-neutral-800 transition-colors">
                        <span class="material-symbols-outlined text-white text-sm">apps</span>
                        <div class="flex flex-col text-white">
                            <span class="text-[8px] leading-none text-gray-400">Download on the</span>
                            <span class="text-xs font-bold leading-tight">App Store</span>
                        </div>
                    </div>
                    <div class="h-10 w-32 bg-black border border-outline-variant/50 rounded-lg flex items-center justify-center gap-xs cursor-pointer hover:bg-neutral-800 transition-colors">
                        <span class="material-symbols-outlined text-white text-sm text-success">play_arrow</span>
                        <div class="flex flex-col text-white">
                            <span class="text-[8px] leading-none text-gray-400">GET IT ON</span>
                            <span class="text-xs font-bold leading-tight">Google Play</span>
                        </div>
                    </div>
                </div>
            </div>
            
            <!-- Dynamic Footer Link Columns -->
            @foreach($footerLinks as $column)
            <div class="flex flex-col gap-sm">
                <h4 class="font-label-md text-label-md text-[#fd811a] font-bold mb-xs">{{ $column['column_title'] }}</h4>
                @foreach($column['links'] as $link)
                <a class="font-body-md text-body-md text-gray-300 hover:text-white hover:underline transition-all" href="{{ $link['url'] }}">{{ $link['label'] }}</a>
                @endforeach
            </div>
            @endforeach

            <!-- Newsletter -->
            <div class="flex flex-col gap-sm lg:col-span-1">
                <h4 class="font-label-md text-label-md text-[#fd811a] font-bold mb-xs">Stay Updated</h4>
                <p class="font-body-md text-body-md text-gray-300 mb-xs">Subscribe to get special offers and updates.</p>
                <div class="flex w-full mt-xs">
                    <input class="w-full bg-[#2a1d1d] text-white rounded-l-lg border-none focus:ring-1 focus:ring-primary h-10 px-sm font-body-md text-body-md placeholder:text-gray-500" placeholder="Email address" type="email"/>
                    <button class="bg-primary text-on-primary rounded-r-lg px-sm font-label-md text-label-md h-10 hover:bg-primary-dark transition-colors shrink-0">
                        Subscribe
                    </button>
                </div>
                <!-- Social -->
                <div class="flex gap-md mt-sm">
                    <a class="w-8 h-8 rounded-full bg-[#2a1d1d] flex items-center justify-center text-gray-300 hover:bg-primary hover:text-white transition-colors" href="#">
                        <span class="material-symbols-outlined text-[18px]">public</span>
                    </a>
                    <a class="w-8 h-8 rounded-full bg-[#2a1d1d] flex items-center justify-center text-gray-300 hover:bg-primary hover:text-white transition-colors" href="#">
                        <span class="material-symbols-outlined text-[18px]">photo_camera</span>
                    </a>
                    <a class="w-8 h-8 rounded-full bg-[#2a1d1d] flex items-center justify-center text-gray-300 hover:bg-primary hover:text-white transition-colors" href="#">
                        <span class="material-symbols-outlined text-[18px]">play_circle</span>
                    </a>
                </div>
            </div>
        </div>
        <!-- Copyright -->
        <div class="border-t border-outline-variant/20 mt-lg py-md text-center">
            <p class="font-caption text-caption text-gray-400">
                © 2026 COZY. All rights reserved.
            </p>
        </div>
    </footer>
</body>
</html>
