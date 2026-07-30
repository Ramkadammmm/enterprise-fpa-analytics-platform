/* ===============================================================================
   Enterprise FP&A Analytics Platform - Chart & Visualization Controller
   Author: Senior Front-End Data & Analytics Architect
   Description: Chart.js configurations for Fortune 500 executive visual suite.
   =============================================================================== */

let chartInstances = {};

function initCharts() {
  Chart.defaults.color = '#94a3b8';
  Chart.defaults.font.family = "'Inter', sans-serif";
  Chart.defaults.plugins.tooltip.backgroundColor = 'rgba(15, 23, 42, 0.95)';
  Chart.defaults.plugins.tooltip.borderColor = 'rgba(59, 130, 246, 0.3)';
  Chart.defaults.plugins.tooltip.borderWidth = 1;
  Chart.defaults.plugins.tooltip.padding = 12;

  renderExecutiveChart();
  renderWaterfallChart();
  renderForecastChart();
  renderDepartmentChart();
  renderOpExChart();
  renderWorkingCapitalChart();
  renderBUChart();
}

// 1. Executive Revenue & Budget Trend
function renderExecutiveChart() {
  const ctx = document.getElementById('chart-executive');
  if (!ctx) return;
  
  if (chartInstances['executive']) chartInstances['executive'].destroy();

  chartInstances['executive'] = new Chart(ctx, {
    type: 'line',
    data: {
      labels: FPA_DATA.monthlyTrends.map(d => d.month),
      datasets: [
        {
          label: 'Actual Revenue ($)',
          data: FPA_DATA.monthlyTrends.map(d => d.revenue),
          borderColor: '#38bdf8',
          backgroundColor: 'rgba(56, 189, 248, 0.15)',
          fill: true,
          tension: 0.35,
          borderWidth: 3
        },
        {
          label: 'Target Budget ($)',
          data: FPA_DATA.monthlyTrends.map(d => d.budget),
          borderColor: '#6366f1',
          borderDash: [5, 5],
          borderWidth: 2,
          pointRadius: 0
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      scales: {
        y: {
          grid: { color: 'rgba(255, 255, 255, 0.05)' },
          ticks: { callback: val => '$' + (val/1e6).toFixed(1) + 'M' }
        },
        x: { grid: { display: false } }
      }
    }
  });
}

// 2. Budget vs Actual Waterfall Variance
function renderWaterfallChart() {
  const ctx = document.getElementById('chart-waterfall');
  if (!ctx) return;
  
  if (chartInstances['waterfall']) chartInstances['waterfall'].destroy();

  chartInstances['waterfall'] = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: ['Target Budget', 'Sales Gain', 'R&D Savings', 'Marketing Spike', 'IT Savings', 'Actual OpEx'],
      datasets: [{
        label: 'Variance Flow ($)',
        data: [35190000, -350000, -350000, +220000, -150000, 33785000],
        backgroundColor: [
          '#6366f1', '#10b981', '#10b981', '#ef4444', '#10b981', '#3b82f6'
        ],
        borderRadius: 8
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      scales: {
        y: {
          grid: { color: 'rgba(255, 255, 255, 0.05)' },
          ticks: { callback: val => '$' + (val/1e6).toFixed(1) + 'M' }
        }
      }
    }
  });
}

// 3. Forecast & Rolling 12M Projections
function renderForecastChart() {
  const ctx = document.getElementById('chart-forecast');
  if (!ctx) return;

  if (chartInstances['forecast']) chartInstances['forecast'].destroy();

  chartInstances['forecast'] = new Chart(ctx, {
    type: 'line',
    data: {
      labels: FPA_DATA.forecastProjections.map(d => d.month),
      datasets: [
        {
          label: 'AI Prophet Forecast ($)',
          data: FPA_DATA.forecastProjections.map(d => d.prophetForecast),
          borderColor: '#a855f7',
          backgroundColor: 'rgba(168, 85, 247, 0.2)',
          fill: true,
          tension: 0.3
        },
        {
          label: 'Baseline Target ($)',
          data: FPA_DATA.forecastProjections.map(d => d.baseline),
          borderColor: '#38bdf8',
          borderDash: [4, 4]
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      scales: {
        y: { ticks: { callback: val => '$' + (val/1e6).toFixed(2) + 'M' } }
      }
    }
  });
}

// 4. Department Spend vs Budget
function renderDepartmentChart() {
  const ctx = document.getElementById('chart-department');
  if (!ctx) return;

  if (chartInstances['department']) chartInstances['department'].destroy();

  chartInstances['department'] = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: FPA_DATA.departments.map(d => d.name),
      datasets: [
        {
          label: 'Actual Spend ($)',
          data: FPA_DATA.departments.map(d => d.opex),
          backgroundColor: '#3b82f6',
          borderRadius: 6
        },
        {
          label: 'Budget Target ($)',
          data: FPA_DATA.departments.map(d => d.budget),
          backgroundColor: 'rgba(255, 255, 255, 0.1)',
          borderRadius: 6
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      indexAxis: 'y',
      scales: {
        x: { ticks: { callback: val => '$' + (val/1e6).toFixed(1) + 'M' } }
      }
    }
  });
}

// 5. Operating Expenses (OpEx) Breakdown
function renderOpExChart() {
  const ctx = document.getElementById('chart-opex');
  if (!ctx) return;

  if (chartInstances['opex']) chartInstances['opex'].destroy();

  chartInstances['opex'] = new Chart(ctx, {
    type: 'doughnut',
    data: {
      labels: ['Personnel & Salaries', 'Technology & Infra', 'Marketing & Growth', 'Professional Fees', 'Facilities & Travel'],
      datasets: [{
        data: [18450000, 6820000, 4850000, 2410000, 1255000],
        backgroundColor: ['#3b82f6', '#6366f1', '#a855f7', '#10b981', '#f59e0b'],
        borderWidth: 0
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: {
        legend: { position: 'right' }
      }
    }
  });
}

// 6. Working Capital & Liquidity Ratios
function renderWorkingCapitalChart() {
  const ctx = document.getElementById('chart-working-capital');
  if (!ctx) return;

  if (chartInstances['workingCapital']) chartInstances['workingCapital'].destroy();

  chartInstances['workingCapital'] = new Chart(ctx, {
    type: 'line',
    data: {
      labels: ['Q1 2025', 'Q2 2025', 'Q3 2025', 'Q4 2025', 'Q1 2026', 'Q2 2026'],
      datasets: [
        {
          label: 'Days Sales Outstanding (DSO)',
          data: [44.1, 43.0, 42.5, 41.2, 40.5, 39.8],
          borderColor: '#f59e0b',
          tension: 0.3
        },
        {
          label: 'Days Payable Outstanding (DPO)',
          data: [34.5, 35.2, 36.0, 36.8, 37.5, 38.2],
          borderColor: '#10b981',
          tension: 0.3
        },
        {
          label: 'Cash Conversion Cycle (CCC)',
          data: [27.1, 25.3, 24.0, 21.9, 20.1, 18.5],
          borderColor: '#38bdf8',
          borderWidth: 3,
          tension: 0.3
        }
      ]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false
    }
  });
}

// 7. Business Unit Margin Analysis
function renderBUChart() {
  const ctx = document.getElementById('chart-bu');
  if (!ctx) return;

  if (chartInstances['bu']) chartInstances['bu'].destroy();

  chartInstances['bu'] = new Chart(ctx, {
    type: 'bar',
    data: {
      labels: FPA_DATA.businessUnits.map(b => b.name),
      datasets: [{
        label: 'Operating Margin (%)',
        data: FPA_DATA.businessUnits.map(b => b.marginPct),
        backgroundColor: ['#3b82f6', '#6366f1', '#a855f7', '#10b981'],
        borderRadius: 8
      }]
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      scales: {
        y: { ticks: { callback: val => val + '%' } }
      }
    }
  });
}
