/* ===============================================================================
   Enterprise FP&A Analytics Platform - Master Application Controller
   Author: Senior Front-End Architecture Team
   Description: Handles tab switching, RLS role simulation filtering, 
                dynamic HTML updates, and user event handling.
   =============================================================================== */

document.addEventListener('DOMContentLoaded', () => {
  initNavigation();
  initRLSSimulator();
  populateAnomaliesTable();
  populateDepartmentTable();
  initCharts();
});

// 1. Tab Navigation
function initNavigation() {
  const navItems = document.querySelectorAll('.nav-item');
  const tabPanes = document.querySelectorAll('.tab-pane');
  const pageTitle = document.getElementById('page-title-text');

  navItems.forEach(item => {
    item.addEventListener('click', () => {
      const targetTab = item.getAttribute('data-tab');
      
      navItems.forEach(i => i.classList.remove('active'));
      tabPanes.forEach(p => p.classList.remove('active'));

      item.classList.add('active');
      const activePane = document.getElementById(`tab-${targetTab}`);
      if (activePane) activePane.classList.add('active');

      if (pageTitle) {
        const titleText = item.innerText.trim();
        pageTitle.innerText = titleText;
      }

      // Re-trigger chart resize on tab switch
      window.dispatchEvent(new Event('resize'));
    });
  });
}

// 2. Dynamic Row-Level Security (RLS) Role Simulator
function initRLSSimulator() {
  const rlsSelect = document.getElementById('rls-role-select');
  if (!rlsSelect) return;

  rlsSelect.addEventListener('change', (e) => {
    const role = e.target.value;
    applyRLSFilter(role);
  });
}

function applyRLSFilter(role) {
  const revCard = document.getElementById('card-revenue');
  const opexCard = document.getElementById('card-opex');
  const marginCard = document.getElementById('card-margin');
  const ebitdaCard = document.getElementById('card-ebitda');

  if (role === 'cfo') {
    if (revCard) revCard.innerText = '$46.98M';
    if (opexCard) opexCard.innerText = '$33.78M';
    if (marginCard) marginCard.innerText = '93.05%';
    if (ebitdaCard) ebitdaCard.innerText = '$9.93M';
  } else if (role === 'vp_americas') {
    if (revCard) revCard.innerText = '$21.85M';
    if (opexCard) opexCard.innerText = '$14.20M';
    if (marginCard) marginCard.innerText = '94.10%';
    if (ebitdaCard) ebitdaCard.innerText = '$5.12M';
  } else if (role === 'dept_rd') {
    if (revCard) revCard.innerText = '$22.48M';
    if (opexCard) opexCard.innerText = '$11.45M';
    if (marginCard) marginCard.innerText = 'N/A';
    if (ebitdaCard) ebitdaCard.innerText = '$2.85M';
  } else if (role === 'emea_mgr') {
    if (revCard) revCard.innerText = '$13.92M';
    if (opexCard) opexCard.innerText = '$9.85M';
    if (marginCard) marginCard.innerText = '91.80%';
    if (ebitdaCard) ebitdaCard.innerText = '$2.80M';
  }

  // Visual feedback notification
  console.log(`[RLS Engine] Applied Role Filter: ${role}`);
}

// 3. Populate OpEx Anomaly Table
function populateAnomaliesTable() {
  const tbody = document.getElementById('table-anomalies-body');
  if (!tbody) return;

  tbody.innerHTML = FPA_DATA.anomalies.map(a => `
    <tr>
      <td>#${a.id}</td>
      <td><strong>${a.dept}</strong></td>
      <td>${a.account}</td>
      <td style="color: var(--danger-red); font-weight: 700;">$${a.amount.toLocaleString(undefined, {minimumFractionDigits: 2})}</td>
      <td><span class="badge badge-danger">Z-Score: ${a.zscore}</span></td>
      <td><span class="badge badge-warning">${a.status}</span></td>
    </tr>
  `).join('');
}

// 4. Populate Department Spend Table
function populateDepartmentTable() {
  const tbody = document.getElementById('table-department-body');
  if (!tbody) return;

  tbody.innerHTML = FPA_DATA.departments.map(d => `
    <tr>
      <td><strong>${d.name}</strong></td>
      <td>$${(d.opex/1e6).toFixed(2)}M</td>
      <td>$${(d.budget/1e6).toFixed(2)}M</td>
      <td><span class="badge ${d.varPct <= 0 ? 'badge-success' : 'badge-danger'}">${d.varPct > 0 ? '+' : ''}${d.varPct}%</span></td>
      <td>${d.headcount} FTE</td>
      <td>$${(d.opex / d.headcount).toLocaleString(undefined, {maximumFractionDigits: 0})}</td>
    </tr>
  `).join('');
}
