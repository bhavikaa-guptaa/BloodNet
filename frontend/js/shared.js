// ============================================================
// BLOODNET — Shared JS (included in every page)
// ============================================================

const API = '/api';
let authToken = localStorage.getItem('token');
let currentUser = JSON.parse(localStorage.getItem('user') || 'null');
let banksCache = [];

// ─── LOGO SVG ────────────────────────────────────────────────
const LOGO_SVG = `<svg class="logo-svg" viewBox="0 0 32 32" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M16 3 C16 3 5 16 5 22 C5 28.1 10 31 16 31 C22 31 27 28.1 27 22 C27 16 16 3 16 3Z" fill="#C0152A"/>
  <path d="M16 10 C16 10 10 18.5 10 22 C10 25.3 12.7 27 16 27" fill="rgba(255,255,255,0.15)"/>
</svg>`;

// ─── SIDEBAR HTML ─────────────────────────────────────────────
function buildSidebar(activePage) {
    const pages = [
        { id: 'dashboard', label: 'Dashboard', icon: '◈', href: 'index.html' },
        { id: 'donors', label: 'Donors', icon: '♥', href: 'donors.html' },
        { id: 'recipients', label: 'Recipients', icon: '⊕', href: 'recipients.html' },
        { id: 'donations', label: 'Donations', icon: '◎', href: 'donations.html' },
        { id: 'requests', label: 'Blood Requests', icon: '⚡', href: 'requests.html' },
        { id: 'inventory', label: 'Inventory', icon: '▦', href: 'inventory.html' },
        { id: 'banks', label: 'Blood Banks', icon: '🏥', href: 'banks.html' },
    ];

    const initials = currentUser ? currentUser.full_name.split(' ').map(n => n[0]).join('').toUpperCase().slice(0, 2) : 'U';
    const name = currentUser ? currentUser.full_name.split(' ')[0] : 'User';
    const role = currentUser ? currentUser.role : '';

    return `
    <aside class="sidebar">
        <div class="sidebar-logo">
            ${LOGO_SVG}
            <span>BloodNet</span>
        </div>
        <nav class="sidebar-nav">
            ${pages.map(p => `
                <a href="${p.href}" class="nav-item ${activePage === p.id ? 'active' : ''}">
                    <span class="nav-icon">${p.icon}</span> ${p.label}
                </a>
            `).join('')}
        </nav>
        <div class="sidebar-footer">
            <div class="user-info">
                <div class="user-avatar">${initials}</div>
                <div>
                    <div class="user-name">${name}</div>
                    <div class="user-role">${role}</div>
                </div>
            </div>
            <button class="btn-logout" onclick="logout()">Sign Out</button>
        </div>
    </aside>`;
}

// ─── AUTH CHECK ───────────────────────────────────────────────
function requireAuth() {
    if (!authToken || !currentUser) {
        window.location.href = 'index.html';
        return false;
    }
    return true;
}

function logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    window.location.href = 'index.html';
}

// ─── API HELPER ───────────────────────────────────────────────
async function api(method, path, body) {
    try {
        const opts = {
            method,
            headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${authToken}` }
        };
        if (body) opts.body = JSON.stringify(body);
        const res = await fetch(`${API}${path}`, opts);
        if (res.status === 401) { logout(); return null; }
        return await res.json();
    } catch (e) {
        showToast('Connection error', 'error');
        return null;
    }
}

// ─── BANKS LOADER ─────────────────────────────────────────────
async function loadBanksIntoSelects() {
    const data = await api('GET', '/bloodbanks');
    if (!data?.success) return;
    banksCache = data.data;
    document.querySelectorAll('.bank-select').forEach(el => {
        el.innerHTML = banksCache.map(b => `<option value="${b.id}">${b.name}</option>`).join('');
    });
}

// ─── MODAL HELPERS ────────────────────────────────────────────
function openModal(id) {
    document.getElementById('modal-overlay').classList.remove('hidden');
    document.getElementById(id).classList.remove('hidden');
    loadBanksIntoSelects();
}
function closeAllModals() {
    document.getElementById('modal-overlay')?.classList.add('hidden');
    document.querySelectorAll('.modal').forEach(m => m.classList.add('hidden'));
}

// ─── TOAST ────────────────────────────────────────────────────
let toastTimer;
function showToast(msg, type = '') {
    const existing = document.getElementById('toast');
    if (existing) existing.remove();
    const t = document.createElement('div');
    t.id = 'toast';
    t.className = `toast ${type}`;
    t.textContent = msg;
    document.body.appendChild(t);
    clearTimeout(toastTimer);
    toastTimer = setTimeout(() => t.remove(), 3000);
}

// ─── UTILS ────────────────────────────────────────────────────
function val(id) { return document.getElementById(id)?.value || ''; }

function fmtDate(d) {
    if (!d) return '—';
    return new Date(d).toLocaleDateString('en-IN', { day: '2-digit', month: 'short', year: 'numeric' });
}

function urgencyBadge(u) {
    return u === 'Critical' ? 'badge-red' : u === 'Urgent' ? 'badge-orange' : 'badge-green';
}
function donBadge(s) {
    const m = { Completed: 'badge-green', Scheduled: 'badge-blue', Cancelled: 'badge-red', Deferred: 'badge-orange' };
    return m[s] || 'badge-gray';
}
function reqBadge(s) {
    const m = { Fulfilled: 'badge-green', Approved: 'badge-blue', Pending: 'badge-orange', Rejected: 'badge-red', Cancelled: 'badge-gray' };
    return m[s] || 'badge-gray';
}
function eligBadge(d) {
    if (!d.is_eligible) return 'badge-gray';
    if (!d.last_donation_date) return 'badge-green';
    const days = Math.floor((new Date() - new Date(d.last_donation_date)) / 86400000);
    return days >= 90 ? 'badge-green' : 'badge-orange';
}
function eligText(d) {
    if (!d.is_eligible) return 'Ineligible';
    if (!d.last_donation_date) return 'Eligible';
    const days = Math.floor((new Date() - new Date(d.last_donation_date)) / 86400000);
    return days >= 90 ? 'Eligible' : 'Cooldown';
}
function stockClass(s) {
    if (s === 'Out of Stock') return 'status-out';
    if (s === 'Critical') return 'status-critical';
    if (s === 'Low') return 'status-low';
    return 'status-adequate';
}
