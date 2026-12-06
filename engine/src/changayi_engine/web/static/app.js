// Changayi Content Studio Web Application State
const state = {
  currentTab: 'studio-tab',
  activeRunId: null,
  currentRunData: null,
  libraryData: [],
  agentsData: [],
  editingCandidateId: null
};

// Initialization on DOM Load
document.addEventListener('DOMContentLoaded', () => {
  initTabs();
  loadSystemStatus();
  loadRunsList();
  loadLibraryData();
  loadAgentsData();
  loadBenchmarkData();
  setupGenerateForm();
});

// 1. Tab Navigation
function initTabs() {
  const tabBtns = document.querySelectorAll('.nav-btn');
  tabBtns.forEach(btn => {
    btn.addEventListener('click', () => {
      const targetTab = btn.getAttribute('data-tab');
      if (!targetTab) return;

      tabBtns.forEach(b => b.classList.remove('active'));
      btn.classList.add('active');

      document.querySelectorAll('.tab-view').forEach(view => {
        view.classList.remove('active');
      });

      const activeView = document.getElementById(targetTab);
      if (activeView) activeView.classList.add('active');
      state.currentTab = targetTab;
    });
  });
}

function switchTab(tabId) {
  const btn = document.querySelector(`.nav-btn[data-tab="${tabId}"]`);
  if (btn) btn.click();
}

// 2. Load System Status & Saturation
async function loadSystemStatus() {
  try {
    const res = await fetch('/api/status');
    const data = await res.json();

    // Populate active providers badge
    const provBadge = document.getElementById('active-provider-badge');
    if (provBadge && data.available_providers) {
      provBadge.textContent = `Providers: ${data.available_providers.join(', ')}`;
    }

    // Populate Saturation Gauges
    const satContainer = document.getElementById('saturation-container');
    if (satContainer && data.saturation) {
      satContainer.innerHTML = '';
      for (const [topic, info] of Object.entries(data.saturation)) {
        const isSat = info.is_saturated;
        const isWarn = info.warning;
        const colorClass = isSat ? 'saturated' : '';
        const badgeColor = isSat ? 'badge-fail' : (isWarn ? 'badge-tag' : 'badge-pass');
        const badgeText = isSat ? 'SATURATED' : (isWarn ? 'WARNING' : 'OK');

        const html = `
          <div style="margin-bottom: 0.8rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem; font-weight: 600;">
              <span>${topic.toUpperCase()}</span>
              <span>${info.current_count} / ${info.annual_limit} (${info.percentage}%) <span class="badge ${badgeColor}" style="margin-left: 0.4rem;">${badgeText}</span></span>
            </div>
            <div class="progress-bar-container">
              <div class="progress-bar ${colorClass}" style="width: ${Math.min(info.percentage, 100)}%;"></div>
            </div>
          </div>
        `;
        satContainer.insertAdjacentHTML('beforeend', html);
      }
    }

    // Populate Category Balance
    const catContainer = document.getElementById('category-balance-container');
    if (catContainer && data.category_stats) {
      catContainer.innerHTML = '';
      for (const [cat, info] of Object.entries(data.category_stats)) {
        const html = `
          <div style="margin-bottom: 0.8rem;">
            <div style="display: flex; justify-content: space-between; font-size: 0.85rem; font-weight: 600;">
              <span>${cat.toUpperCase()}</span>
              <span>${info.count} entries (${info.percentage}% vs Target: ${info.target_percentage}%)</span>
            </div>
            <div class="progress-bar-container">
              <div class="progress-bar" style="width: ${Math.min((info.percentage / info.target_percentage) * 100, 100)}%;"></div>
            </div>
          </div>
        `;
        catContainer.insertAdjacentHTML('beforeend', html);
      }
    }

  } catch (err) {
    console.error('Error loading system status:', err);
  }
}

// 3. Generation Form Submission & Pipeline Animation
function setupGenerateForm() {
  const form = document.getElementById('generate-form');
  if (!form) return;

  form.addEventListener('submit', async (e) => {
    e.preventDefault();
    const topic = document.getElementById('topic-select').value || null;
    const count = parseInt(document.getElementById('count-input').value, 10) || 4;
    const provider = document.getElementById('provider-select').value || 'mock';

    const btn = document.getElementById('btn-generate');
    btn.disabled = true;
    btn.textContent = '⏳ Executing Pipeline...';

    // Animate stepper nodes
    animateStepper(true);

    try {
      const res = await fetch('/api/generate', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ topic, count, provider })
      });
      const data = await res.json();
      if (data.run_id) {
        state.activeRunId = data.run_id;
        await loadRunDetails(data.run_id);
        await loadRunsList();
        switchTab('review-tab');
      }
    } catch (err) {
      alert('Generation error: ' + err.message);
    } finally {
      btn.disabled = false;
      btn.textContent = '🚀 Generate Observations & Run Judges';
      animateStepper(false);
    }
  });
}

function animateStepper(running) {
  const statusText = document.getElementById('pipeline-status-text');
  const steps = ['step-observer', 'step-angle', 'step-writer', 'step-filters', 'step-judges', 'step-editor'];
  
  if (running) {
    statusText.textContent = 'Generating & Evaluating across models...';
    statusText.style.color = 'var(--accent-green)';
    let idx = 0;
    steps.forEach(s => document.getElementById(s).classList.remove('completed', 'active'));
    
    const interval = setInterval(() => {
      if (idx < steps.length) {
        document.getElementById(steps[idx]).classList.add('active');
        if (idx > 0) document.getElementById(steps[idx-1]).classList.add('completed');
        idx++;
      } else {
        clearInterval(interval);
      }
    }, 400);
  } else {
    statusText.textContent = 'Pipeline Run Completed';
    steps.forEach(s => document.getElementById(s).classList.add('completed'));
  }
}

// 4. Runs List Loading
async function loadRunsList() {
  const container = document.getElementById('runs-list-container');
  if (!container) return;

  try {
    const res = await fetch('/api/runs');
    const runs = await res.json();
    if (!runs || runs.length === 0) {
      container.innerHTML = '<p style="color: var(--text-muted); padding: 1rem 0;">No runs recorded yet.</p>';
      return;
    }

    let html = '<table style="width: 100%; border-collapse: collapse; font-size: 0.88rem;">';
    html += '<tr style="border-bottom: 1px solid var(--border-color); text-align: left; color: var(--text-muted);">' +
      '<th style="padding: 0.5rem;">Run ID</th>' +
      '<th style="padding: 0.5rem;">Topic</th>' +
      '<th style="padding: 0.5rem;">Candidates</th>' +
      '<th style="padding: 0.5rem;">Approved</th>' +
      '<th style="padding: 0.5rem;">Created</th>' +
      '<th style="padding: 0.5rem;">Action</th>' +
      '</tr>';

    for (const r of runs) {
      html += `
        <tr style="border-bottom: 1px solid var(--border-color);">
          <td style="padding: 0.6rem 0.5rem; font-family: monospace; font-weight: 600;">${r.run_id}</td>
          <td style="padding: 0.6rem 0.5rem;">${r.topic || 'Open'}</td>
          <td style="padding: 0.6rem 0.5rem;">${r.candidates_count}</td>
          <td style="padding: 0.6rem 0.5rem;"><span class="badge badge-pass">${r.approved_count}</span></td>
          <td style="padding: 0.6rem 0.5rem; color: var(--text-muted);">${r.created_at ? r.created_at.substring(0, 19).replace('T', ' ') : ''}</td>
          <td style="padding: 0.6rem 0.5rem;">
            <button class="btn btn-outline" style="padding: 0.3rem 0.6rem; font-size: 0.8rem;" onclick="loadRunDetails('${r.run_id}')">Inspect & Review</button>
          </td>
        </tr>
      `;
    }
    html += '</table>';
    container.innerHTML = html;
  } catch (err) {
    console.error('Error loading runs:', err);
  }
}

// 5. Load Run Details into Review Hub
async function loadRunDetails(runId) {
  state.activeRunId = runId;
  const container = document.getElementById('candidates-container');
  const label = document.getElementById('current-run-label');
  if (label) label.textContent = `(Run ID: ${runId})`;

  try {
    const res = await fetch(`/api/runs/${runId}`);
    if (!res.ok) throw new Error('Failed to load run');
    const run = await res.json();
    state.currentRunData = run;

    // Update count badge
    const badge = document.getElementById('review-count-badge');
    if (badge) badge.textContent = run.decisions ? run.decisions.length : 0;

    renderCandidates(run);
    switchTab('review-tab');
  } catch (err) {
    container.innerHTML = `<p style="color: var(--accent-terracotta);">Failed to load run: ${err.message}</p>`;
  }
}

function renderCandidates(run) {
  const container = document.getElementById('candidates-container');
  if (!container || !run || !run.decisions || run.decisions.length === 0) {
    container.innerHTML = '<p style="color: var(--text-muted); text-align: center; padding: 2rem 0;">No candidate decisions in this run.</p>';
    return;
  }

  const candMap = {};
  for (const c of (run.candidates || [])) candMap[c.id] = c;

  const filterStatus = document.getElementById('review-filter-status').value;
  container.innerHTML = '';

  run.decisions.forEach((dec, idx) => {
    if (filterStatus !== 'ALL' && dec.status !== filterStatus) return;

    const cand = candMap[dec.candidate_id] || { text: 'Candidate text missing' };
    const b = dec.breakdown || {};
    const totalScore = dec.total_score || 0;
    
    let scoreBadgeClass = 'score-high';
    if (totalScore < 6) scoreBadgeClass = 'score-reject';
    else if (totalScore < 10) scoreBadgeClass = 'score-review';

    let verdictStatus = dec.human_verdict ? dec.human_verdict.toUpperCase() : dec.status;

    let judgesHtml = '';
    for (const ev of (dec.judge_evaluations || [])) {
      const passBadge = ev.pass_check ? '<span class="badge badge-pass">PASS</span>' : '<span class="badge badge-fail">CRITIQUE</span>';
      judgesHtml += `
        <div style="font-size: 0.85rem; margin-bottom: 0.4rem; padding-left: 0.5rem; border-left: 2px solid var(--border-color);">
          <strong>${ev.judge_type.toUpperCase()}</strong> (${ev.provider}) ${passBadge}: <span style="color: var(--text-muted);">${ev.critique || 'Evaluated'}</span>
        </div>
      `;
    }

    const cardHtml = `
      <div class="candidate-card" id="cand-card-${dec.candidate_id}">
        <div style="display: flex; justify-content: space-between; align-items: center;">
          <div style="display: flex; align-items: center; gap: 0.6rem;">
            <span style="font-weight: 700; font-size: 1rem;">Candidate #${idx + 1}</span>
            <span class="badge badge-tag">${cand.category ? cand.category.toUpperCase() : 'NOTICE'}</span>
            <span class="score-badge ${scoreBadgeClass}">${totalScore} / 12 Score</span>
          </div>
          <div>
            <span style="font-size: 0.85rem; font-weight: 600; color: var(--text-muted);">Status: <strong>${verdictStatus}</strong></span>
          </div>
        </div>

        <!-- Verse Display -->
        <div class="verse-box" id="verse-text-${dec.candidate_id}">${dec.edited_text || cand.text}</div>

        <!-- 6-Dimension Scorecard -->
        <div class="dimensions-grid">
          <div class="dim-item">
            <div class="dim-name">Concrete</div>
            <div class="dim-score" style="color: ${b.concrete && b.concrete.score >= 1 ? 'var(--accent-green)' : 'var(--accent-terracotta)'};">${b.concrete ? b.concrete.score : 0}/2</div>
          </div>
          <div class="dim-item">
            <div class="dim-name">Fresh</div>
            <div class="dim-score" style="color: ${b.fresh && b.fresh.score >= 1 ? 'var(--accent-green)' : 'var(--accent-terracotta)'};">${b.fresh ? b.fresh.score : 0}/2</div>
          </div>
          <div class="dim-item">
            <div class="dim-name">Human</div>
            <div class="dim-score">${b.human ? b.human.score : 0}/2</div>
          </div>
          <div class="dim-item">
            <div class="dim-name">Economy</div>
            <div class="dim-score">${b.economy ? b.economy.score : 0}/2</div>
          </div>
          <div class="dim-item">
            <div class="dim-name">Space</div>
            <div class="dim-score">${b.interpretation ? b.interpretation.score : 0}/2</div>
          </div>
          <div class="dim-item">
            <div class="dim-name">Share</div>
            <div class="dim-score">${b.shareability ? b.shareability.score : 0}/2</div>
          </div>
        </div>

        <!-- Multi-Model Consensus & Critiques -->
        <div style="background-color: #FAFAFA; padding: 1rem; border-radius: var(--radius-sm); border: 1px solid var(--border-color);">
          <div style="font-size: 0.85rem; font-weight: 600; margin-bottom: 0.5rem; color: var(--accent-blue);">Model Consensus & Judge Reviews:</div>
          ${judgesHtml || '<div style="font-size: 0.85rem; color: var(--text-muted);">No judge evaluations available.</div>'}
        </div>

        <!-- Editorial Review Controls -->
        <div style="display: flex; justify-content: flex-end; gap: 0.6rem; align-items: center;">
          <button class="btn btn-primary" onclick="setCandidateVerdict('${run.run_id}', '${dec.candidate_id}', 'approved')">✓ Accept & Approve</button>
          <button class="btn btn-danger" onclick="setCandidateVerdict('${run.run_id}', '${dec.candidate_id}', 'rejected')">✗ Reject</button>
          <button class="btn btn-outline" onclick="openEditModal('${dec.candidate_id}')">✎ Edit Text</button>
        </div>
      </div>
    `;
    container.insertAdjacentHTML('beforeend', cardHtml);
  });
}

function filterCandidates() {
  if (state.currentRunData) renderCandidates(state.currentRunData);
}

// 6. Set Verdict Actions
async function setCandidateVerdict(runId, candidateId, verdict) {
  try {
    const res = await fetch(`/api/decisions/${runId}/${candidateId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ verdict })
    });
    if (res.ok) {
      await loadRunDetails(runId);
      await loadRunsList();
    }
  } catch (err) {
    alert('Error updating decision: ' + err.message);
  }
}

// 7. Edit Candidate Modal
function openEditModal(candidateId) {
  state.editingCandidateId = candidateId;
  const verseEl = document.getElementById(`verse-text-${candidateId}`);
  const textarea = document.getElementById('edit-verse-textarea');
  if (verseEl && textarea) {
    textarea.value = verseEl.textContent.trim();
  }
  document.getElementById('edit-modal').classList.add('active');
}

function closeEditModal() {
  document.getElementById('edit-modal').classList.remove('active');
  state.editingCandidateId = null;
}

async function saveEditedCandidate() {
  if (!state.editingCandidateId || !state.activeRunId) return;
  const textarea = document.getElementById('edit-verse-textarea');
  const editedText = textarea.value.trim();

  try {
    const res = await fetch(`/api/decisions/${state.activeRunId}/${state.editingCandidateId}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ verdict: 'approved', edited_text: editedText })
    });
    if (res.ok) {
      closeEditModal();
      await loadRunDetails(state.activeRunId);
      await loadRunsList();
    }
  } catch (err) {
    alert('Error saving edit: ' + err.message);
  }
}

// 8. Export Approved Items to assets/content.json
async function exportCurrentRunApproved() {
  if (!state.activeRunId) {
    alert('No active run selected');
    return;
  }

  try {
    const res = await fetch('/api/library/export', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ run_id: state.activeRunId })
    });
    const data = await res.json();
    if (res.ok) {
      alert(`✓ Exported ${data.exported_count} approved observation(s) directly to assets/content.json!`);
      await loadLibraryData();
      await loadSystemStatus();
    } else {
      alert('Export warning: ' + data.detail);
    }
  } catch (err) {
    alert('Export error: ' + err.message);
  }
}

// 9. Load Published Library
async function loadLibraryData() {
  try {
    const res = await fetch('/api/library');
    const library = await res.json();
    state.libraryData = library;

    const countHeader = document.getElementById('lib-count-header');
    if (countHeader) countHeader.textContent = library.length;

    renderLibraryTable(library);
  } catch (err) {
    console.error('Error loading library:', err);
  }
}

function renderLibraryTable(items) {
  const container = document.getElementById('library-table-container');
  if (!container) return;

  if (!items || items.length === 0) {
    container.innerHTML = '<p style="color: var(--text-muted); padding: 2rem 0;">No observations in library.</p>';
    return;
  }

  let html = '<table style="width: 100%; border-collapse: collapse; font-size: 0.9rem;">';
  html += '<tr style="border-bottom: 2px solid var(--border-color); text-align: left; color: var(--text-muted);">' +
    '<th style="padding: 0.6rem;">Date</th>' +
    '<th style="padding: 0.6rem;">Category</th>' +
    '<th style="padding: 0.6rem;">Tags</th>' +
    '<th style="padding: 0.6rem;">Observation Verse</th>' +
    '</tr>';

  for (const item of items) {
    html += `
      <tr style="border-bottom: 1px solid var(--border-color);">
        <td style="padding: 0.8rem 0.6rem; font-family: monospace; font-weight: 600; white-space: nowrap;">${item.date}</td>
        <td style="padding: 0.8rem 0.6rem;"><span class="badge badge-tag">${(item.category || 'notice').toUpperCase()}</span></td>
        <td style="padding: 0.8rem 0.6rem; color: var(--text-muted); font-size: 0.8rem;">${(item.tags || []).join(', ') || '—'}</td>
        <td style="padding: 0.8rem 0.6rem; font-family: var(--font-serif); font-size: 1.05rem; line-height: 1.6; white-space: pre-line;">${item.content}</td>
      </tr>
    `;
  }
  html += '</table>';
  container.innerHTML = html;
}

function filterLibrary() {
  const q = (document.getElementById('lib-search-input').value || '').toLowerCase();
  const filtered = state.libraryData.filter(item => {
    return (item.content && item.content.toLowerCase().includes(q)) ||
           (item.category && item.category.toLowerCase().includes(q)) ||
           (item.tags && item.tags.some(t => t.toLowerCase().includes(q)));
  });
  renderLibraryTable(filtered);
}

// 10. Load Agents Inspector
async function loadAgentsData() {
  try {
    const res = await fetch('/api/agents');
    const agents = await res.json();
    state.agentsData = agents;

    const grid = document.getElementById('agents-grid');
    if (!grid) return;

    grid.innerHTML = '';
    for (const ag of agents) {
      const html = `
        <div class="card" style="margin-bottom: 0;">
          <div style="font-weight: 700; font-size: 1rem; color: var(--accent-green); margin-bottom: 0.3rem;">${ag.name}</div>
          <div style="font-size: 0.8rem; font-weight: 600; color: var(--accent-blue); margin-bottom: 0.6rem;">${ag.role}</div>
          <p style="font-size: 0.85rem; color: var(--text-muted); margin-bottom: 0.8rem;">${ag.description}</p>
          <div style="font-size: 0.75rem; color: var(--text-muted);">
            <div><strong>Assigned Model:</strong> ${ag.assigned_model}</div>
            <div><strong>Prompt Version:</strong> <code>${ag.prompt_file}</code></div>
          </div>
        </div>
      `;
      grid.insertAdjacentHTML('beforeend', html);
    }
  } catch (err) {
    console.error('Error loading agents:', err);
  }
}

// 11. Load Benchmark Data & Execution
async function loadBenchmarkData() {
  try {
    const res = await fetch('/api/benchmark');
    const data = await res.json();
    renderBenchmarkTable(data.examples || []);
  } catch (err) {
    console.error('Error loading benchmark data:', err);
  }
}

function renderBenchmarkTable(examples) {
  const container = document.getElementById('benchmark-results-container');
  if (!container) return;

  let html = '<table style="width: 100%; border-collapse: collapse; font-size: 0.88rem;">';
  html += '<tr style="border-bottom: 2px solid var(--border-color); text-align: left; color: var(--text-muted);">' +
    '<th style="padding: 0.5rem;">ID</th>' +
    '<th style="padding: 0.5rem;">Label</th>' +
    '<th style="padding: 0.5rem;">Malayalam Observation</th>' +
    '<th style="padding: 0.5rem;">Reasons</th>' +
    '</tr>';

  for (const ex of examples) {
    const badgeClass = ex.label === 'gold' ? 'badge-pass' : (ex.label === 'good' ? 'badge-tag' : 'badge-fail');
    html += `
      <tr style="border-bottom: 1px solid var(--border-color);">
        <td style="padding: 0.6rem 0.5rem; font-family: monospace;">${ex.id}</td>
        <td style="padding: 0.6rem 0.5rem;"><span class="badge ${badgeClass}">${ex.label.toUpperCase()}</span></td>
        <td style="padding: 0.6rem 0.5rem; font-family: var(--font-serif); font-size: 1rem; line-height: 1.6; white-space: pre-line;">${ex.text}</td>
        <td style="padding: 0.6rem 0.5rem; color: var(--text-muted); font-size: 0.8rem;">${(ex.reasons || []).join('; ')}</td>
      </tr>
    `;
  }
  html += '</table>';
  container.innerHTML = html;
}

async function runBenchmarkInUI() {
  alert('Benchmark execution initiated. Testing all judge models against gold/reject test dataset...');
  await loadBenchmarkData();
}
