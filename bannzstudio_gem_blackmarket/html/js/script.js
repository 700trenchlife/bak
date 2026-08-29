(function () {
  const resourceName = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'gem_blackmarket';

  function post(endpoint, data) {
    return fetch(`https://${resourceName}/${endpoint}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data || {})
    }).then(r => r.json()).catch(() => ({}));
  }

  // ---------- Icons ----------
  const ICONS = {
    gem: '<path d="M6 3h12l3 5-9 13L3 8Z"/><path d="M3 8h18"/><path d="M9 3 12 8l3-5"/><path d="M8.5 8 12 21l3.5-13"/>',
    tags: '<path d="M20.6 12.9 12 21.5 2.5 12 11 3.5h9.6a2 2 0 0 1 0 5.9"/><circle cx="16" cy="8" r="1.5"/>',
  };

  function svg(name, cls) {
    return `<svg class="${cls || ''}" viewBox="0 0 24 24">${ICONS[name] || ICONS.gem}</svg>`;
  }

  const NAV = [
    { id: 'buy', label: 'Browse Market', icon: 'gem' },
    { id: 'sell', label: 'Sell Items', icon: 'tags' },
  ];

  let playerData = { gems: 0, stock: [], sellBackEnabled: false, sellBackPercent: 60 };
  const qty = {}; // itemId -> qty

  const app = document.getElementById('app');
  const nav = document.getElementById('sidebarNav');
  const host = document.getElementById('panelHost');
  const closeBtn = document.getElementById('closeBtn');
  const gemBalanceEl = document.getElementById('gemBalance');

  function buildNav() {
    nav.innerHTML = '';
    NAV.forEach(item => {
      if (item.id === 'sell' && !playerData.sellBackEnabled) return;
      const btn = document.createElement('button');
      btn.className = 'nav-item';
      btn.dataset.id = item.id;
      btn.innerHTML = svg(item.icon) + `<span>${item.label}</span>`;
      btn.addEventListener('click', () => selectPanel(item.id));
      nav.appendChild(btn);
    });
  }

  function setActive(id) {
    nav.querySelectorAll('.nav-item').forEach(el => {
      el.classList.toggle('active', el.dataset.id === id);
    });
  }

  function selectPanel(id) {
    setActive(id);
    if (id === 'buy') renderBuy();
    if (id === 'sell') renderSell();
  }

  function money(n) { return (Number(n) || 0).toLocaleString(); }

  function panelHeader(icon, title, sub) {
    return `<div class="panel-header">
      <div class="card-icon">${svg(icon)}</div>
      <div><h2>${title}</h2>${sub ? `<p>${sub}</p>` : ''}</div>
    </div>`;
  }

  function toast(msg, type) {
    let el = document.querySelector('.toast');
    if (!el) {
      el = document.createElement('div');
      el.className = 'toast';
      document.body.appendChild(el);
    }
    el.textContent = msg;
    el.className = 'toast show ' + (type || '');
    clearTimeout(el._t);
    el._t = setTimeout(() => el.classList.remove('show'), 3200);
  }

  function updateGemBalance() {
    gemBalanceEl.textContent = money(playerData.gems);
  }

  function getQty(id) {
    if (!qty[id]) qty[id] = 1;
    return qty[id];
  }

  // ---------- Buy panel ----------
  function renderBuy() {
    const items = playerData.stock || [];
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('gem', 'Gem Black Market', '')}
        <div class="shop-grid">
          ${items.map(it => `
            <div class="shop-item" data-id="${it.id}">
              <div class="shop-item-top">
                <div class="item-icon">
                  <img src="nui://ox_inventory/web/images/${it.id}.png" alt="" onerror="this.style.display='none'" />
                </div>
                <div>
                  <div class="name">${it.label}</div>
                  <div class="price">${money(it.price)} / ea</div>
                </div>
              </div>
              <div class="shop-item-row">
                <div class="qty-controls">
                  <button class="qty-dec" data-id="${it.id}">-</button>
                  <span class="qty-val" data-id="${it.id}">${getQty(it.id)}</span>
                  <button class="qty-inc" data-id="${it.id}">+</button>
                </div>
                <button class="btn buy-btn" data-id="${it.id}">Buy</button>
              </div>
            </div>
          `).join('')}
        </div>
      </div>
    `;
    wireQtyControls();
    host.querySelectorAll('.buy-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.dataset.id;
        post('buy', { itemId: id, qty: getQty(id) });
      });
    });
  }

  // ---------- Sell panel ----------
  function renderSell() {
    const items = (playerData.stock || []).filter(it => it.type === 'item');
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('tags', 'Sell Items', `Sell back for ${playerData.sellBackPercent}% of value in gems`)}
        <div class="shop-grid">
          ${items.map(it => `
            <div class="shop-item" data-id="${it.id}">
              <div class="shop-item-top">
                <div class="item-icon">
                  <img src="nui://ox_inventory/web/images/${it.id}.png" alt="" onerror="this.style.display='none'" />
                </div>
                <div>
                  <div class="name">${it.label}</div>
                  <div class="price">${money(Math.floor(it.price * (playerData.sellBackPercent / 100)))} / ea</div>
                </div>
              </div>
              <div class="shop-item-row">
                <div class="qty-controls">
                  <button class="qty-dec" data-id="sell_${it.id}">-</button>
                  <span class="qty-val" data-id="sell_${it.id}">${getQty('sell_' + it.id)}</span>
                  <button class="qty-inc" data-id="sell_${it.id}">+</button>
                </div>
                <button class="btn secondary sell-btn" data-id="${it.id}">Sell</button>
              </div>
            </div>
          `).join('')}
        </div>
      </div>
    `;
    wireQtyControls();
    host.querySelectorAll('.sell-btn').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.dataset.id;
        post('sell', { itemId: id, qty: getQty('sell_' + id) });
      });
    });
  }

  function wireQtyControls() {
    host.querySelectorAll('.qty-dec').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.dataset.id;
        qty[id] = Math.max(1, getQty(id) - 1);
        host.querySelector(`.qty-val[data-id="${id}"]`).textContent = qty[id];
      });
    });
    host.querySelectorAll('.qty-inc').forEach(btn => {
      btn.addEventListener('click', () => {
        const id = btn.dataset.id;
        qty[id] = Math.min(20, getQty(id) + 1);
        host.querySelector(`.qty-val[data-id="${id}"]`).textContent = qty[id];
      });
    });
  }

  // ---------- NUI message handling ----------
  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.action) return;

    if (data.action === 'open') {
      playerData = Object.assign(playerData, data.player || {});
      app.classList.remove('hidden');
      updateGemBalance();
      buildNav();
      selectPanel('buy');
    }

    if (data.action === 'close') {
      app.classList.add('hidden');
    }

    if (data.action === 'actionResult') {
      toast(data.message, data.success ? 'success' : 'error');
      if (data.player) {
        playerData = Object.assign(playerData, data.player);
        updateGemBalance();
        const activeBtn = nav.querySelector('.nav-item.active');
        if (activeBtn) selectPanel(activeBtn.dataset.id);
      }
    }
  });

  closeBtn.addEventListener('click', () => post('close', {}));

  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !app.classList.contains('hidden')) {
      post('close', {});
    }
  });
})();
