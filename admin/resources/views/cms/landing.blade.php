@extends('layouts.admin')

@section('title', 'FoodDash Admin - Landing Page Editor')

@section('content')
<!-- Page Header -->
<div class="d-flex justify-content-between align-items-end mb-4">
    <div>
        <h2 class="h4 mb-1">Landing Page Editor</h2>
        <p class="text-secondary mb-0">Manage and update the public-facing homepage content.</p>
    </div>
    <div class="d-flex gap-2">
        <button class="btn btn-outline-danger d-flex align-items-center gap-2" onclick="previewLivePage()" style="border-radius: 8px;">
            <span class="material-symbols-outlined text-lg">visibility</span>
            Preview Live Page
        </button>
    </div>
</div>

<!-- Tabs -->
<div class="d-flex border-bottom mb-4 overflow-x-auto">
    <button class="btn border-0 py-2.5 px-4 font-weight-bold text-danger border-bottom border-2 border-danger tab-btn" id="btn-hero" onclick="switchCmsTab('hero')">Hero Section</button>
    <button class="btn border-0 py-2.5 px-4 font-weight-bold text-secondary tab-btn" id="btn-why" onclick="switchCmsTab('why')">Why Choose Us</button>
    <button class="btn border-0 py-2.5 px-4 font-weight-bold text-secondary tab-btn" id="btn-cuisines" onclick="switchCmsTab('cuisines')">Cuisine Categories</button>
    <button class="btn border-0 py-2.5 px-4 font-weight-bold text-secondary tab-btn" id="btn-footer" onclick="switchCmsTab('footer')">Footer Links</button>
</div>

<!-- Split workspace -->
<div class="row g-4 items-start">
    <!-- Left Form Panel -->
    <div class="col-12 col-lg-5">
        <div class="card p-4 shadow-sm border" style="border-radius: 12px; background-color: #FFFFFF;">
            <!-- HERO FORM -->
            <div id="form-hero" class="cms-form-panel">
                <form id="heroForm" onsubmit="saveSection(event, 'hero')">
                    <h5 class="font-weight-bold mb-4 pb-2 border-bottom text-dark">Hero Section Variables</h5>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Heading (H1)</label>
                        <input type="text" class="form-control" id="heroTitle" required onkeyup="updateLivePreview()" style="border-radius: 8px;">
                    </div>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Subtitle</label>
                        <textarea class="form-control" id="heroSubtitle" rows="3" required onkeyup="updateLivePreview()" style="border-radius: 8px;"></textarea>
                    </div>
                    <div class="mb-3">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">CTA Button Text</label>
                        <input type="text" class="form-control" id="heroCtaText" required onkeyup="updateLivePreview()" style="border-radius: 8px;">
                    </div>
                    <div class="mb-4">
                        <label class="form-label font-weight-bold text-secondary" style="font-size: 13px;">Hero Image</label>
                        <div class="border-2 border-dashed p-4 rounded text-center cursor-pointer position-relative hover-bg-light" style="border-radius: 8px; border-color: var(--border);">
                            <span class="material-symbols-outlined text-muted" style="font-size: 32px;">cloud_upload</span>
                            <p class="mb-1 text-dark font-weight-bold" style="font-size: 13px;">Click or drag file to upload</p>
                            <input type="file" class="opacity-0 position-absolute top-0 start-0 w-100 h-100 cursor-pointer" id="heroImageFile" onchange="uploadImage('hero')">
                            <input type="hidden" id="heroImageUrl">
                            <div class="mt-3 d-flex justify-content-center">
                                <img id="heroImagePreview" src="" class="rounded border d-none" style="width: 120px; height: 70px; object-fit: cover;">
                            </div>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-danger w-100 py-2.5 font-weight-bold" style="background-color: var(--primary); border-radius: 8px;">Save Hero Changes</button>
                </form>
            </div>

            <!-- WHY CHOOSE US FORM -->
            <div id="form-why" class="cms-form-panel d-none">
                <form id="whyChooseUsForm" onsubmit="saveSection(event, 'why_choose_us')">
                    <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                        <h5 class="font-weight-bold text-dark mb-0">Why Choose Us</h5>
                        <button type="button" class="btn btn-outline-danger btn-sm px-3" onclick="addFeatureRow()" style="border-radius: 8px;">+ Add Feature</button>
                    </div>
                    <div id="featuresContainer" class="d-flex flex-column gap-3 mb-4">
                        <!-- Rows injected dynamically -->
                    </div>
                    <button type="submit" class="btn btn-danger w-100 py-2.5 font-weight-bold" style="background-color: var(--primary); border-radius: 8px;">Save Features</button>
                </form>
            </div>

            <!-- CUISINES FORM -->
            <div id="form-cuisines" class="cms-form-panel d-none">
                <form id="cuisineForm" onsubmit="saveSection(event, 'cuisine_categories')">
                    <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                        <h5 class="font-weight-bold text-dark mb-0">Cuisines List</h5>
                        <button type="button" class="btn btn-outline-danger btn-sm px-3" onclick="addCuisineRow()" style="border-radius: 8px;">+ Add Category</button>
                    </div>
                    <div id="cuisinesContainer" class="d-flex flex-column gap-3 mb-4">
                        <!-- Rows injected dynamically -->
                    </div>
                    <button type="submit" class="btn btn-danger w-100 py-2.5 font-weight-bold" style="background-color: var(--primary); border-radius: 8px;">Save Cuisines</button>
                </form>
            </div>

            <!-- FOOTER LINKS FORM -->
            <div id="form-footer" class="cms-form-panel d-none">
                <form id="footerForm" onsubmit="saveSection(event, 'footer_links')">
                    <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                        <h5 class="font-weight-bold text-dark mb-0">Footer Columns</h5>
                        <button type="button" class="btn btn-outline-danger btn-sm px-3" onclick="addFooterColumn()" style="border-radius: 8px;">+ Add Column</button>
                    </div>
                    <div id="footerColumnsContainer" class="d-flex flex-column gap-3 mb-4">
                        <!-- Rows injected dynamically -->
                    </div>
                    <button type="submit" class="btn btn-danger w-100 py-2.5 font-weight-bold" style="background-color: var(--primary); border-radius: 8px;">Save Footer Links</button>
                </form>
            </div>
        </div>
    </div>

    <!-- Right Live Preview Panel -->
    <div class="col-12 col-lg-7">
        <div class="card shadow-sm border overflow-hidden" style="border-radius: 12px; background-color: #F8F9FA; height: 680px;">
            <div class="bg-white border-bottom px-3 py-2 d-flex align-items-center justify-content-between">
                <div class="d-flex gap-1.5 align-items-center">
                    <div class="rounded-circle" style="width: 8px; height: 8px; background-color: #D32F2F;"></div>
                    <div class="rounded-circle" style="width: 8px; height: 8px; background-color: #F5A623;"></div>
                    <div class="rounded-circle" style="width: 8px; height: 8px; background-color: #2E7D32;"></div>
                </div>
                <div class="bg-light rounded text-center px-3 py-1 font-monospace text-muted" style="font-size: 11px; width: 60%;">
                    https://fooddash.com/home
                </div>
                <span class="material-symbols-outlined text-muted" style="font-size: 18px;">desktop_windows</span>
            </div>

            <!-- Preview Content Frame -->
            <div class="p-4 overflow-y-auto flex-grow-1" id="previewFrame" style="height: calc(100% - 40px);">
                <!-- Simulated Customer Header -->
                <div class="d-flex justify-content-between align-items-center mb-4">
                    <div class="d-flex align-items-center gap-2 text-danger font-weight-bold">
                        <span class="material-symbols-outlined">restaurant</span>
                        <span>FoodDash</span>
                    </div>
                    <div class="d-flex gap-3 text-secondary font-weight-medium" style="font-size: 12px;">
                        <span>Home</span>
                        <span>Menu</span>
                        <span>Offers</span>
                    </div>
                </div>

                <!-- Live Preview Hero Card -->
                <div class="card p-4 border-0 shadow-sm" style="border-radius: 16px; background-color: #FFFFFF;">
                    <div class="row align-items-center g-3">
                        <div class="col-md-7">
                            <span class="badge bg-danger-subtle text-danger mb-2 font-weight-bold">#1 Food Delivery</span>
                            <h3 class="h3 font-weight-black text-dark mb-2" id="previewHeroHeading" style="line-height: 1.2;">Delicious Food, Delivered Fast.</h3>
                            <p class="text-secondary mb-3" id="previewHeroSub" style="font-size: 13px;">Order from your favorite local restaurants and get it delivered in under 30 minutes.</p>
                            <button class="btn btn-danger font-weight-bold" id="previewHeroCta" style="background-color: var(--primary); border-radius: 8px; font-size: 13px;">Order Now</button>
                        </div>
                        <div class="col-md-5">
                            <img id="previewHeroImage" src="https://lh3.googleusercontent.com/aida-public/AB6AXuBR8UnTw6RBCL-DUYLsRm1b8ERh54Q7QZkuceLhMldTZa-qsFz39XzDesS07bDLkYpvFSi0NFqQH0EJ4wS8A5h23iM9RS4F4nCz6DAmvhw7WBxdt9kUgvMjajKzbM-LiaYRBZAqT_RJerAlLdpH1IwmWelDGwAas9A7wRXu5zhkddTHZTckvG_yB0WpbvCJsC1yDzIQLNL2pegughmb1OXTfOYs67fFtS-bzHw3dnYrmbK7qRMwl8lbUw" class="img-fluid rounded shadow-sm w-100" style="height: 160px; object-fit: cover; border-radius: 12px;">
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@section('extra-js')
<script>
    let currentLandingData = {};

    function switchCmsTab(tab) {
        document.querySelectorAll('.tab-btn').forEach(btn => {
            btn.className = 'btn border-0 py-2.5 px-4 font-weight-bold text-secondary tab-btn';
            btn.style.borderBottom = '';
        });
        const activeBtn = document.getElementById('btn-' + tab);
        activeBtn.className = 'btn border-0 py-2.5 px-4 font-weight-bold text-danger border-bottom border-2 border-danger tab-btn';

        document.querySelectorAll('.cms-form-panel').forEach(p => p.classList.add('d-none'));
        document.getElementById('form-' + tab).classList.remove('d-none');
    }

    function previewLivePage() {
        alert('Launching public landing page mockup.');
    }

    function uploadImage(section) {
        const fileInput = document.getElementById('heroImageFile');
        if (!fileInput.files.length) return;

        const formData = new FormData();
        formData.append('image', fileInput.files[0]);

        fetch('/api/cms/landing/hero-image', {
            method: 'POST',
            body: formData
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                document.getElementById('heroImageUrl').value = res.url;
                const preview = document.getElementById('heroImagePreview');
                preview.src = res.url;
                preview.classList.remove('d-none');
                updateLivePreview();
            }
        });
    }

    function updateLivePreview() {
        const h = document.getElementById('heroTitle').value || 'Delicious Food, Delivered Fast.';
        const s = document.getElementById('heroSubtitle').value || 'Order from your favorite local restaurants and get it delivered in under 30 minutes.';
        const c = document.getElementById('heroCtaText').value || 'Order Now';
        const img = document.getElementById('heroImageUrl').value || 'https://lh3.googleusercontent.com/aida-public/AB6AXuBR8UnTw6RBCL-DUYLsRm1b8ERh54Q7QZkuceLhMldTZa-qsFz39XzDesS07bDLkYpvFSi0NFqQH0EJ4wS8A5h23iM9RS4F4nCz6DAmvhw7WBxdt9kUgvMjajKzbM-LiaYRBZAqT_RJerAlLdpH1IwmWelDGwAas9A7wRXu5zhkddTHZTckvG_yB0WpbvCJsC1yDzIQLNL2pegughmb1OXTfOYs67fFtS-bzHw3dnYrmbK7qRMwl8lbUw';

        document.getElementById('previewHeroHeading').textContent = h;
        document.getElementById('previewHeroSub').textContent = s;
        document.getElementById('previewHeroCta').textContent = c;
        document.getElementById('previewHeroImage').src = img;
    }

    function addFeatureRow(feature = {icon: 'speed', title: '', description: ''}) {
        const container = document.getElementById('featuresContainer');
        const row = document.createElement('div');
        row.className = 'card p-3 border position-relative';
        row.style.borderRadius = '8px';
        row.innerHTML = `
            <button type="button" class="btn-close position-absolute top-0 end-0 m-2" onclick="this.parentElement.remove()"></button>
            <div class="row g-2">
                <div class="col-3">
                    <label class="form-label" style="font-size:11px;">Icon</label>
                    <input type="text" class="form-control form-control-sm icon-input" value="${feature.icon}">
                </div>
                <div class="col-9">
                    <label class="form-label" style="font-size:11px;">Title</label>
                    <input type="text" class="form-control form-control-sm title-input" value="${feature.title}">
                </div>
                <div class="col-12">
                    <label class="form-label" style="font-size:11px;">Description</label>
                    <input type="text" class="form-control form-control-sm desc-input" value="${feature.description}">
                </div>
            </div>
        `;
        container.appendChild(row);
    }

    function addCuisineRow(cuisine = {name: '', image_url: ''}) {
        const container = document.getElementById('cuisinesContainer');
        const row = document.createElement('div');
        row.className = 'card p-3 border position-relative';
        row.style.borderRadius = '8px';
        row.innerHTML = `
            <button type="button" class="btn-close position-absolute top-0 end-0 m-2" onclick="this.parentElement.remove()"></button>
            <div class="row g-2">
                <div class="col-4">
                    <label class="form-label" style="font-size:11px;">Name</label>
                    <input type="text" class="form-control form-control-sm cuisine-name" value="${cuisine.name}">
                </div>
                <div class="col-8">
                    <label class="form-label" style="font-size:11px;">Image Path</label>
                    <input type="text" class="form-control form-control-sm cuisine-image" value="${cuisine.image_url}">
                </div>
            </div>
        `;
        container.appendChild(row);
    }

    function addFooterColumn(column = {column_title: '', links: []}) {
        const container = document.getElementById('footerColumnsContainer');
        const div = document.createElement('div');
        div.className = 'card p-3 border position-relative';
        div.style.borderRadius = '8px';
        
        let linkRows = '';
        (column.links || []).forEach(link => {
            linkRows += `
                <div class="d-flex gap-2 mb-2 align-items-center link-row">
                    <input type="text" class="form-control form-control-sm link-label" placeholder="Label" value="${link.label}">
                    <input type="text" class="form-control form-control-sm link-url" placeholder="URL" value="${link.url}">
                    <button type="button" class="btn btn-outline-danger btn-sm" onclick="this.parentElement.remove()">X</button>
                </div>
            `;
        });

        div.innerHTML = `
            <button type="button" class="btn-close position-absolute top-0 end-0 m-2" onclick="this.parentElement.remove()"></button>
            <div class="mb-3">
                <label class="form-label font-weight-bold" style="font-size:11px;">Column Title</label>
                <input type="text" class="form-control form-control-sm column-title-input" value="${column.column_title}">
            </div>
            <div class="links-rows-wrapper">${linkRows}</div>
            <button type="button" class="btn btn-outline-secondary btn-sm w-100 mt-2" onclick="addLinkToColumn(this)">+ Add Link</button>
        `;
        container.appendChild(div);
    }

    function addLinkToColumn(btn) {
        const wrapper = btn.previousElementSibling;
        const div = document.createElement('div');
        div.className = 'd-flex gap-2 mb-2 align-items-center link-row';
        div.innerHTML = `
            <input type="text" class="form-control form-control-sm link-label" placeholder="Label" value="">
            <input type="text" class="form-control form-control-sm link-url" placeholder="URL" value="">
            <button type="button" class="btn btn-outline-danger btn-sm" onclick="this.parentElement.remove()">X</button>
        `;
        wrapper.appendChild(div);
    }

    function loadLandingData() {
        fetch('/api/cms/landing')
            .then(res => res.json())
            .then(res => {
                if (res.status === 'success') {
                    currentLandingData = res.data;

                    if (currentLandingData.hero) {
                        document.getElementById('heroTitle').value = currentLandingData.hero.title || '';
                        document.getElementById('heroSubtitle').value = currentLandingData.hero.subtitle || '';
                        document.getElementById('heroCtaText').value = currentLandingData.hero.cta_text || '';
                        document.getElementById('heroImageUrl').value = currentLandingData.hero.image_url || '';
                        if (currentLandingData.hero.image_url) {
                            const prev = document.getElementById('heroImagePreview');
                            prev.src = currentLandingData.hero.image_url;
                            prev.classList.remove('d-none');
                        }
                        updateLivePreview();
                    }

                    const featuresContainer = document.getElementById('featuresContainer');
                    featuresContainer.innerHTML = '';
                    if (Array.isArray(currentLandingData.why_choose_us)) {
                        currentLandingData.why_choose_us.forEach(feat => addFeatureRow(feat));
                    }

                    const cuisinesContainer = document.getElementById('cuisinesContainer');
                    cuisinesContainer.innerHTML = '';
                    if (Array.isArray(currentLandingData.cuisine_categories)) {
                        currentLandingData.cuisine_categories.forEach(cuis => addCuisineRow(cuis));
                    }

                    const footerContainer = document.getElementById('footerColumnsContainer');
                    footerContainer.innerHTML = '';
                    if (Array.isArray(currentLandingData.footer_links)) {
                        currentLandingData.footer_links.forEach(col => addFooterColumn(col));
                    }
                }
            });
    }

    function saveSection(event, section) {
        event.preventDefault();
        let payload = {};

        if (section === 'hero') {
            payload = {
                title: document.getElementById('heroTitle').value,
                subtitle: document.getElementById('heroSubtitle').value,
                cta_text: document.getElementById('heroCtaText').value,
                image_url: document.getElementById('heroImageUrl').value
            };
        } else if (section === 'why_choose_us') {
            const container = document.getElementById('featuresContainer');
            payload = [];
            Array.from(container.children).forEach(row => {
                const icon = row.querySelector('.icon-input').value;
                const title = row.querySelector('.title-input').value;
                const description = row.querySelector('.desc-input').value;
                payload.push({ icon, title, description });
            });
        } else if (section === 'cuisine_categories') {
            const container = document.getElementById('cuisinesContainer');
            payload = [];
            Array.from(container.children).forEach(col => {
                const name = col.querySelector('.cuisine-name').value;
                const image_url = col.querySelector('.cuisine-image').value;
                payload.push({ name, image_url });
            });
        } else if (section === 'footer_links') {
            const container = document.getElementById('footerColumnsContainer');
            payload = [];
            Array.from(container.children).forEach(col => {
                const column_title = col.querySelector('.column-title-input').value;
                const links = [];
                Array.from(col.querySelectorAll('.link-row')).forEach(row => {
                    const label = row.querySelector('.link-label').value;
                    const url = row.querySelector('.link-url').value;
                    links.push({ label, url });
                });
                payload.push({ column_title, links });
            });
        }

        fetch(`/api/cms/landing/${section}`, {
            method: 'PUT',
            headers: {
                'Content-Type': 'application/json',
                'X-CSRF-TOKEN': '{{ csrf_token() }}'
            },
            body: JSON.stringify({ content: payload })
        })
        .then(res => res.json())
        .then(res => {
            if (res.status === 'success') {
                alert(`${section.toUpperCase()} updated successfully!`);
                loadLandingData();
            }
        });
    }

    loadLandingData();
</script>
@endsection
