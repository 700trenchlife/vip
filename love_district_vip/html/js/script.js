(function () {
  const resourceName = (typeof GetParentResourceName === 'function') ? GetParentResourceName() : 'love_district_vip';

  function post(endpoint, data) {
    return fetch(`https://${resourceName}/${endpoint}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json; charset=UTF-8' },
      body: JSON.stringify(data || {})
    }).then(r => r.json()).catch(() => ({}));
  }

  // ---------- Icons ----------
  const ICONS = {
    shirt: '<path d="M16 3.13a4 4 0 0 1 0 7.75"/><path d="M9.5 3.13a4 4 0 0 0 0 7.75"/><path d="m3 8 3-3 4.5 2L15 5l3 3-3 3v10H8V11z"/>',
    building: '<rect x="4" y="2" width="16" height="20" rx="1"/><path d="M9 22v-4h6v4"/><path d="M9 6h1M14 6h1M9 10h1M14 10h1M9 14h1M14 14h1"/>',
    wallet: '<path d="M21 12V7H5a2 2 0 0 1 0-4h14v4"/><path d="M3 5v14a2 2 0 0 0 2 2h16v-5"/><path d="M18 12a2 2 0 0 0 0 4h4v-4z"/>',
    mask: '<circle cx="12" cy="12" r="9"/><path d="M8 10.5c1 -1 3 -1 4 0"/><path d="M12 10.5c1 -1 3 -1 4 0"/><path d="M9 15c1.2 1 4.8 1 6 0"/>',
    calendar: '<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/><path d="m9 16 2 2 4-4"/>',
    cart: '<circle cx="9" cy="21" r="1"/><circle cx="19" cy="21" r="1"/><path d="M2.05 3H4l2.7 12.4a2 2 0 0 0 2 1.6h8.6a2 2 0 0 0 2-1.6L21 8H6"/>',
    car: '<path d="M5 17h-2v-6l2-5h10l4 5v6h-2"/><circle cx="7.5" cy="17.5" r="1.8"/><circle cx="16.5" cy="17.5" r="1.8"/><path d="M5 12h14"/>',
    hash: '<line x1="5" y1="9" x2="19" y2="9"/><line x1="5" y1="15" x2="19" y2="15"/><line x1="10" y1="4" x2="7" y2="20"/><line x1="17" y1="4" x2="14" y2="20"/>',
    cloud: '<path d="M17.5 19a4.5 4.5 0 0 0 0-9 6 6 0 0 0-11.6 1.7A4 4 0 0 0 6.5 19Z"/>',
    clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 3"/>',
    home: '<path d="M3 11.5 12 4l9 7.5"/><path d="M5 10v9a1 1 0 0 0 1 1h4v-6h4v6h4a1 1 0 0 0 1-1v-9"/>',
    package: '<path d="M21 8 12 3 3 8v8l9 5 9-5Z"/><path d="M3 8l9 5 9-5"/><path d="M12 13v8"/>',
    trophy: '<path d="M8 21h8M12 17v4"/><path d="M7 4h10v5a5 5 0 0 1-10 0Z"/><path d="M7 5H4a3 3 0 0 0 3 5"/><path d="M17 5h3a3 3 0 0 1-3 5"/>',
    ticket: '<path d="M3 8a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v2a2 2 0 0 0 0 4v2a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-2a2 2 0 0 0 0-4Z"/><path d="M9 6v12" stroke-dasharray="2 2"/>',
    message: '<path d="M21 15a2 2 0 0 1-2 2H8l-5 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>',
    crown: '<path d="m3 9 4 2 5-6 5 6 4-2-2 10H5Z"/><path d="M5 19h14"/>'
  };

  function svg(name, cls) {
    return `<svg class="${cls || ''}" viewBox="0 0 24 24">${ICONS[name] || ICONS.crown}</svg>`;
  }

  // ---------- Menu structure ----------
  const ITEMS = [
    { id: 'outfit',      label: 'Change Outfit',    icon: 'shirt',    home: true, action: 'changeOutfit' },
    { id: 'lounge',      label: 'VIP Lounge',       icon: 'building', home: true, action: 'vipLounge' },
    { id: 'moneywash',   label: 'Money Wash',       icon: 'wallet',   home: true, panel: 'moneywash' },
    { id: 'blackmarket', label: 'Black Market',     icon: 'mask',     home: true, panel: 'blackmarket' },
    { id: 'daily',       label: 'Daily Rewards',    icon: 'calendar', home: true, panel: 'daily' },
    { id: 'vipshop',     label: 'VIP Shop',         icon: 'cart',     home: true, panel: 'vipshop' },
    { id: 'vehicle',     label: 'Vehicle Actions',  icon: 'car',      panel: 'vehicle' },
    { id: 'plate',       label: 'Plate Customizer', icon: 'hash',     panel: 'plate' },
    { id: 'weather',     label: 'Weather Control',  icon: 'cloud',    panel: 'weather' },
    { id: 'time',        label: 'Time Control',     icon: 'clock',    panel: 'time' },
    { id: 'homepoint',   label: 'Home Point',       icon: 'home',     panel: 'homepoint' },
    { id: 'stash',       label: 'VIP Stash',        icon: 'package',  panel: 'stash', divider: true, action: 'vipStash' },
    { id: 'leaderboard', label: 'VIP Leaderboard',  icon: 'trophy',   panel: 'leaderboard' },
    { id: 'raffle',      label: 'Weekly Raffle',    icon: 'ticket',   panel: 'raffle' },
    { id: 'chat',        label: 'VIP Chat',         icon: 'message',  panel: 'chat' }
  ];

  let playerData = {};
  const app = document.getElementById('app');
  const nav = document.getElementById('sidebarNav');
  const host = document.getElementById('panelHost');
  const closeBtn = document.getElementById('closeBtn');

  function buildNav() {
    nav.innerHTML = '';
    ITEMS.forEach(item => {
      if (item.divider) {
        const d = document.createElement('div');
        d.className = 'nav-divider';
        nav.appendChild(d);
      }
      const btn = document.createElement('button');
      btn.className = 'nav-item';
      btn.dataset.id = item.id;
      btn.innerHTML = svg(item.icon) + `<span>${item.label}</span>`;
      btn.addEventListener('click', () => selectItem(item));
      nav.appendChild(btn);
    });
  }

  function setActive(id) {
    nav.querySelectorAll('.nav-item').forEach(el => {
      el.classList.toggle('active', el.dataset.id === id);
    });
  }

  function selectItem(item) {
    setActive(item.id);
    if (item.action) {
      post(item.action, {});
      if (item.action === 'changeOutfit' || item.action === 'vipLounge' || item.action === 'vipStash') {
        return; // client closes the menu for these
      }
    }
    if (item.panel) renderPanel(item.panel);
  }

  function money(n) { return '$' + (Number(n) || 0).toLocaleString(); }

  function panelHeader(icon, title, sub) {
    return `<div class="panel-header">
      <div class="card-icon">${svg(icon)}</div>
      <div><h2>${title}</h2><p>${sub}</p></div>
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

  // ---------- Home ----------
  function renderHome() {
    setActive(null);
    const cards = ITEMS.filter(i => i.home).map(item => `
      <div class="card" data-id="${item.id}">
        <div class="card-icon">${svg(item.icon)}</div>
        <div class="card-label">${item.label}</div>
      </div>
    `).join('');

    host.innerHTML = `
      <div class="home-hero">
        <img src="img/logo.png" class="hero-logo" />
        <h1>VIP MENU</h1>
        <p>Exclusive perks &amp; rewards</p>
        <div class="stat-row">
          <div class="stat-pill">Cash <b>${money(playerData.money)}</b></div>
          <div class="stat-pill">Bank <b>${money(playerData.bank)}</b></div>
          <div class="stat-pill">Black Money <b>${money(playerData.blackMoney)}</b></div>
        </div>
      </div>
      <div class="card-grid">${cards}</div>
    `;

    host.querySelectorAll('.card').forEach(card => {
      card.addEventListener('click', () => {
        const item = ITEMS.find(i => i.id === card.dataset.id);
        if (item) selectItem(item);
      });
    });
  }

  // ---------- Panels ----------
  function renderPanel(id) {
    if (id === 'moneywash') return renderMoneyWash();
    if (id === 'blackmarket') return renderShop('blackmarket');
    if (id === 'daily') return renderDaily();
    if (id === 'vipshop') return renderShop('vipshop');
    if (id === 'vehicle') return renderVehicle();
    if (id === 'plate') return renderPlate();
    if (id === 'weather') return renderWeather();
    if (id === 'time') return renderTime();
    if (id === 'homepoint') return renderHomePoint();
    if (id === 'leaderboard') return renderLeaderboard();
    if (id === 'raffle') return renderRaffle();
    if (id === 'chat') return renderChat();
  }

  function renderMoneyWash() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('wallet', 'Money Wash', 'Convert dirty money into clean cash')}
        <div class="field">
          <label>Amount to wash</label>
          <input type="number" id="washAmount" placeholder="e.g. 5000" min="0" />
        </div>
        <button class="btn" id="washBtn">${svg('wallet')} Wash Money</button>
      </div>
    `;
    document.getElementById('washBtn').addEventListener('click', () => {
      const amount = document.getElementById('washAmount').value;
      post('moneyWash', { amount });
    });
  }

  function renderShop(kind) {
    const items = kind === 'blackmarket' ? (playerData.blackMarket || []) : (playerData.vipShop || []);
    const title = kind === 'blackmarket' ? 'Black Market' : 'VIP Shop';
    const sub = kind === 'blackmarket' ? 'Paid for with black money' : 'Exclusive items, paid from bank';
    const icon = kind === 'blackmarket' ? 'mask' : 'cart';
    const endpoint = kind === 'blackmarket' ? 'blackMarketBuy' : 'vipShopBuy';

    host.innerHTML = `
      <div class="panel">
        ${panelHeader(icon, title, sub)}
        <div class="shop-grid">
          ${items.map(it => `
            <div class="shop-item">
              <div>
                <div class="name">${it.label}</div>
                <div class="price">${money(it.price)}</div>
              </div>
              <button class="btn secondary buy-btn" data-id="${it.id}">Buy</button>
            </div>
          `).join('')}
        </div>
      </div>
    `;
    host.querySelectorAll('.buy-btn').forEach(btn => {
      btn.addEventListener('click', () => post(endpoint, { itemId: btn.dataset.id }));
    });
  }

  function renderDaily() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('calendar', 'Daily Rewards', 'Claim your free VIP bonus every 24 hours')}
        <button class="btn" id="claimBtn">${svg('calendar')} Claim Reward</button>
      </div>
    `;
    document.getElementById('claimBtn').addEventListener('click', () => post('dailyReward', {}));
  }

  function renderVehicle() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('car', 'Vehicle Actions', 'Manage the vehicle you are currently in')}
        <div class="btn-row">
          <button class="btn secondary" data-type="repair">Repair</button>
          <button class="btn secondary" data-type="clean">Clean</button>
          <button class="btn secondary" data-type="flip">Flip Upright</button>
          <button class="btn secondary" data-type="lock">Lock / Unlock</button>
        </div>
      </div>
    `;
    host.querySelectorAll('[data-type]').forEach(btn => {
      btn.addEventListener('click', () => post('vehicleAction', { type: btn.dataset.type }));
    });
  }

  function renderPlate() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('hash', 'Plate Customizer', 'Set a custom plate on your current vehicle')}
        <div class="field">
          <label>New plate (2-8 characters)</label>
          <input type="text" id="plateInput" maxlength="8" placeholder="e.g. VIP 001" />
        </div>
        <button class="btn" id="plateBtn">${svg('hash')} Apply Plate</button>
      </div>
    `;
    document.getElementById('plateBtn').addEventListener('click', () => {
      post('plateCustomizer', { plate: document.getElementById('plateInput').value });
    });
  }

  function renderWeather() {
    const options = playerData.weatherOptions || ['CLEAR', 'RAIN', 'THUNDER', 'FOGGY'];
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('cloud', 'Weather Control', 'Change the world weather')}
        <div class="field">
          <label>Weather type</label>
          <select id="weatherSelect">
            ${options.map(w => `<option value="${w}">${w}</option>`).join('')}
          </select>
        </div>
        <button class="btn" id="weatherBtn">${svg('cloud')} Apply Weather</button>
      </div>
    `;
    document.getElementById('weatherBtn').addEventListener('click', () => {
      post('weatherControl', { weather: document.getElementById('weatherSelect').value });
    });
  }

  function renderTime() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('clock', 'Time Control', 'Set the world time of day')}
        <div class="field">
          <label>Hour: <span id="hourLabel">12</span>:00</label>
          <input type="range" id="hourSlider" min="0" max="23" value="12" />
        </div>
        <button class="btn" id="timeBtn">${svg('clock')} Apply Time</button>
      </div>
    `;
    const slider = document.getElementById('hourSlider');
    slider.addEventListener('input', () => document.getElementById('hourLabel').textContent = slider.value);
    document.getElementById('timeBtn').addEventListener('click', () => {
      post('timeControl', { hour: slider.value });
    });
  }

  function renderHomePoint() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('home', 'Home Point', 'Set or teleport to your personal home point')}
        <div class="btn-row">
          <button class="btn" id="setHomeBtn">${svg('home')} Set Here</button>
          <button class="btn secondary" id="goHomeBtn">Teleport Home</button>
        </div>
      </div>
    `;
    document.getElementById('setHomeBtn').addEventListener('click', () => post('homePoint', { mode: 'set' }));
    document.getElementById('goHomeBtn').addEventListener('click', () => post('homePoint', { mode: 'go' }));
  }

  function renderLeaderboard() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('trophy', 'VIP Leaderboard', 'Top VIP members this season')}
        <div class="list-panel" id="lbList"><p style="color:var(--text-dim);font-size:13px;">Loading...</p></div>
      </div>
    `;
    post('getLeaderboard', {});
  }

  function renderRaffle() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('ticket', 'Weekly Raffle', 'Buy tickets for a chance to win the weekly prize (50 gems each)')}
        <div id="raffleInfo" style="color:var(--text-dim);font-size:13px;margin-bottom:14px;">Loading...</div>
        <button class="btn" id="raffleBtn">${svg('ticket')} Buy Ticket (50 gems)</button>
      </div>
    `;
    document.getElementById('raffleBtn').addEventListener('click', () => post('raffleBuyTicket', {}));
    post('getRaffleStatus', {});
  }

  function renderChat() {
    host.innerHTML = `
      <div class="panel">
        ${panelHeader('message', 'VIP Chat', 'Private chat channel for VIP members only - or type /vc in chat anytime')}
        <div class="chat-box" id="chatBox"></div>
        <div class="chat-input-row">
          <input type="text" id="chatInput" maxlength="150" placeholder="Message VIP members..." />
          <button class="btn" id="chatSendBtn">Send</button>
        </div>
      </div>
    `;
    const send = () => {
      const input = document.getElementById('chatInput');
      const msg = input.value.trim();
      if (!msg) return;
      const box = document.getElementById('chatBox');
      box.innerHTML += `<div><b style="color:var(--accent)">You:</b> ${msg}</div>`;
      box.scrollTop = box.scrollHeight;
      post('vipChat', { message: msg });
      input.value = '';
    };
    document.getElementById('chatSendBtn').addEventListener('click', send);
    document.getElementById('chatInput').addEventListener('keydown', e => { if (e.key === 'Enter') send(); });
  }

  // ---------- NUI message handling ----------
  window.addEventListener('message', (event) => {
    const data = event.data;
    if (!data || !data.action) return;

    if (data.action === 'open') {
      playerData = data.player || {};
      app.classList.remove('hidden');
      buildNav();
      renderHome();
    }

    if (data.action === 'close') {
      app.classList.add('hidden');
    }

    if (data.action === 'actionResult') {
      toast(data.message, data.success ? 'success' : 'error');
    }

    if (data.action === 'leaderboardData') {
      const list = data.list || [];
      const el = document.getElementById('lbList');
      if (!el) return;
      el.innerHTML = list.length ? list.map((row, i) => `
        <div class="list-row">
          <div class="list-row-left"><span class="rank">${i + 1}</span>${row.name}</div>
          <span style="color:var(--text-dim)">${row.points} pts</span>
        </div>
      `).join('') : '<p style="color:var(--text-dim);font-size:13px;">No entries yet.</p>';
    }

    if (data.action === 'raffleStatus') {
      const el = document.getElementById('raffleInfo');
      if (!el || !data.status) return;
      el.textContent = `You own ${data.status.tickets}/${data.status.maxTickets} tickets - ${data.status.ticketCostGems} gems per ticket.`;
    }
  });

  closeBtn.addEventListener('click', () => post('close', {}));

  document.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && !app.classList.contains('hidden')) {
      post('close', {});
    }
  });
})();
