(function () {
    'use strict';

    let config = { categories: [], prices: [], maxTitleLength: 50, maxMessageLength: 200 };
    let selectedCategory = null;
    let selectedPrice = null;
    let myAds = [];
    let browseAds = [];
    let notificationTimeout = null;
    let resourceName = 'liveInvader-esx';

    // ===== NUI Helper =====
    function nuiCallback(name, data) {
        return fetch('https://' + resourceName + '/' + name, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data || {})
        }).catch(function () {
            // Silently handle - expected outside FiveM NUI environment
        });
    }

    // ===== DOM References =====
    const app = document.getElementById('app');
    const adOverlay = document.getElementById('adOverlay');
    const notifyOverlay = document.getElementById('notifyOverlay');
    const notifyIcon = document.getElementById('notifyIcon');
    const notifyTitle = document.getElementById('notifyTitle');
    const notifyMessage = document.getElementById('notifyMessage');
    const notifyBar = document.getElementById('notifyBar');

    // Form elements
    const categoryGrid = document.getElementById('categoryGrid');
    const priceGrid = document.getElementById('priceGrid');
    const adTitle = document.getElementById('adTitle');
    const adMessage = document.getElementById('adMessage');
    const adPhone = document.getElementById('adPhone');
    const titleCount = document.getElementById('titleCount');
    const messageCount = document.getElementById('messageCount');
    const costSummary = document.getElementById('costSummary');
    const selectedDuration = document.getElementById('selectedDuration');
    const totalCost = document.getElementById('totalCost');
    const submitBtn = document.getElementById('submitBtn');
    const closeBtn = document.getElementById('closeBtn');

    // Tabs
    const tabs = document.querySelectorAll('.tab');
    const adsList = document.getElementById('adsList');
    const myAdsList = document.getElementById('myAdsList');

    // Overlay elements
    const overlayCategory = document.getElementById('overlayCategory');
    const overlayTitle = document.getElementById('overlayTitle');
    const overlayMessage = document.getElementById('overlayMessage');
    const overlayAuthor = document.getElementById('overlayAuthor');
    const overlayPhone = document.getElementById('overlayPhone');

    // ===== NUI Message Handler =====
    window.addEventListener('message', function (event) {
        const data = event.data;

        switch (data.action) {
            case 'open':
                if (data.resourceName) {
                    resourceName = data.resourceName;
                }
                app.classList.remove('hidden');
                resetForm();
                break;

            case 'close':
                app.classList.add('hidden');
                break;

            case 'setConfig':
                config = data.config;
                renderCategories();
                renderPrices();
                updateCharCounts();
                break;

            case 'setMyAds':
                myAds = data.ads || [];
                renderMyAds();
                break;

            case 'showAd':
                showAdOverlay(data.ad);
                break;

            case 'hideAd':
                hideAdOverlay();
                break;

            case 'notify':
                showNotification(data.message, data.type);
                break;
        }
    });

    // ===== Tab Navigation =====
    tabs.forEach(function (tab) {
        tab.addEventListener('click', function () {
            const targetTab = this.getAttribute('data-tab');

            tabs.forEach(function (t) { t.classList.remove('active'); });
            this.classList.add('active');

            document.querySelectorAll('.tab-content').forEach(function (tc) {
                tc.classList.remove('active');
            });
            document.getElementById('tab-' + targetTab).classList.add('active');

            if (targetTab === 'browse') {
                renderBrowseAds();
            }
        });
    });

    // ===== Close Button =====
    closeBtn.addEventListener('click', function () {
        closeMenu();
    });

    // ===== Escape Key =====
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            closeMenu();
        }
    });

    function closeMenu() {
        app.classList.add('hidden');
        nuiCallback('close');
    }

    // ===== Render Categories =====
    function renderCategories() {
        categoryGrid.innerHTML = '';
        config.categories.forEach(function (cat) {
            const item = document.createElement('div');
            item.className = 'category-item';
            item.setAttribute('data-category', cat.name);
            item.innerHTML = '<span class="cat-icon">' + escapeHtml(cat.icon) + '</span>' + escapeHtml(cat.label);
            item.addEventListener('click', function () {
                document.querySelectorAll('.category-item').forEach(function (ci) {
                    ci.classList.remove('selected');
                });
                this.classList.add('selected');
                selectedCategory = cat.name;
            });
            categoryGrid.appendChild(item);
        });
    }

    // ===== Render Prices =====
    function renderPrices() {
        priceGrid.innerHTML = '';
        config.prices.forEach(function (price) {
            const item = document.createElement('div');
            item.className = 'price-item';
            item.setAttribute('data-duration', price.duration);
            item.innerHTML =
                '<span class="price-duration">' + escapeHtml(price.label) + '</span>' +
                '<span class="price-amount">$' + formatNumber(price.price) + '</span>';
            item.addEventListener('click', function () {
                document.querySelectorAll('.price-item').forEach(function (pi) {
                    pi.classList.remove('selected');
                });
                this.classList.add('selected');
                selectedPrice = price;
                costSummary.style.display = 'block';
                selectedDuration.textContent = price.label;
                totalCost.textContent = '$' + formatNumber(price.price);
            });
            priceGrid.appendChild(item);
        });
    }

    // ===== Character Counts =====
    adTitle.addEventListener('input', updateCharCounts);
    adMessage.addEventListener('input', updateCharCounts);

    function updateCharCounts() {
        titleCount.textContent = adTitle.value.length + '/' + config.maxTitleLength;
        messageCount.textContent = adMessage.value.length + '/' + config.maxMessageLength;
    }

    // ===== Submit Ad =====
    submitBtn.addEventListener('click', function () {
        if (!selectedCategory) {
            showNotification('Bitte wähle eine Kategorie.', 'error');
            return;
        }
        if (!adTitle.value.trim()) {
            showNotification('Bitte gib einen Titel ein.', 'error');
            return;
        }
        if (!adMessage.value.trim()) {
            showNotification('Bitte gib eine Nachricht ein.', 'error');
            return;
        }
        if (!selectedPrice) {
            showNotification('Bitte wähle eine Laufzeit.', 'error');
            return;
        }

        nuiCallback('submitAd', {
            category: selectedCategory,
            title: adTitle.value.trim(),
            message: adMessage.value.trim(),
            phoneNumber: adPhone.value.trim(),
            duration: selectedPrice.duration
        });

        resetForm();

        // Refresh my ads after a short delay
        setTimeout(function () {
            nuiCallback('refreshAds');
        }, 1500);
    });

    // ===== Reset Form =====
    function resetForm() {
        adTitle.value = '';
        adMessage.value = '';
        adPhone.value = '';
        selectedCategory = null;
        selectedPrice = null;
        costSummary.style.display = 'none';
        document.querySelectorAll('.category-item').forEach(function (ci) { ci.classList.remove('selected'); });
        document.querySelectorAll('.price-item').forEach(function (pi) { pi.classList.remove('selected'); });
        updateCharCounts();
    }

    // ===== Render Browse Ads =====
    function renderBrowseAds() {
        nuiCallback('refreshAds');
    }

    // ===== Render My Ads =====
    function renderMyAds() {
        myAdsList.innerHTML = '';

        if (myAds.length === 0) {
            myAdsList.innerHTML =
                '<div class="empty-state">' +
                '<span class="empty-icon">📭</span>' +
                '<p>Du hast noch keine Anzeigen aufgegeben.</p>' +
                '</div>';
            return;
        }

        myAds.forEach(function (ad) {
            var isActive = ad.active === 1;
            var expiresDate = new Date(ad.expires_at);
            var timeStr = isActive ? 'Läuft bis ' + formatDate(expiresDate) : 'Abgelaufen';

            var catLabel = ad.category;
            config.categories.forEach(function (c) {
                if (c.name === ad.category) {
                    catLabel = c.icon + ' ' + c.label;
                }
            });

            var item = document.createElement('div');
            item.className = 'ad-item';
            item.style.opacity = isActive ? '1' : '0.5';
            item.innerHTML =
                '<div class="ad-item-header">' +
                    '<span class="ad-item-category">' + escapeHtml(catLabel) + '</span>' +
                    '<span class="ad-item-time">' + escapeHtml(timeStr) + '</span>' +
                '</div>' +
                '<div class="ad-item-title">' + escapeHtml(ad.title) + '</div>' +
                '<div class="ad-item-message">' + escapeHtml(ad.message) + '</div>' +
                '<div class="ad-item-footer">' +
                    '<span class="ad-item-author">Kosten: $' + formatNumber(ad.price) + '</span>' +
                    (isActive ? '<button class="delete-btn" data-id="' + ad.id + '">🗑 Löschen</button>' : '<span style="color:#888">Inaktiv</span>') +
                '</div>';

            myAdsList.appendChild(item);
        });

        // Attach delete handlers
        document.querySelectorAll('.delete-btn').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var adId = this.getAttribute('data-id');
                if (adId) {
                    nuiCallback('deleteAd', { id: parseInt(adId, 10) });
                    setTimeout(function () {
                        nuiCallback('refreshAds');
                    }, 500);
                }
            });
        });
    }

    // ===== Ad Overlay (Left Side Display) =====
    function showAdOverlay(ad) {
        if (!ad) return;

        var catLabel = ad.category;
        config.categories.forEach(function (c) {
            if (c.name === ad.category) {
                catLabel = c.icon + ' ' + c.label;
            }
        });

        overlayCategory.textContent = catLabel;
        overlayTitle.textContent = ad.title;
        overlayMessage.textContent = ad.message;
        overlayAuthor.textContent = '👤 ' + (ad.player_name || 'Anonym');
        overlayPhone.textContent = ad.phone_number ? '📞 ' + ad.phone_number : '';

        adOverlay.classList.remove('hidden');
        requestAnimationFrame(function () {
            adOverlay.classList.add('show');
        });
    }

    function hideAdOverlay() {
        adOverlay.classList.remove('show');
        setTimeout(function () {
            adOverlay.classList.add('hidden');
        }, 500);
    }

    // ===== Custom Centered Notification System =====
    function showNotification(message, type) {
        if (notificationTimeout) {
            clearTimeout(notificationTimeout);
        }

        var icons = {
            success: '✅',
            error: '❌',
            info: '📡',
            warning: '⚠️'
        };
        var titles = {
            success: 'Erfolg',
            error: 'Fehler',
            info: 'LiveInvader',
            warning: 'Achtung'
        };

        var t = type || 'info';
        notifyIcon.textContent = icons[t] || '📡';
        notifyTitle.textContent = titles[t] || 'LiveInvader';
        notifyMessage.textContent = message;
        notifyOverlay.className = 'notify-overlay notify-' + t;
        notifyBar.className = 'notify-timer-bar notify-bar-' + t;

        // Force reflow to restart animation
        void notifyOverlay.offsetHeight;
        void notifyBar.offsetHeight;

        notifyOverlay.classList.add('notify-show');
        notifyBar.style.animation = 'none';
        void notifyBar.offsetHeight;
        notifyBar.style.animation = 'notifyTimer 4s linear forwards';

        notificationTimeout = setTimeout(function () {
            notifyOverlay.classList.remove('notify-show');
            notificationTimeout = setTimeout(function () {
                notifyOverlay.className = 'notify-overlay notify-hidden';
            }, 500);
        }, 4000);
    }

    // ===== Utilities =====
    function escapeHtml(str) {
        if (!str) return '';
        var text = String(str);
        var div = document.createElement('div');
        div.appendChild(document.createTextNode(text));
        return div.innerHTML;
    }

    function formatNumber(num) {
        return Number(num).toLocaleString('de-DE');
    }

    function formatDate(date) {
        if (!(date instanceof Date) || isNaN(date.getTime())) return '-';
        var hours = String(date.getHours()).padStart(2, '0');
        var minutes = String(date.getMinutes()).padStart(2, '0');
        var day = String(date.getDate()).padStart(2, '0');
        var month = String(date.getMonth() + 1).padStart(2, '0');
        return day + '.' + month + '. ' + hours + ':' + minutes + ' Uhr';
    }

})();
