<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8"/>
    <meta content="width=device-width, initial-scale=1.0" name="viewport"/>
    <title>@yield('title', 'COZY Admin')</title>
    <!-- Bootstrap 5 CSS CDN -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-QWTKZyjpPEjISv5WaRU9OFeRpok6YctnYmDr5pNlyT2bRjXh0JMhjY6hW+ALEwIH" crossorigin="anonymous">
    <!-- Google Material Symbols -->
    <link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:wght,FILL@100..700,0..1&display=swap" rel="stylesheet"/>
    <!-- Inter Font -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@100..900&display=swap" rel="stylesheet"/>
    
    <script>
        (function() {
            var savedTheme = localStorage.getItem('theme');
            if (savedTheme === 'dark' || (!savedTheme && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
                document.documentElement.setAttribute('data-theme', 'dark');
            }
        })();
    </script>

    <style>
        :root {
            --primary: #E23744;
            --primary-dark: #C81E2A;
            --secondary: #FC8019;
            --success: #2E7D32;
            --warning: #F5A623;
            --error: #D32F2F;
            --background: #F8F8F8;
            --surface: #FFFFFF;
            --border: #E5E5E5;
            --text-primary: #1C1C1C;
            --text-secondary: #6E6E6E;
            --text-muted: #9E9E9E;
            --shadow-color: rgba(0, 0, 0, 0.05);
        }

        [data-theme="dark"] {
            --background: #121212;
            --surface: #1E1E1E;
            --border: #2D2D2D;
            --text-primary: #F5F5F5;
            --text-secondary: #A0A0A0;
            --text-muted: #6C6C6C;
            --shadow-color: rgba(0, 0, 0, 0.3);
        }

        body {
            font-family: 'Inter', sans-serif;
            background-color: var(--background);
            color: var(--text-primary);
            overflow-x: hidden;
        }

        /* Sidebar Navigation */
        .sidebar {
            width: 240px;
            background-color: var(--surface);
            border-right: 1px solid var(--border);
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            z-index: 100;
            padding-top: 20px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .sidebar-logo {
            padding: 0 20px 20px 20px;
            border-bottom: 1px solid var(--border);
        }

        .sidebar-logo .logo-box {
            width: 36px;
            height: 36px;
            background-color: #FEECEE;
            color: var(--primary);
            border-radius: 8px;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .sidebar-menu {
            flex-grow: 1;
            overflow-y: auto;
            padding: 12px 8px;
        }

        .menu-link {
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding: 10px 16px;
            color: var(--text-secondary);
            text-decoration: none;
            font-weight: 600;
            font-size: 13.5px;
            border-radius: 8px;
            margin-bottom: 4px;
            transition: all 0.2s ease-in-out;
        }

        .menu-link:hover {
            background-color: var(--surface);
            color: var(--text-primary);
        }

        /* Active styling with light red background tint and primary red text */
        .menu-link.active, 
        .menu-link:not(.collapsed)[data-bs-toggle="collapse"] {
            background-color: rgba(226, 55, 68, 0.08) !important;
            color: var(--primary) !important;
        }

        /* Sub-item specific active style */
        .submenu .menu-link {
            font-size: 13px;
            font-weight: 500;
            padding: 8px 16px 8px 28px;
            position: relative;
        }
        .submenu .menu-link::before {
            content: '•';
            position: absolute;
            left: 14px;
            color: var(--text-muted);
            font-size: 14px;
            transition: color 0.2s;
        }
        .submenu .menu-link:hover::before,
        .submenu .menu-link.active::before {
            color: var(--primary);
        }
        .submenu .menu-link.active {
            background-color: rgba(226, 55, 68, 0.08) !important;
            color: var(--primary) !important;
            font-weight: 700;
        }

        .dropdown-arrow {
            font-size: 18px;
            transition: transform 0.2s ease;
        }

        /* Rotate chevron icon on expand */
        .menu-link[aria-expanded="true"] .dropdown-arrow,
        .menu-link:not(.collapsed) .dropdown-arrow {
            transform: rotate(180deg);
        }

        /* Sidebar Footer / Mini Profile Card */
        .sidebar-footer {
            border-top: 1px solid var(--border);
            padding: 14px 16px;
            background-color: var(--surface);
        }

        /* Main Content Wrapper */
        .main-content {
            margin-left: 240px;
            min-height: 100vh;
        }

        /* Top Header */
        .header {
            height: 70px;
            background-color: var(--surface);
            border-bottom: 1px solid var(--border);
            padding: 0 24px;
            position: sticky;
            top: 0;
            z-index: 90;
        }

        .search-bar {
            background-color: var(--background);
            border-radius: 50px;
            padding: 8px 16px;
            border: 1px solid var(--border);
            width: 320px;
        }

        .search-bar input {
            border: none;
            background: transparent;
            outline: none;
            width: 100%;
            font-size: 14px;
            color: var(--text-primary);
        }

        /* Material symbol alignments */
        .material-symbols-outlined {
            font-variation-settings: 'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 24;
            vertical-align: middle;
        }
        .material-symbols-outlined.fill {
            font-variation-settings: 'FILL' 1;
        }

        /* Shared Dashboard UI Components */
        .kpi-card {
            background-color: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 16px;
            box-shadow: 0 2px 4px var(--shadow-color);
            transition: transform 0.2s, box-shadow 0.2s;
            position: relative;
            overflow: hidden;
        }

        /* Global Theme Component Overrides */
        .card {
            background-color: var(--surface) !important;
            border-color: var(--border) !important;
            color: var(--text-primary) !important;
            box-shadow: 0 4px 6px var(--shadow-color) !important;
        }
        .card-header, .card-footer {
            background-color: var(--surface) !important;
            border-color: var(--border) !important;
            color: var(--text-primary) !important;
        }
        .table {
            color: var(--text-primary) !important;
        }
        .table th {
            background-color: var(--background) !important;
            color: var(--text-secondary) !important;
            border-color: var(--border) !important;
        }
        .table td {
            background-color: var(--surface) !important;
            color: var(--text-primary) !important;
            border-color: var(--border) !important;
        }
        .table-light {
            background-color: var(--background) !important;
            color: var(--text-primary) !important;
        }
        .form-control, .form-select {
            background-color: var(--background) !important;
            border-color: var(--border) !important;
            color: var(--text-primary) !important;
        }
        .form-control:focus, .form-select:focus {
            background-color: var(--background) !important;
            color: var(--text-primary) !important;
            border-color: var(--primary) !important;
            box-shadow: 0 0 0 0.25rem rgba(226, 55, 68, 0.25) !important;
        }
        .form-control::placeholder {
            color: var(--text-muted) !important;
        }
        .modal-content, .modal-header, .modal-footer {
            background-color: var(--surface) !important;
            border-color: var(--border) !important;
            color: var(--text-primary) !important;
        }
        .dropdown-menu {
            background-color: var(--surface) !important;
            border-color: var(--border) !important;
            color: var(--text-primary) !important;
            box-shadow: 0 8px 16px var(--shadow-color) !important;
        }
        .dropdown-item {
            color: var(--text-primary) !important;
        }
        .dropdown-item:hover {
            background-color: var(--background) !important;
            color: var(--primary) !important;
        }
        .text-dark {
            color: var(--text-primary) !important;
        }
        .text-secondary {
            color: var(--text-secondary) !important;
        }
        .bg-light {
            background-color: var(--background) !important;
        }
        .table-responsive {
            border-color: var(--border) !important;
        }
        .badge.bg-success-subtle {
            background-color: rgba(46, 125, 50, 0.15) !important;
            color: #4caf50 !important;
        }
        .badge.bg-warning-subtle {
            background-color: rgba(252, 128, 25, 0.15) !important;
            color: #ff9800 !important;
        }
        .badge.bg-danger-subtle {
            background-color: rgba(226, 55, 68, 0.15) !important;
            color: #f44336 !important;
        }
        .badge.bg-primary-subtle {
            background-color: rgba(13, 110, 253, 0.15) !important;
            color: #0d6efd !important;
        }
        .kpi-card::after {
            content: '';
            position: absolute;
            top: 0;
            left: 0;
            width: 4px;
            height: 100%;
            background-color: transparent;
            transition: background-color 0.2s;
        }

        .kpi-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 4px 12px rgba(0,0,0,0.05);
        }

        .kpi-card.hover-primary:hover::after {
            background-color: var(--primary);
        }

        .kpi-card.hover-secondary:hover::after {
            background-color: var(--secondary);
        }

        .kpi-card.hover-success:hover::after {
            background-color: var(--success);
        }

        .kpi-card.hover-warning:hover::after {
            background-color: var(--warning);
        }

        .icon-circle {
            width: 40px;
            height: 40px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        /* Custom Scrollbar */
        ::-webkit-scrollbar {
            width: 6px;
            height: 6px;
        }
        ::-webkit-scrollbar-track {
            background: transparent;
        }
        ::-webkit-scrollbar-thumb {
            background: #E5E5E5;
            border-radius: 4px;
        }
        ::-webkit-scrollbar-thumb:hover {
            background: var(--primary);
        }
    </style>
    @yield('extra-css')
</head>
<body>

    <!-- Sidebar Navigation -->
    <aside class="sidebar">
        <!-- Brand Header -->
        <div class="sidebar-logo d-flex align-items-center gap-3">
            <div class="logo-box">
                <span class="material-symbols-outlined fill">fastfood</span>
            </div>
            <div>
                <h1 class="h6 mb-0 font-weight-bold text-danger" style="font-size: 15px;">COZY Admin</h1>
                <small class="text-muted" style="font-size: 11px;">Management Portal</small>
            </div>
        </div>

        <!-- Menu Section -->
        <div class="sidebar-menu">
            <!-- Dashboard (Single Item) -->
            <a href="{{ url('/dashboard') }}" class="menu-link {{ request()->is('dashboard') || request()->is('/') ? 'active' : '' }}">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">dashboard</span>
                    Dashboard
                </span>
            </a>
            
            <!-- User Management (Expandable) -->
            @php $isUserActive = request()->is('users/*'); @endphp
            <a class="menu-link collapsed" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#userManagementMenu" role="button" aria-expanded="{{ $isUserActive ? 'true' : 'false' }}" aria-controls="userManagementMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">group</span>
                    User Management
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isUserActive ? 'show' : '' }}" id="userManagementMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/users/customers') }}" class="menu-link {{ request()->is('users/customers') ? 'active' : '' }}">
                        Customers
                    </a>
                    <a href="{{ url('/users/restaurants') }}" class="menu-link {{ request()->is('users/restaurants') ? 'active' : '' }}">
                        Restaurants
                    </a>
                    <a href="{{ url('/users/delivery-partners') }}" class="menu-link {{ request()->is('users/delivery-partners') ? 'active' : '' }}">
                        Delivery Partners
                    </a>
                    <a href="{{ url('/users/roles') }}" class="menu-link {{ request()->is('users/roles') ? 'active' : '' }}">
                        Admin Roles
                    </a>
                </div>
            </div>

            <!-- Centralized Document Verification -->
            @php $isVerificationActive = request()->is('verification*'); @endphp
            <a href="{{ url('/verification') }}" class="menu-link {{ $isVerificationActive ? 'active' : '' }}">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">verified</span>
                    Document Verification
                </span>
            </a>

            <!-- Restaurant Approval (Expandable) -->
            @php $isApprovalActive = request()->is('approval/*'); @endphp
            <a class="menu-link {{ $isApprovalActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#restaurantApprovalMenu" role="button" aria-expanded="{{ $isApprovalActive ? 'true' : 'false' }}" aria-controls="restaurantApprovalMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">rule</span>
                    Restaurant Approval
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isApprovalActive ? 'show' : '' }}" id="restaurantApprovalMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/approval/queue') }}" class="menu-link {{ request()->is('approval/queue') ? 'active' : '' }}">
                        Approval Queue
                    </a>
                    <a href="{{ url('/approval/kyc/1') }}" class="menu-link {{ request()->is('approval/kyc/*') ? 'active' : '' }}">
                        KYC Verification
                    </a>
                    <a href="{{ url('/approval/status/1') }}" class="menu-link {{ request()->is('approval/status/*') ? 'active' : '' }}">
                        Suspend/Activate
                    </a>
                </div>
            </div>

            <!-- Delivery Partner Management (Expandable) -->
            @php $isDeliveryActive = request()->is('delivery/*'); @endphp
            <a class="menu-link {{ $isDeliveryActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#deliveryPartnerMenu" role="button" aria-expanded="{{ $isDeliveryActive ? 'true' : 'false' }}" aria-controls="deliveryPartnerMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">electric_moped</span>
                    Delivery Partner Mgmt
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isDeliveryActive ? 'show' : '' }}" id="deliveryPartnerMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/delivery/queue') }}" class="menu-link {{ request()->is('delivery/queue') || request()->is('delivery/kyc/*') ? 'active' : '' }}">
                        KYC Queue
                    </a>
                    <a href="{{ url('/delivery/vehicles') }}" class="menu-link {{ request()->is('delivery/vehicles') ? 'active' : '' }}">
                        Vehicle Verification
                    </a>
                    <a href="{{ url('/delivery/earnings') }}" class="menu-link {{ request()->is('delivery/earnings') ? 'active' : '' }}">
                        Earnings Management
                    </a>
                </div>
            </div>

            <!-- Orders (Expandable) -->
            @php $isOrdersActive = request()->is('orders/*'); @endphp
            <a class="menu-link {{ $isOrdersActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#ordersMenu" role="button" aria-expanded="{{ $isOrdersActive ? 'true' : 'false' }}" aria-controls="ordersMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">receipt_long</span>
                    Orders
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isOrdersActive ? 'show' : '' }}" id="ordersMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/orders/overall') }}" class="menu-link {{ request()->is('orders/overall') ? 'active' : '' }}">
                        Overall Orders
                    </a>
                    <a href="{{ url('/orders/tracking') }}" class="menu-link {{ request()->is('orders/tracking') ? 'active' : '' }}">
                        Live Tracking
                    </a>
                    <a href="{{ url('/orders/refunds') }}" class="menu-link {{ request()->is('orders/refunds') ? 'active' : '' }}">
                        Refunds
                    </a>
                    <a href="{{ url('/orders/cancellations') }}" class="menu-link {{ request()->is('orders/cancellations') ? 'active' : '' }}">
                        Cancellations
                    </a>
                    <a href="{{ url('/orders/complaints') }}" class="menu-link {{ request()->is('orders/complaints') ? 'active' : '' }}">
                        Complaints
                    </a>
                </div>
            </div>

            <!-- Finance (Expandable) -->
            @php $isFinanceActive = request()->is('finance/*'); @endphp
            <a class="menu-link {{ $isFinanceActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#financeMenu" role="button" aria-expanded="{{ $isFinanceActive ? 'true' : 'false' }}" aria-controls="financeMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">payments</span>
                    Finance
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isFinanceActive ? 'show' : '' }}" id="financeMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/finance/commissions') }}" class="menu-link {{ request()->is('finance/commissions') ? 'active' : '' }}">
                        Commission Settings
                    </a>
                    <a href="{{ url('/finance/payouts') }}" class="menu-link {{ request()->is('finance/payouts') ? 'active' : '' }}">
                        Payouts
                    </a>
                    <a href="{{ url('/finance/taxes') }}" class="menu-link {{ request()->is('finance/taxes') ? 'active' : '' }}">
                        Taxes
                    </a>
                    <a href="{{ url('/finance/reports') }}" class="menu-link {{ request()->is('finance/reports') ? 'active' : '' }}">
                        Reports
                    </a>
                </div>
            </div>

            <!-- Promotions (Expandable) -->
            @php $isPromotionsActive = request()->is('promotions/*'); @endphp
            <a class="menu-link {{ $isPromotionsActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#promotionsMenu" role="button" aria-expanded="{{ $isPromotionsActive ? 'true' : 'false' }}" aria-controls="promotionsMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">campaign</span>
                    Promotions
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isPromotionsActive ? 'show' : '' }}" id="promotionsMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/promotions/coupons') }}" class="menu-link {{ request()->is('promotions/coupons') ? 'active' : '' }}">
                        Coupons
                    </a>
                    <a href="{{ url('/promotions/referrals') }}" class="menu-link {{ request()->is('promotions/referrals') ? 'active' : '' }}">
                        Referral Campaigns
                    </a>
                    <a href="{{ url('/promotions/featured') }}" class="menu-link {{ request()->is('promotions/featured') ? 'active' : '' }}">
                        Featured Restaurants
                    </a>
                </div>
            </div>

            <!-- Analytics (Expandable) -->
            @php $isAnalyticsActive = request()->is('analytics/*'); @endphp
            <a class="menu-link {{ $isAnalyticsActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#analyticsMenu" role="button" aria-expanded="{{ $isAnalyticsActive ? 'true' : 'false' }}" aria-controls="analyticsMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">analytics</span>
                    Analytics
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isAnalyticsActive ? 'show' : '' }}" id="analyticsMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/analytics/revenue') }}" class="menu-link {{ request()->is('analytics/revenue') ? 'active' : '' }}">
                        Revenue Reports
                    </a>
                    <a href="{{ url('/analytics/user-growth') }}" class="menu-link {{ request()->is('analytics/user-growth') ? 'active' : '' }}">
                        User Growth
                    </a>
                    <a href="{{ url('/analytics/restaurants') }}" class="menu-link {{ request()->is('analytics/restaurants') ? 'active' : '' }}">
                        Restaurant Performance
                    </a>
                    <a href="{{ url('/analytics/delivery') }}" class="menu-link {{ request()->is('analytics/delivery') ? 'active' : '' }}">
                        Delivery Performance
                    </a>
                </div>
            </div>

            <!-- CMS & Settings (Expandable) -->
            @php $isCmsActive = request()->is('cms/*') || request()->is('apk-management*'); @endphp
            <a class="menu-link {{ $isCmsActive ? '' : 'collapsed' }}" data-bs-toggle="collapse" href="javascript:void(0)" data-bs-target="#cmsMenu" role="button" aria-expanded="{{ $isCmsActive ? 'true' : 'false' }}" aria-controls="cmsMenu">
                <span class="d-flex align-items-center gap-2">
                    <span class="material-symbols-outlined">settings</span>
                    CMS & Settings
                </span>
                <span class="material-symbols-outlined dropdown-arrow">expand_more</span>
            </a>
            <div class="collapse {{ $isCmsActive ? 'show' : '' }}" id="cmsMenu">
                <div class="submenu d-flex flex-column gap-1" style="padding-left: 20px;">
                    <a href="{{ url('/cms/landing') }}" class="menu-link {{ request()->is('cms/landing') ? 'active' : '' }}">
                        Landing Page Content
                    </a>
                    <a href="{{ url('/cms/banners') }}" class="menu-link {{ request()->is('cms/banners') ? 'active' : '' }}">
                        Banners & Offers
                    </a>
                    <a href="{{ url('/cms/notifications') }}" class="menu-link {{ request()->is('cms/notifications') ? 'active' : '' }}">
                        Push Notifications
                    </a>
                    <a href="{{ url('/apk-management') }}" class="menu-link {{ request()->is('apk-management') ? 'active' : '' }}">
                        APK Release Mgmt
                    </a>
                </div>
            </div>
        </div>

        <!-- Sidebar Footer Profile Card -->
        <div class="sidebar-footer">
            <div class="d-flex align-items-center justify-content-between p-2 rounded border" style="background-color: var(--surface);">
                <a href="{{ url('/profile') }}" class="d-flex align-items-center gap-2" style="text-decoration: none; color: inherit;">
                    <div class="rounded-circle bg-danger text-white d-flex align-items-center justify-content-center font-weight-bold" style="width: 36px; height: 36px; font-size: 14px;">
                        A
                    </div>
                    <div style="line-height: 1.2;">
                        <p class="mb-0 font-weight-bold text-dark" style="font-size: 13px;">Admin Profile</p>
                        <small class="text-muted" style="font-size: 11px;">Super Admin</small>
                    </div>
                </a>
                <a href="javascript:void(0)" onclick="logoutAdmin()" class="text-secondary hover-text-danger d-flex align-items-center" title="Logout" style="text-decoration: none;">
                    <span class="material-symbols-outlined" style="font-size: 20px;">logout</span>
                </a>
            </div>
        </div>
    </aside>

    <!-- Main Content Area -->
    <div class="main-content">
        <!-- Top Navbar -->
        <header class="header d-flex align-items-center justify-content-between">
            <div class="search-bar d-flex align-items-center gap-2">
                <span class="material-symbols-outlined text-muted">search</span>
                <input type="text" placeholder="Search orders, restaurants, users..."/>
            </div>

            <div class="d-flex align-items-center gap-4">
                <button class="btn btn-link text-secondary p-0" id="themeToggleBtn" title="Toggle Theme" style="text-decoration: none; display: flex; align-items: center; justify-content: center;">
                    <span class="material-symbols-outlined" id="themeToggleIcon" style="font-size: 22px;">dark_mode</span>
                </button>
                <button class="btn btn-link text-secondary position-relative p-0" style="text-decoration: none;">
                    <span class="material-symbols-outlined">notifications</span>
                    <span class="position-absolute top-0 start-100 translate-middle p-1 bg-danger border border-light rounded-circle"></span>
                </button>
                
                <a href="{{ url('/profile') }}" class="d-flex align-items-center gap-3 border-start ps-3" style="cursor: pointer; text-decoration: none; color: inherit;">
                    <div class="text-end d-none d-md-block">
                        <p class="mb-0 text-sm font-weight-bold" style="font-size: 14px;">Admin Profile</p>
                        <small class="text-muted" style="font-size: 12px;">Super Admin</small>
                    </div>
                    <div class="rounded-circle bg-danger text-white d-flex align-items-center justify-content-center font-weight-bold" style="width: 40px; height: 40px; justify-content: center; align-items: center; display: flex;">
                        A
                    </div>
                </a>
            </div>
        </header>

        <!-- Main Body Content -->
        <main class="p-4">
            @yield('content')
        </main>
    </div>

    <!-- Bootstrap 5 JS Bundle (includes Popper) -->
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js" integrity="sha384-YvpcrYf0tY3lHB60NNkmXc5s9fDVZLESaAA55NDzOxhy9GkcIdslK1eN7N6jIeHz" crossorigin="anonymous"></script>

    <!-- Chart.js JS Library -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    
    <script>
        document.addEventListener("DOMContentLoaded", function() {
            // Restore scroll position
            var sidebarMenu = document.querySelector('.sidebar-menu');
            if (sidebarMenu) {
                var savedScrollTop = sessionStorage.getItem('sidebar-scroll-top');
                if (savedScrollTop !== null) {
                    sidebarMenu.scrollTop = parseInt(savedScrollTop, 10);
                }
                sidebarMenu.addEventListener('scroll', function() {
                    sessionStorage.setItem('sidebar-scroll-top', sidebarMenu.scrollTop);
                });
            }

            // Theme toggle setup
            var themeToggleBtn = document.getElementById('themeToggleBtn');
            var themeToggleIcon = document.getElementById('themeToggleIcon');
            
            function setTheme(theme) {
                if (theme === 'dark') {
                    document.documentElement.setAttribute('data-theme', 'dark');
                    localStorage.setItem('theme', 'dark');
                    if (themeToggleIcon) themeToggleIcon.textContent = 'light_mode';
                } else {
                    document.documentElement.removeAttribute('data-theme');
                    localStorage.setItem('theme', 'light');
                    if (themeToggleIcon) themeToggleIcon.textContent = 'dark_mode';
                }
            }

            var savedTheme = localStorage.getItem('theme');
            if (savedTheme === 'dark' || (!savedTheme && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
                setTheme('dark');
            } else {
                setTheme('light');
            }

            if (themeToggleBtn) {
                themeToggleBtn.addEventListener('click', function() {
                    var currentTheme = localStorage.getItem('theme') || 'light';
                    setTheme(currentTheme === 'dark' ? 'light' : 'dark');
                });
            }

            // Proper session-based logout via form POST
            window.logoutAdmin = function() {
                if (confirm('Are you sure you want to log out?')) {
                    const form = document.createElement('form');
                    form.method = 'POST';
                    form.action = '{{ route("admin.logout") }}';

                    const csrfInput = document.createElement('input');
                    csrfInput.type  = 'hidden';
                    csrfInput.name  = '_token';
                    csrfInput.value = '{{ csrf_token() }}';
                    form.appendChild(csrfInput);

                    document.body.appendChild(form);
                    form.submit();
                }
            };
        });
    </script>
    @yield('extra-js')
</body>
</html>
