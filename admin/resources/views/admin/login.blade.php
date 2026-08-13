<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>COZY Admin - Login</title>
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=block" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;600;700&display=swap" rel="stylesheet">
    <script src="https://cdn.tailwindcss.com?plugins=forms,container-queries"></script>
    
    <script id="tailwind-config">
        try {
            tailwind.config = {
                darkMode: "class",
                theme: {
                    extend: {
                        "colors": {
                            "text-muted": "#9E9E9E",
                            "on-primary-container": "#fffbff",
                            "text-primary": "#1C1C1C",
                            "on-secondary-container": "#5f2b00",
                            "tertiary-fixed-dim": "#71d7cf",
                            "primary": "#e23744",
                            "background": "#fff8f7",
                            "on-tertiary-fixed-variant": "#00504c",
                            "surface-container-lowest": "#ffffff",
                            "on-surface-variant": "#5b403f",
                            "tertiary-fixed": "#8ef4eb",
                            "secondary-fixed": "#ffdbc8",
                            "tertiary": "#006762",
                            "on-error-container": "#93000a",
                            "surface-bright": "#fff8f7",
                            "on-surface": "#271717",
                            "primary-dark": "#c92e39",
                            "on-tertiary-container": "#f3fffd",
                            "outline-variant": "#e4bebc",
                            "inverse-surface": "#3e2c2b",
                            "surface-container-highest": "#f9dcda",
                            "secondary": "#984800",
                            "on-tertiary-fixed": "#00201e",
                            "error-container": "#ffdad6",
                            "surface-container-low": "#fff0ef",
                            "inverse-primary": "#ffb3b1",
                            "surface-container": "#ffe9e8",
                            "on-error": "#ffffff",
                            "surface-dim": "#f0d3d2",
                            "secondary-container": "#fd811a",
                            "on-primary-fixed-variant": "#92001c",
                            "on-secondary": "#ffffff",
                            "on-primary-fixed": "#410007",
                            "success": "#2E7D32",
                            "inverse-on-surface": "#ffedeb",
                            "secondary-fixed-dim": "#ffb689",
                            "outline": "#8f6f6e",
                            "primary-fixed": "#ffdad8",
                            "border": "#E5E5E5",
                            "primary-fixed-dim": "#ffb3b1",
                            "primary-container": "#db313f",
                            "surface-container-high": "#ffe1e0",
                            "surface-variant": "#f9dcda",
                            "warning": "#F5A623",
                            "surface-tint": "#bb162c",
                            "tertiary-container": "#00837c",
                            "on-primary": "#ffffff",
                            "surface": "#F8F8F8",
                            "on-tertiary": "#ffffff",
                            "on-secondary-fixed": "#311300",
                            "text-secondary": "#6E6E6E",
                            "on-secondary-fixed-variant": "#733500",
                            "error": "#D32F2F",
                            "on-background": "#271717"
                        },
                        "borderRadius": {
                            "DEFAULT": "0.25rem",
                            "lg": "0.5rem",
                            "xl": "0.75rem",
                            "full": "9999px"
                        },
                        "spacing": {
                            "xxl": "32px",
                            "xs": "4px",
                            "card-padding": "12px",
                            "sm": "8px",
                            "base": "4px",
                            "lg": "16px",
                            "xl": "24px",
                            "screen-margin": "16px",
                            "md": "12px",
                            "section-gap": "24px"
                        }
                    }
                }
            }
        } catch (_e) {}
    </script>

    <style>
        body {
            font-family: 'Inter', sans-serif;
            background: radial-gradient(circle at center, #fff8f7 0%, #ffe9e8 100%);
        }
    </style>
</head>
<body class="bg-surface text-on-surface font-body-md min-h-screen flex items-center justify-center p-lg relative overflow-hidden">
    
    <div id="login-panel-wrapper" class="max-w-[1024px] w-full mx-auto bg-surface-container-lowest rounded-2xl overflow-hidden flex flex-col md:flex-row shadow-[0_20px_50px_rgba(226,55,68,0.12)] border border-border relative z-10">
        <!-- Left Side: Image/Branding (Hidden on small screens) -->
        <div class="hidden md:flex md:w-1/2 relative bg-surface-container-low flex-col justify-center items-center p-xxl overflow-hidden">
            <div class="absolute inset-0 bg-cover bg-center w-full h-full opacity-70" style="background-image: url('https://lh3.googleusercontent.com/aida-public/AB6AXuAd0uGWisiCaShfO7cEgc1WJkhTwPejNBznkxQ6BLi_hQSOOQ_CB2ZAvXFLitJpCMDv2xva1iLb5AVuBwTEN7Mz34kotNiIbhlQ-Vi8NJ7YgDEq9mtmwd09WRALJHcqv5--Xn0SkAegl0m8StMh1_-nYPJxFHa7r0Y4BQfA-o_7UhKt35ogSbstMwlEdzJVRFfIOWXP3jy6AM4O5aMzzxDBqTiv7F-98fl6bqbVLDAFQGSYpUckXBy96w')"></div>
            <div class="absolute inset-0 bg-gradient-to-t from-background/90 to-transparent"></div>
            <div class="relative z-10 text-center flex flex-col items-center">
                <span class="material-symbols-outlined text-[64px] text-primary mb-xl animate-bounce" style="font-variation-settings: 'FILL' 1; animation-duration: 4s;">restaurant_menu</span>
                <h1 class="text-3xl font-black text-primary-dark mb-sm tracking-tight">COZY Admin</h1>
                <p class="font-body-md text-body-md text-on-surface-variant max-w-sm">Command center for seamless culinary operations and delivery logistics.</p>
            </div>
        </div>

        <!-- Right Side: Login Form -->
        <div class="w-full md:w-1/2 p-xl md:p-xxl flex flex-col justify-center bg-white">
            <div class="mb-xl text-center md:text-left">
                <div class="inline-flex items-center gap-sm bg-surface-container-highest px-md py-sm rounded-full mb-lg text-on-surface-variant">
                    <span class="material-symbols-outlined text-[16px] text-primary">lock</span>
                    <span class="text-xs font-bold uppercase tracking-wider">Secure Admin Access</span>
                </div>
                <h2 class="text-2xl font-bold text-text-primary mb-xs">Management Portal</h2>
                <p class="font-body-md text-body-md text-text-secondary">Enter your credentials to access the console.</p>
            </div>

            {{-- =====================================================
                 PROPER LARAVEL FORM — POST to web route (not API)
                 Session-based auth, CSRF protected, no AJAX reload.
                 ===================================================== --}}
            <form id="loginForm" method="POST" action="{{ route('admin.login.submit') }}"
                  class="space-y-lg w-full max-w-md mx-auto md:mx-0"
                  onsubmit="handleSubmit(this)">
                @csrf

                {{-- Success status message --}}
                @if (session('status'))
                    <div class="text-xs text-green-600 font-semibold bg-green-50 border border-green-200 px-sm py-2 rounded-xl flex items-center gap-2">
                        <span class="material-symbols-outlined text-[16px]">check_circle</span>
                        <span>{{ session('status') }}</span>
                    </div>
                @endif

                <!-- Email Address -->
                <div class="space-y-sm">
                    <label class="font-label-md text-label-md text-text-primary block font-semibold" for="email">Email Address</label>
                    <div class="relative">
                        <div class="absolute inset-y-0 left-4 flex items-center pointer-events-none">
                            <span class="material-symbols-outlined text-text-muted">mail</span>
                        </div>
                        <input class="w-full pl-14 pr-md py-sm h-12 bg-surface border @error('email') border-red-400 @else border-border @enderror rounded-xl font-body-md text-body-md text-text-primary focus:ring-2 focus:ring-primary focus:border-primary transition-all outline-none"
                            id="email" name="email"
                            placeholder="admin@fooddelivery.com"
                            type="email"
                            value="{{ old('email') }}"
                            required autocomplete="email">
                    </div>
                    @error('email')
                        <p class="text-xs text-red-500 mt-1">{{ $message }}</p>
                    @enderror
                </div>

                <!-- Password -->
                <div class="space-y-sm">
                    <div class="flex justify-between items-center">
                        <label class="font-label-md text-label-md text-text-primary block font-semibold" for="password">Password</label>
                        <a class="text-xs text-primary hover:text-primary-dark transition-colors font-medium" href="#">Forgot Password?</a>
                    </div>
                    <div class="relative flex items-center">
                        <div class="absolute inset-y-0 left-4 flex items-center pointer-events-none">
                            <span class="material-symbols-outlined text-text-muted">key</span>
                        </div>
                        <input class="w-full pl-14 pr-10 py-sm h-12 bg-surface border @error('email') border-red-400 @else border-border @enderror rounded-xl font-body-md text-body-md text-text-primary focus:ring-2 focus:ring-primary focus:border-primary transition-all outline-none"
                            id="password" name="password"
                            placeholder="••••••••"
                            type="password"
                            required autocomplete="current-password">
                        <button type="button" onclick="togglePasswordVisibility()" class="absolute right-3 text-gray-400 hover:text-primary transition-colors flex items-center">
                            <span id="visibilityIcon" class="material-symbols-outlined text-[20px]">visibility</span>
                        </button>
                    </div>
                </div>

                <!-- Remember Me -->
                <div class="flex items-center gap-sm">
                    <input id="remember" name="remember" type="checkbox"
                           class="w-4 h-4 rounded border-border text-primary focus:ring-primary cursor-pointer"
                           {{ old('remember') ? 'checked' : '' }}>
                    <label for="remember" class="text-sm text-text-secondary cursor-pointer select-none">Keep me signed in</label>
                </div>

                <!-- Submit Button -->
                <button type="submit" id="submitBtn"
                        class="w-full h-12 bg-primary hover:bg-primary-dark text-on-primary font-semibold rounded-xl transition-all flex items-center justify-center gap-sm mt-xl shadow-md hover:shadow-lg active:scale-[0.98]">
                    <span id="submitText">Sign In to Console</span>
                    <span id="submitIcon" class="material-symbols-outlined text-[18px]">arrow_forward</span>
                    <!-- Spinner -->
                    <svg id="spinner" class="hidden animate-spin h-5 w-5 text-white" xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24">
                        <circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
                        <path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
                    </svg>
                </button>
            </form>

            <div class="mt-xxl pt-lg border-t border-border flex justify-center md:justify-start gap-lg">
                <a class="text-xs text-text-secondary hover:text-text-primary transition-colors" href="#">Support</a>
                <a class="text-xs text-text-secondary hover:text-text-primary transition-colors" href="#">Terms of Use</a>
            </div>
        </div>
    </div>

    <script>
        function togglePasswordVisibility() {
            const passwordInput = document.getElementById('password');
            const visibilityIcon = document.getElementById('visibilityIcon');
            if (passwordInput.type === 'password') {
                passwordInput.type = 'text';
                visibilityIcon.textContent = 'visibility_off';
            } else {
                passwordInput.type = 'password';
                visibilityIcon.textContent = 'visibility';
            }
        }

        // Show loading state on submit to prevent double-clicks
        function handleSubmit(form) {
            const submitBtn  = document.getElementById('submitBtn');
            const submitText = document.getElementById('submitText');
            const submitIcon = document.getElementById('submitIcon');
            const spinner    = document.getElementById('spinner');

            submitBtn.disabled = true;
            submitBtn.classList.add('opacity-80', 'cursor-not-allowed');
            submitText.textContent = 'Signing in…';
            submitIcon.classList.add('hidden');
            spinner.classList.remove('hidden');

            // Allow the native form submit to proceed (no e.preventDefault)
            return true;
        }
    </script>
</body>
</html>
