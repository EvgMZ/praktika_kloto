/**
 * Механизм логического вывода (прямая цепочка / forward chaining)
 * Алгоритм Rete-lite: итеративно применяет правила из KB.RULES
 * до тех пор, пока рабочая память перестаёт изменяться (точка насыщения).
 */

const InferenceEngine = (() => {

  /**
   * Запустить вывод.
   * @param {Object} userFacts – факты, введённые пользователем
   * @returns {{ facts: Object, trace: Array, conclusions: Array }}
   */
  function run(userFacts) {
    // Рабочая память: копируем пользовательские факты
    const wm = Object.assign({}, userFacts);

    const trace = [];        // журнал сработавших правил
    const firedIds = new Set(); // правила, которые уже срабатывали

    let changed = true;

    // ── Итерационный цикл прямой цепочки ─────────────────────────────────────
    while (changed) {
      changed = false;

      // Сортируем правила по убыванию приоритета
      const sorted = [...KB.RULES].sort((a, b) => b.priority - a.priority);

      for (const rule of sorted) {
        if (firedIds.has(rule.id)) continue;   // уже применялось

        let conditionMet = false;
        try {
          conditionMet = rule.condition(wm);
        } catch (_) {
          conditionMet = false;
        }

        if (!conditionMet) continue;

        // Применяем все действия правила
        const appliedActions = [];
        for (const action of rule.actions) {
          const prev = wm[action.field];
          // Не перезаписываем факт, если он уже установлен с более высоким приоритетом
          if (prev === undefined || prev === null) {
            wm[action.field] = action.value;
            appliedActions.push(action);
            changed = true;
          } else if (prev !== action.value) {
            // Конфликт: оставляем значение, проставленное ранее (первый выигрывает)
            appliedActions.push({
              ...action,
              skipped: true,
              reason: `Значение поля «${action.field}» уже установлено: «${prev}»`,
            });
          }
        }

        firedIds.add(rule.id);
        trace.push({
          ruleId:   rule.id,
          ruleName: rule.name,
          priority: rule.priority,
          actions:  appliedActions,
        });
      }
    }

    // ── Формирование итоговых заключений ──────────────────────────────────────
    const conclusions = buildConclusions(wm, trace);

    return { facts: wm, trace, conclusions };
  }

  /**
   * Превращает рабочую память в список читаемых заключений.
   */
  function buildConclusions(wm, trace) {
    const list = [];

    // 1. Технология
    if (wm.technology) {
      list.push({
        category: 'Технология печати',
        icon: '🖨️',
        value: KB.TECH_NAMES[wm.technology] || wm.technology,
        explanation: findExplanation(trace, 'technology'),
        level: 'primary',
      });
    }

    // 2. Бумага / материал
    if (wm.paper) {
      const paperLabel = KB.LABELS.paper[wm.paper] || wm.paper;
      list.push({
        category: 'Рекомендуемый материал',
        icon: '📄',
        value: paperLabel,
        explanation: findExplanation(trace, 'paper'),
        level: 'primary',
      });
    }

    // 3. Послепечатная обработка
    if (wm.finishing && wm.finishing !== 'none') {
      const finLabel = KB.LABELS.finishing[wm.finishing] || wm.finishing;
      list.push({
        category: 'Послепечатная обработка',
        icon: '✨',
        value: finLabel,
        explanation: findExplanation(trace, 'finishing'),
        level: 'secondary',
      });
    }

    // 4. Дополнительная обработка
    if (wm.finishing_extra) {
      const extraLabel = KB.LABELS.finishing[wm.finishing_extra] || wm.finishing_extra;
      list.push({
        category: 'Дополнительная обработка',
        icon: '🔖',
        value: extraLabel,
        explanation: findExplanation(trace, 'finishing_extra'),
        level: 'secondary',
      });
    }

    // 5. Ценовой уровень
    if (wm.cost_tier) {
      list.push({
        category: 'Ценовая категория',
        icon: '💰',
        value: KB.COST_TIER_NAMES[wm.cost_tier] || wm.cost_tier,
        explanation: findExplanation(trace, 'cost_tier'),
        level: 'info',
      });
    }

    // 6. Надбавки
    if (wm.surcharge) {
      list.push({
        category: 'Надбавка',
        icon: '⚡',
        value: KB.SURCHARGE_NAMES[wm.surcharge] || wm.surcharge,
        explanation: findExplanation(trace, 'surcharge'),
        level: 'warning',
      });
    }

    // 7. Предупреждения
    if (wm.warning) {
      list.push({
        category: 'Предупреждение',
        icon: '⚠️',
        value: KB.WARNING_TEXTS[wm.warning] || wm.warning,
        explanation: findExplanation(trace, 'warning'),
        level: 'warning',
      });
    }

    return list;
  }

  /**
   * Ищет первое объяснение для поля field в журнале трассировки.
   */
  function findExplanation(trace, field) {
    for (const step of trace) {
      for (const action of step.actions) {
        if (action.field === field && !action.skipped) {
          return action.explanation;
        }
      }
    }
    return '';
  }

  return { run };
})();
