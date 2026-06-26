/**
 * База знаний экспертной системы ООО «Клото Полиграфия»
 * Предметная область: выбор технологии печати, материалов и послепечатной обработки
 *
 * Структура:
 *   ФАКТЫ    – значения атрибутов конкретного заказа (заполняются пользователем)
 *   ПРАВИЛА  – продукционные правила вида ЕСЛИ <условия> ТО <заключение>
 */

const KB = (() => {

  // ─── Словарь меток для интерфейса ───────────────────────────────────────────
  const LABELS = {
    product: {
      business_cards: 'Визитки',
      flyers:         'Листовки / флаеры',
      brochures:      'Брошюры',
      booklets:       'Буклеты',
      catalogs:       'Каталоги',
      banners:        'Баннеры / POS-материалы',
      packaging:      'Упаковка / коробки',
      stickers:       'Наклейки / этикетки',
    },
    colors: {
      '1': 'Чёрно-белая (1+0)',
      '2': 'Двухцветная (2+0)',
      '4': 'Полноцвет (4+0 или 4+4)',
    },
    circulation: {
      tiny:   'До 100 экз.',
      small:  '101–500 экз.',
      medium: '501–2 000 экз.',
      large:  '2 001–10 000 экз.',
      xl:     'Более 10 000 экз.',
    },
    format: {
      A6:     'A6 (105×148 мм)',
      A5:     'A5 (148×210 мм)',
      A4:     'A4 (210×297 мм)',
      A3:     'A3 (297×420 мм)',
      A2:     'A2 и крупнее',
      custom: 'Нестандартный формат',
    },
    paper: {
      '80':  '80 г/м² (офисная бумага)',
      '115': '115 г/м² (мелованная матовая/глянец)',
      '130': '130 г/м² (мелованная)',
      '170': '170 г/м² (мелованная плотная)',
      '250': '250 г/м² (картон)',
      '300': '300 г/м² (картон премиум)',
      '350': '350 г/м² (картон усиленный)',
    },
    deadline: {
      urgent:   'Срочно (до 2 дней)',
      standard: 'Стандарт (3–7 дней)',
      relaxed:  'Не горит (более 7 дней)',
    },
    finishing: {
      none:         'Без обработки',
      lamination_g: 'Глянцевая ламинация',
      lamination_m: 'Матовая ламинация',
      uv:           'Выборочный УФ-лак',
      foil:         'Горячее тиснение фольгой',
      embossing:    'Тиснение (конгрев/блинтовое)',
      cutting:      'Фигурная вырубка',
    },
  };

  // ─── Правила базы знаний ─────────────────────────────────────────────────────
  //
  // Каждое правило:
  //   id        – уникальный идентификатор
  //   name      – читаемое название
  //   priority  – приоритет (выше = важнее при конфликтах)
  //   condition – функция(facts) → boolean
  //   actions   – массив { field, value, explanation }
  //
  const RULES = [

    // ══════════════════════════════════════════════════════════════════
    //  ГРУППА 1: Выбор технологии печати
    // ══════════════════════════════════════════════════════════════════

    {
      id: 'R01', name: 'Широкоформатная печать для баннеров', priority: 100,
      condition: f => f.product === 'banners',
      actions: [
        { field: 'technology', value: 'wide_format',
          explanation: 'Баннеры и POS-материалы требуют широкоформатной печати (сольвентная или латексная).' },
      ],
    },

    {
      id: 'R02', name: 'Флексопечать для самоклеящихся этикеток', priority: 90,
      condition: f => f.product === 'stickers' && ['large','xl'].includes(f.circulation),
      actions: [
        { field: 'technology', value: 'flexo',
          explanation: 'Крупный тираж наклеек/этикеток экономически выгоднее печатать флексографическим способом.' },
      ],
    },

    {
      id: 'R03', name: 'Цифровая печать — малый тираж любого продукта', priority: 80,
      condition: f => ['tiny','small'].includes(f.circulation) && !['banners'].includes(f.product),
      actions: [
        { field: 'technology', value: 'digital',
          explanation: 'При тираже до 500 экз. цифровая печать дешевле офсетной: нет затрат на изготовление форм.' },
      ],
    },

    {
      id: 'R04', name: 'Офсет — средний и крупный тираж в 4 цвета', priority: 75,
      condition: f => ['medium','large','xl'].includes(f.circulation) && f.colors === '4'
                      && !['banners','stickers'].includes(f.product),
      actions: [
        { field: 'technology', value: 'offset',
          explanation: 'Офсетная печать оптимальна для тиражей от 500 экз.: низкая себестоимость 1 листа, высокая точность цветопередачи.' },
      ],
    },

    {
      id: 'R05', name: 'Ризография — чёрно-белый крупный тираж', priority: 70,
      condition: f => ['large','xl'].includes(f.circulation) && f.colors === '1',
      actions: [
        { field: 'technology', value: 'riso',
          explanation: 'Ризографическая печать — самая бюджетная технология для монохромных тиражей свыше 2 000 экз.' },
      ],
    },

    {
      id: 'R06', name: 'Офсет — средний тираж 1–2 цвета', priority: 65,
      condition: f => ['medium','large'].includes(f.circulation) && ['1','2'].includes(f.colors)
                      && !['banners','stickers'].includes(f.product),
      actions: [
        { field: 'technology', value: 'offset',
          explanation: 'Однокрасочный/двухкрасочный офсет: экономия краски при сохранении качества.' },
      ],
    },

    // ══════════════════════════════════════════════════════════════════
    //  ГРУППА 2: Рекомендация бумаги / материала
    // ══════════════════════════════════════════════════════════════════

    {
      id: 'R10', name: 'Картон для визиток', priority: 60,
      condition: f => f.product === 'business_cards',
      actions: [
        { field: 'paper', value: '300',
          explanation: 'Визитки: стандарт — 300–350 г/м², обеспечивает жёсткость и презентабельный вид.' },
      ],
    },

    {
      id: 'R11', name: 'Плотная бумага для листовок и флаеров', priority: 55,
      condition: f => f.product === 'flyers',
      actions: [
        { field: 'paper', value: '130',
          explanation: 'Листовки: оптимум — 115–130 г/м² мелованная, хорошо держит форму и передаёт цвет.' },
      ],
    },

    {
      id: 'R12', name: 'Бумага для блока брошюр/буклетов', priority: 55,
      condition: f => ['brochures','booklets'].includes(f.product),
      actions: [
        { field: 'paper', value: '115',
          explanation: 'Блок брошюр/буклетов: 115 г/м² мелованная — баланс качества и веса изделия.' },
      ],
    },

    {
      id: 'R13', name: 'Плотная бумага для каталогов', priority: 55,
      condition: f => f.product === 'catalogs',
      actions: [
        { field: 'paper', value: '170',
          explanation: 'Каталоги: 170 г/м² мелованная плотная — долговечность при частом использовании.' },
      ],
    },

    {
      id: 'R14', name: 'Картон усиленный для упаковки', priority: 60,
      condition: f => f.product === 'packaging',
      actions: [
        { field: 'paper', value: '350',
          explanation: 'Упаковка: 350 г/м² и выше — необходима жёсткость для сборки коробок.' },
      ],
    },

    // ══════════════════════════════════════════════════════════════════
    //  ГРУППА 3: Послепечатная обработка
    // ══════════════════════════════════════════════════════════════════

    {
      id: 'R20', name: 'Ламинация визиток — обязательно', priority: 50,
      condition: f => f.product === 'business_cards' && f.finishing === 'none',
      actions: [
        { field: 'finishing', value: 'lamination_m',
          explanation: 'Визитки без ламинации быстро теряют вид. Матовая ламинация — минимальный стандарт качества.' },
      ],
    },

    {
      id: 'R21', name: 'Глянцевая ламинация для промо-материалов', priority: 40,
      condition: f => ['flyers','brochures'].includes(f.product) && f.finishing === 'none',
      actions: [
        { field: 'finishing', value: 'lamination_g',
          explanation: 'Глянцевая ламинация делает промо-листовки и брошюры более привлекательными и защищает от влаги.' },
      ],
    },

    {
      id: 'R22', name: 'Матовая ламинация + УФ для premium-продукции', priority: 45,
      condition: f => f.product === 'business_cards' && f.paper === '300',
      actions: [
        { field: 'finishing_extra', value: 'uv',
          explanation: 'Для premium визиток: матовая ламинация + выборочный УФ-лак на логотипе — высококлассный результат.' },
      ],
    },

    {
      id: 'R23', name: 'Фигурная вырубка для уникальных изделий', priority: 35,
      condition: f => f.format === 'custom' && !['banners','packaging'].includes(f.product),
      actions: [
        { field: 'finishing_extra', value: 'cutting',
          explanation: 'Нестандартный формат требует изготовления штанца для фигурной вырубки.' },
      ],
    },

    // ══════════════════════════════════════════════════════════════════
    //  ГРУППА 4: Сроки и срочность
    // ══════════════════════════════════════════════════════════════════

    {
      id: 'R30', name: 'Срочный заказ — только цифровая печать', priority: 95,
      condition: f => f.deadline === 'urgent' && !['banners'].includes(f.product),
      actions: [
        { field: 'technology', value: 'digital',
          explanation: 'Срочный заказ (до 2 дней): только цифровая печать — не требует предпечатной подготовки форм.' },
        { field: 'surcharge', value: 'urgent_30',
          explanation: 'К стоимости применяется надбавка за срочность +30%.' },
      ],
    },

    {
      id: 'R31', name: 'Срочность ограничивает послепечатную обработку', priority: 85,
      condition: f => f.deadline === 'urgent' && ['foil','embossing'].includes(f.finishing),
      actions: [
        { field: 'warning', value: 'finishing_not_available_urgent',
          explanation: 'Горячее тиснение и конгрев требуют времени на изготовление штампа (3–5 дней). При срочном заказе эти операции недоступны.' },
      ],
    },

    // ══════════════════════════════════════════════════════════════════
    //  ГРУППА 5: Оценка стоимости (упрощённая модель)
    // ══════════════════════════════════════════════════════════════════

    {
      id: 'R40', name: 'Базовая стоимость: цифровая', priority: 20,
      condition: f => f.technology === 'digital',
      actions: [
        { field: 'cost_tier', value: 'medium',
          explanation: 'Цифровая печать: средняя стоимость за экз., минимальная стоимость тиража.' },
      ],
    },

    {
      id: 'R41', name: 'Базовая стоимость: офсет', priority: 20,
      condition: f => f.technology === 'offset',
      actions: [
        { field: 'cost_tier', value: 'low_per_unit',
          explanation: 'Офсет: высокая стоимость допечатной подготовки, низкая себестоимость каждого экземпляра.' },
      ],
    },

    {
      id: 'R42', name: 'Базовая стоимость: широкоформат', priority: 20,
      condition: f => f.technology === 'wide_format',
      actions: [
        { field: 'cost_tier', value: 'per_sqm',
          explanation: 'Широкоформатная печать тарифицируется за м² материала.' },
      ],
    },
  ];

  // ─── Словари для отображения результатов ────────────────────────────────────
  const TECH_NAMES = {
    digital:     'Цифровая печать',
    offset:      'Офсетная печать',
    wide_format: 'Широкоформатная печать',
    flexo:       'Флексографическая печать',
    riso:        'Ризографическая печать',
  };

  const COST_TIER_NAMES = {
    medium:       'Средняя (стоимость за экз. фиксирована)',
    low_per_unit: 'Низкая за экз. (высокая предоплата на допечатку)',
    per_sqm:      'Тарификация за м² материала',
  };

  const SURCHARGE_NAMES = {
    urgent_30: 'Надбавка за срочность +30%',
  };

  const WARNING_TEXTS = {
    finishing_not_available_urgent:
      'Выбранный вид послепечатной обработки недоступен при срочном заказе.',
  };

  return { RULES, LABELS, TECH_NAMES, COST_TIER_NAMES, SURCHARGE_NAMES, WARNING_TEXTS };
})();
