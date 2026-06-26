/**
 * Контроллер пользовательского интерфейса
 * Связывает HTML-форму с механизмом вывода и отображает результаты.
 */

document.addEventListener('DOMContentLoaded', () => {

  const form            = document.getElementById('order-form');
  const resultsSection  = document.getElementById('results-section');
  const resultsList     = document.getElementById('results-list');
  const traceToggle     = document.getElementById('trace-toggle');
  const traceBody       = document.getElementById('trace-body');
  const traceContent    = document.getElementById('trace-content');
  const btnReset        = document.getElementById('btn-reset');

  // ── Заполняем <select> из KB.LABELS ────────────────────────────────────────
  function populateSelect(id, options) {
    const sel = document.getElementById(id);
    if (!sel) return;
    Object.entries(options).forEach(([val, label]) => {
      const opt = document.createElement('option');
      opt.value = val;
      opt.textContent = label;
      sel.appendChild(opt);
    });
  }

  populateSelect('sel-product',    KB.LABELS.product);
  populateSelect('sel-colors',     KB.LABELS.colors);
  populateSelect('sel-circulation',KB.LABELS.circulation);
  populateSelect('sel-format',     KB.LABELS.format);
  populateSelect('sel-paper',      KB.LABELS.paper);
  populateSelect('sel-deadline',   KB.LABELS.deadline);
  populateSelect('sel-finishing',  KB.LABELS.finishing);

  // ── Обработка отправки формы ────────────────────────────────────────────────
  form.addEventListener('submit', e => {
    e.preventDefault();

    const userFacts = {
      product:     val('sel-product'),
      colors:      val('sel-colors'),
      circulation: val('sel-circulation'),
      format:      val('sel-format'),
      paper:       val('sel-paper') || undefined,
      deadline:    val('sel-deadline'),
      finishing:   val('sel-finishing'),
    };

    // Убираем undefined, чтобы не путать движок
    Object.keys(userFacts).forEach(k => userFacts[k] === undefined && delete userFacts[k]);

    const result = InferenceEngine.run(userFacts);

    renderResults(result);
    renderTrace(result.trace);

    resultsSection.style.display = 'block';
    resultsSection.scrollIntoView({ behavior: 'smooth', block: 'start' });
  });

  // ── Сброс ───────────────────────────────────────────────────────────────────
  btnReset.addEventListener('click', () => {
    form.reset();
    resultsSection.style.display = 'none';
    traceBody.classList.remove('open');
    traceToggle.classList.remove('open');
  });

  // ── Трассировка (раскрытие/скрытие) ────────────────────────────────────────
  traceToggle.addEventListener('click', () => {
    const open = traceBody.classList.toggle('open');
    traceToggle.classList.toggle('open', open);
  });

  // ── Рендер результатов ──────────────────────────────────────────────────────
  function renderResults(result) {
    resultsList.innerHTML = '';

    if (!result.conclusions.length) {
      resultsList.innerHTML = `
        <div class="empty-state">
          <div class="emoji">🤔</div>
          <p>Недостаточно данных для формирования рекомендации.<br>
          Пожалуйста, заполните все поля формы.</p>
        </div>`;
      return;
    }

    result.conclusions.forEach(c => {
      const div = document.createElement('div');
      div.className = `result-card ${c.level}`;
      div.innerHTML = `
        <div class="rc-header">${c.icon} ${escHtml(c.category)}</div>
        <div class="rc-value">${escHtml(c.value)}</div>
        ${c.explanation ? `<div class="rc-explanation">${escHtml(c.explanation)}</div>` : ''}
      `;
      resultsList.appendChild(div);
    });
  }

  // ── Рендер трассировки ──────────────────────────────────────────────────────
  function renderTrace(trace) {
    traceContent.innerHTML = '';

    if (!trace.length) {
      traceContent.innerHTML = '<div style="padding:16px;color:#888">Правила не сработали.</div>';
      return;
    }

    trace.forEach(step => {
      const actionsHtml = step.actions.map(a => `
        <div class="trace-action ${a.skipped ? 'skipped' : ''}">
          → ${escHtml(a.field)} = «${escHtml(a.value)}»
          ${a.skipped ? `<em>(пропущено: ${escHtml(a.reason)})</em>` : ''}
        </div>
      `).join('');

      const row = document.createElement('div');
      row.className = 'trace-row';
      row.innerHTML = `
        <div class="trace-id">${escHtml(step.ruleId)}</div>
        <div class="trace-content">
          <strong>${escHtml(step.ruleName)}</strong>
          ${actionsHtml}
        </div>
      `;
      traceContent.appendChild(row);
    });
  }

  // ── Утилиты ─────────────────────────────────────────────────────────────────
  function val(id) {
    const el = document.getElementById(id);
    return el ? el.value : '';
  }

  function escHtml(str) {
    return String(str ?? '')
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;');
  }
});
