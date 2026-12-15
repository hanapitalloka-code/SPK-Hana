// ==========================================================================
// SPK MAUT Cloud VPS - Interaktivitas Frontend
// ==========================================================================

function toggleSidebar() {
  const sidebar = document.getElementById('sidebar');
  if (sidebar) sidebar.classList.toggle('open');
}

function showToast(msg, isError = false) {
  const toast = document.getElementById('toast');
  if (!toast) return;
  toast.textContent = msg;
  toast.style.background = isError ? '#b91c1c' : '#0f172a';
  toast.classList.add('show');
  setTimeout(() => toast.classList.remove('show'), 3200);
}

function openModal(id) {
  const el = document.getElementById(id);
  if (el) el.classList.add('open');
}

function closeModal(id) {
  const el = document.getElementById(id);
  if (el) el.classList.remove('open');
}

function filterTable(inputId, tableId) {
  const query = (document.getElementById(inputId)?.value || '').toLowerCase();
  const rows = document.querySelectorAll(`#${tableId} tbody tr`);
  rows.forEach((row) => {
    const text = row.textContent.toLowerCase();
    row.style.display = text.includes(query) ? '' : 'none';
  });
}

function switchTab(btn, panelId) {
  const parent = btn.closest('.card');
  parent.querySelectorAll('.tab-btn').forEach((b) => b.classList.remove('active'));
  parent.querySelectorAll('.tab-panel').forEach((p) => p.classList.remove('active'));
  btn.classList.add('active');
  const panel = document.getElementById(panelId);
  if (panel) panel.classList.add('active');
}

async function apiRequest(url, method = 'GET', body = null) {
  const options = {
    method,
    headers: { 'Content-Type': 'application/json' },
  };
  if (body !== null) {
    options.body = JSON.stringify(body);
  }
  const resp = await fetch(url, options);
  const data = await resp.json().catch(() => ({}));
  if (!resp.ok) {
    throw new Error(data.detail || 'Terjadi kesalahan pada server.');
  }
  return data;
}

async function jalankanPerhitunganMaut(redirectUrl = null) {
  try {
    const res = await apiRequest('/api/hitung-maut', 'POST');
    showToast(res.message || 'Perhitungan MAUT berhasil diperbarui!');
    setTimeout(() => {
      if (redirectUrl) {
        window.location.href = redirectUrl;
      } else {
        window.location.reload();
      }
    }, 650);
  } catch (err) {
    showToast(err.message, true);
  }
}
