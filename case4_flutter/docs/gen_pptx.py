"""Генератор презентации юзабилити-тестирования NoteFlow."""
from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN
from pptx.util import Inches, Pt
from pptx.chart.data import ChartData
from pptx.enum.chart import XL_CHART_TYPE
import copy

# ── Цвета ────────────────────────────────────────────────────────────────────
PRIMARY   = RGBColor(0x6C, 0x63, 0xFF)   # фиолетовый бренд
DARK      = RGBColor(0x1A, 0x1A, 0x2E)   # почти чёрный
WHITE     = RGBColor(0xFF, 0xFF, 0xFF)
LIGHT_BG  = RGBColor(0xED, 0xE9, 0xFF)   # светло-фиолетовый
GRAY      = RGBColor(0x6B, 0x72, 0x80)
GREEN     = RGBColor(0x10, 0xB9, 0x81)
RED       = RGBColor(0xEF, 0x44, 0x44)
YELLOW    = RGBColor(0xF5, 0x9E, 0x0B)

prs = Presentation()
prs.slide_width  = Inches(13.33)
prs.slide_height = Inches(7.5)

BLANK = prs.slide_layouts[6]   # полностью пустой макет


# ── Вспомогательные функции ───────────────────────────────────────────────────

def add_rect(slide, l, t, w, h, fill=None, line=None, line_w=None):
    shape = slide.shapes.add_shape(1, Inches(l), Inches(t), Inches(w), Inches(h))
    shape.line.fill.background()
    if fill:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill
    else:
        shape.fill.background()
    if line:
        shape.line.color.rgb = line
        if line_w:
            shape.line.width = Pt(line_w)
    else:
        shape.line.fill.background()
    return shape

def add_text(slide, text, l, t, w, h,
             size=16, bold=False, color=DARK, align=PP_ALIGN.LEFT,
             wrap=True):
    tb = slide.shapes.add_textbox(Inches(l), Inches(t), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = wrap
    p = tf.paragraphs[0]
    p.alignment = align
    run = p.add_run()
    run.text = text
    run.font.size  = Pt(size)
    run.font.bold  = bold
    run.font.color.rgb = color
    return tb

def header_bar(slide, title, subtitle=None):
    """Фиолетовая шапка слева."""
    add_rect(slide, 0, 0, 3.5, 7.5, fill=PRIMARY)
    add_text(slide, "NoteFlow", 0.2, 0.2, 3.1, 0.5,
             size=13, bold=True, color=WHITE)
    add_text(slide, "📝", 2.9, 0.15, 0.5, 0.5, size=18, color=WHITE)
    add_text(slide, title, 0.2, 1.2, 3.0, 2.5,
             size=22, bold=True, color=WHITE, align=PP_ALIGN.LEFT)
    if subtitle:
        add_text(slide, subtitle, 0.2, 3.5, 3.0, 1.5,
                 size=12, color=LIGHT_BG, align=PP_ALIGN.LEFT)

def dot_bullet(slide, items, l, t, size=14, spacing=0.42, color=DARK, dot_color=PRIMARY):
    for i, item in enumerate(items):
        add_text(slide, "●", l, t + i*spacing, 0.25, 0.4,
                 size=size-2, bold=True, color=dot_color)
        add_text(slide, item, l+0.3, t + i*spacing, 13.33 - l - 0.3 - 0.3, 0.4,
                 size=size, color=color)

def colored_badge(slide, text, l, t, w=1.8, h=0.38, bg=PRIMARY, fg=WHITE, size=12):
    add_rect(slide, l, t, w, h, fill=bg)
    add_text(slide, text, l+0.05, t+0.02, w-0.1, h-0.04,
             size=size, bold=True, color=fg, align=PP_ALIGN.CENTER)

def table_row(slide, cells, l, t, col_widths, row_h=0.45,
              bg=WHITE, fg=DARK, bold=False, size=12):
    x = l
    for i, (cell, cw) in enumerate(zip(cells, col_widths)):
        add_rect(slide, x, t, cw, row_h, fill=bg,
                 line=RGBColor(0xE5,0xE7,0xEB), line_w=0.5)
        add_text(slide, cell, x+0.08, t+0.05, cw-0.16, row_h-0.1,
                 size=size, bold=bold, color=fg, align=PP_ALIGN.LEFT)
        x += cw


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 1 — Титульный
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
add_rect(sl, 0, 0, 13.33, 7.5, fill=PRIMARY)
add_rect(sl, 0, 5.2, 13.33, 2.3, fill=DARK)

add_text(sl, "📝", 5.8, 0.5, 1.8, 1.5, size=64, color=WHITE, align=PP_ALIGN.CENTER)
add_text(sl, "NoteFlow", 3.0, 1.7, 7.3, 1.0,
         size=48, bold=True, color=WHITE, align=PP_ALIGN.CENTER)
add_text(sl, "Юзабилити-тестирование", 2.5, 2.7, 8.3, 0.7,
         size=28, bold=False, color=LIGHT_BG, align=PP_ALIGN.CENTER)
add_text(sl, "мобильного приложения для деловых заметок", 2.0, 3.35, 9.3, 0.55,
         size=18, color=LIGHT_BG, align=PP_ALIGN.CENTER)

add_text(sl, "Кейс-задача №4  ·  Производственная практика  ·  2026",
         2.0, 5.5, 9.3, 0.5, size=14, color=GRAY, align=PP_ALIGN.CENTER)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 2 — Содержание
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Содержание", "Структура презентации")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

sections = [
    ("01", "Введение",                "Продукт и цель тестирования"),
    ("02", "Цели тестирования",       "Чего хотим достичь"),
    ("03", "Участники",               "Целевая аудитория, 5 человек"),
    ("04", "Методология",             "Методы и инструменты"),
    ("05", "Сценарий",                "8 тестовых задач"),
    ("06", "Результаты",              "Данные и находки"),
    ("07", "Рекомендации",            "Приоритеты доработки"),
    ("08", "Заключение",              "Выводы и следующие шаги"),
]
for i, (num, title, sub) in enumerate(sections):
    y = 0.5 + i * 0.8
    colored_badge(sl, num, 3.8, y, w=0.5, h=0.42, bg=PRIMARY)
    add_text(sl, title, 4.5, y, 4.0, 0.42, size=15, bold=True, color=DARK)
    add_text(sl, sub,   8.6, y, 4.3, 0.42, size=12, color=GRAY)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 3 — Введение
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Введение", "О продукте")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

add_text(sl, "Что такое NoteFlow?", 3.7, 0.3, 9.0, 0.55,
         size=20, bold=True, color=DARK)

add_text(sl, (
    "NoteFlow — мобильное приложение (Android, Flutter) для ведения\n"
    "деловых заметок: совещаний, конференций, задач и общих записей."
), 3.7, 0.95, 9.0, 1.0, size=14, color=DARK)

cards = [
    ("CRUD", "Создание, просмотр,\nредактирование, удаление"),
    ("Поиск", "По тексту, тегам\nи дате"),
    ("Хранилище", "SQLite или\nJSON-файл"),
    ("Экспорт", "Обмен данными\nчерез системный диалог"),
]
for i, (t, d) in enumerate(cards):
    x = 3.7 + i * 2.35
    add_rect(sl, x, 2.1, 2.15, 1.5, fill=LIGHT_BG)
    add_text(sl, t, x+0.1, 2.2, 1.9, 0.4, size=13, bold=True, color=PRIMARY)
    add_text(sl, d, x+0.1, 2.65, 1.9, 0.9, size=11, color=DARK)

add_text(sl, "Цель тестирования", 3.7, 3.8, 9.0, 0.5,
         size=18, bold=True, color=DARK)
dot_bullet(sl, [
    "Оценить удобство выполнения основных операций (CRUD, поиск, экспорт)",
    "Выявить ошибки и затруднения при взаимодействии с интерфейсом",
    "Измерить уровень удовлетворённости целевой аудитории",
    "Собрать данные для приоритизации доработок продукта",
], 3.8, 4.4, size=13)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 4 — Цели тестирования
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Цели\nтестирования", "Измеримые метрики")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

goals = [
    (GREEN,  "Эффективность",    "Доля задач, выполненных без посторонней помощи ≥ 80%"),
    (PRIMARY,"Скорость",         "Среднее время создания заметки ≤ 60 секунд"),
    (YELLOW, "Безошибочность",   "Количество критических ошибок на задачу ≤ 1"),
    (RED,    "Удовлетворённость","Средняя оценка по шкале SUS ≥ 70 из 100"),
]
for i, (color, title, desc) in enumerate(goals):
    y = 0.5 + i * 1.5
    add_rect(sl, 3.7, y, 0.08, 1.1, fill=color)
    add_rect(sl, 3.85, y, 9.0, 1.1, fill=RGBColor(0xF9,0xFA,0xFB))
    add_text(sl, title, 4.0, y+0.08, 4.0, 0.4, size=15, bold=True, color=color)
    add_text(sl, desc,  4.0, y+0.55, 8.7, 0.5, size=13, color=DARK)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 5 — Участники
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Участники\nтестирования", "5 человек, целевая аудитория")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

add_text(sl, "Профили участников", 3.7, 0.3, 9.0, 0.5,
         size=18, bold=True, color=DARK)

participants = [
    ("П1", "Менеджер проекта", "28 лет", "Высокая", "Ведёт записи в блокноте"),
    ("П2", "Аналитик данных",  "34 лет", "Средняя", "Использует Notion"),
    ("П3", "Студент МВА",      "25 лет", "Высокая", "Активный пользователь смартфона"),
    ("П4", "HR-специалист",    "41 лет", "Низкая",  "Ведёт журналы совещаний в Word"),
    ("П5", "Руководитель отдела","52 лет","Низкая", "Предпочитает бумажные заметки"),
]

cols = ["ID", "Роль", "Возраст", "Техн. грамотность", "Текущий инструмент"]
widths = [0.5, 2.2, 0.85, 1.85, 3.4]

table_row(sl, cols, 3.7, 1.0, widths,
          bg=PRIMARY, fg=WHITE, bold=True, size=12)
for i, row in enumerate(participants):
    bg = LIGHT_BG if i % 2 == 0 else WHITE
    table_row(sl, row, 3.7, 1.45 + i*0.48, widths, bg=bg, size=12)

add_text(sl, "Критерии отбора:", 3.7, 4.0, 9.0, 0.4, size=14, bold=True, color=DARK)
dot_bullet(sl, [
    "Работают с текстовыми заметками ≥ 3 раз в неделю",
    "Используют Android-смартфон как основное рабочее устройство",
    "Разный уровень технической грамотности для охвата аудитории",
], 3.8, 4.5, size=13)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 6 — Методология
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Методология", "Методы и инструменты")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

methods = [
    ("🎯", "Модерируемое\nтестирование",
     "Исследователь присутствует при тестировании,\nзадаёт уточняющие вопросы"),
    ("🤔", "Метод «мышления\nвслух»",
     "Участник озвучивает свои мысли и ощущения\nв процессе работы с приложением"),
    ("📋", "Опросник SUS",
     "System Usability Scale — стандартная шкала\nоценки удобства (0–100 баллов)"),
    ("⏱", "Хронометраж\nзадач",
     "Измерение времени выполнения каждой\nзадачи секундомером"),
]
for i, (icon, title, desc) in enumerate(methods):
    x = 3.7 + (i % 2) * 4.8
    y = 0.5 + (i // 2) * 2.8
    add_rect(sl, x, y, 4.55, 2.4, fill=LIGHT_BG)
    add_text(sl, icon,  x+0.15, y+0.1, 0.7, 0.7, size=28, color=PRIMARY)
    add_text(sl, title, x+0.9,  y+0.15, 3.5, 0.7, size=14, bold=True, color=DARK)
    add_text(sl, desc,  x+0.15, y+1.0,  4.2, 1.2, size=12, color=DARK)

add_text(sl, "Инструменты: Android-эмулятор AVD · Секундомер · Форма наблюдения · Google Forms (SUS)",
         3.7, 6.85, 9.5, 0.45, size=11, color=GRAY)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 7 — Сценарий тестирования
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Сценарий\nтестирования", "8 задач, ~40 минут")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

tasks = [
    ("З1", "Создать заметку",          "Создать заметку «Планёрка по проекту» типа Совещание с тегами"),
    ("З2", "Найти заметку по тегу",    "Найти только что созданную заметку через строку поиска"),
    ("З3", "Отредактировать заметку",  "Изменить содержание и добавить новый тег"),
    ("З4", "Применить фильтр",         "Отфильтровать заметки по типу «Задача»"),
    ("З5", "Переключить хранилище",    "Переключиться с SQLite на файловую систему"),
    ("З6", "Экспортировать заметки",   "Сохранить все заметки через диалог «Поделиться»"),
    ("З7", "Импортировать файл",       "Загрузить ранее экспортированный JSON-файл"),
    ("З8", "Удалить заметку",          "Удалить созданную заметку с подтверждением"),
]

cols = ["№", "Задача", "Описание"]
widths = [0.5, 2.5, 6.3]
table_row(sl, cols, 3.7, 0.4, widths, bg=PRIMARY, fg=WHITE, bold=True, size=12)
for i, row in enumerate(tasks):
    bg = LIGHT_BG if i % 2 == 0 else WHITE
    table_row(sl, row, 3.7, 0.85 + i*0.73, widths,
              row_h=0.65, bg=bg, size=12)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 8 — Результаты: сводная таблица
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Результаты", "Сводная таблица по задачам")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

add_text(sl, "Выполнение задач участниками", 3.7, 0.25, 9.0, 0.45,
         size=18, bold=True, color=DARK)

cols = ["Задача", "Выполн.\n(%)", "Ср. время\n(сек)", "Ошибок", "Сложность"]
widths = [2.8, 1.2, 1.4, 1.0, 3.1]
table_row(sl, cols, 3.7, 0.85, widths, bg=PRIMARY, fg=WHITE, bold=True, size=11)

data = [
    ("З1 Создать заметку",      "100%", "42",  "0", "Низкая   ●○○"),
    ("З2 Найти по тегу",        "100%", "18",  "0", "Низкая   ●○○"),
    ("З3 Редактировать",        "100%", "35",  "1", "Низкая   ●○○"),
    ("З4 Фильтр по типу",        "80%", "28",  "1", "Средняя  ●●○"),
    ("З5 Переключить хранилище", "80%", "55",  "2", "Средняя  ●●○"),
    ("З6 Экспорт",               "60%", "72",  "3", "Высокая  ●●●"),
    ("З7 Импорт файла",          "40%", "98",  "4", "Высокая  ●●●"),
    ("З8 Удалить заметку",      "100%", "22",  "0", "Низкая   ●○○"),
]
for i, row in enumerate(data):
    bg = LIGHT_BG if i % 2 == 0 else WHITE
    table_row(sl, row, 3.7, 1.45 + i*0.61, widths, row_h=0.55, bg=bg, size=11)

add_text(sl, "Средний балл SUS по всем участникам: 74 / 100  (хорошо)",
         3.7, 6.55, 9.0, 0.45, size=13, bold=True, color=GREEN)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 9 — Результаты: ключевые проблемы
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Результаты", "Ключевые проблемы")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

add_text(sl, "Выявленные затруднения", 3.7, 0.25, 9.0, 0.45,
         size=18, bold=True, color=DARK)

problems = [
    (RED,    "Критическая", "З7 — Импорт файла",
     "3 из 5 участников не нашли кнопку импорта (↓). Иконка неинтуитивна,\n"
     "пользователи ожидали найти функцию в меню."),
    (RED,    "Критическая", "З6 — Экспорт",
     "2 из 5 участников не поняли разницу между ↑ и 🗄. Путали\n"
     "экспорт с переключением хранилища."),
    (YELLOW, "Средняя",     "З5 — Переключение хранилища",
     "П4 и П5 (низкая техн. грамотность) не поняли разницу между\n"
     "SQLite и файловой системой из описания в меню."),
    (YELLOW, "Средняя",     "З4 — Фильтры",
     "П5 не заметил горизонтальную прокрутку фильтров на первом экране,\n"
     "ожидал выпадающее меню."),
    (GREEN,  "Низкая",      "З3 — Редактирование тегов",
     "1 участник не догадался что теги вводятся через запятую —\n"
     "ожидал кнопку «Добавить тег»."),
]

for i, (color, severity, task, desc) in enumerate(problems):
    y = 0.85 + i * 1.2
    add_rect(sl, 3.7, y, 0.08, 1.0, fill=color)
    add_rect(sl, 3.85, y, 8.98, 1.0, fill=RGBColor(0xF9,0xFA,0xFB))
    colored_badge(sl, severity, 4.0, y+0.07, w=1.4, h=0.3,
                  bg=color, fg=WHITE, size=10)
    add_text(sl, task, 5.55, y+0.07, 7.0, 0.3, size=12, bold=True, color=DARK)
    add_text(sl, desc, 4.0, y+0.5, 8.7, 0.5, size=11, color=DARK)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 10 — Положительные стороны
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Результаты", "Положительные стороны")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

add_text(sl, "Что работает хорошо", 3.7, 0.25, 9.0, 0.45,
         size=18, bold=True, color=DARK)

positives = [
    ("✅", "Создание заметки",
     "Все 5 участников создали заметку за первую попытку без подсказок (ср. 42 сек)"),
    ("✅", "Поиск",
     "Строка поиска очевидна и мгновенно реагирует — высокая оценка от всех участников"),
    ("✅", "Удаление с подтверждением",
     "Диалог подтверждения оценён положительно — «защита от случайного удаления»"),
    ("✅", "Карточки заметок",
     "Дизайн карточек с бейджем типа и датой — участники быстро ориентируются в списке"),
    ("✅", "Валидация заголовка",
     "Сообщение об ошибке при пустом заголовке воспринято как полезная подсказка"),
]

for i, (icon, title, desc) in enumerate(positives):
    y = 0.85 + i * 1.15
    add_rect(sl, 3.7, y, 9.3, 1.0, fill=RGBColor(0xF0,0xFD,0xF4))
    add_text(sl, icon,  3.85, y+0.25, 0.5, 0.5, size=18, color=GREEN)
    add_text(sl, title, 4.4, y+0.08, 4.0, 0.4, size=14, bold=True, color=DARK)
    add_text(sl, desc,  4.4, y+0.55, 8.4, 0.4, size=12, color=GRAY)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 11 — Рекомендации
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
header_bar(sl, "Рекомендации", "Приоритеты доработки")
add_rect(sl, 3.5, 0, 9.83, 7.5, fill=WHITE)

add_text(sl, "Предложения по улучшению продукта", 3.7, 0.25, 9.0, 0.45,
         size=18, bold=True, color=DARK)

recs = [
    (RED, "P1", "Переименовать кнопки экспорта/импорта",
     "Заменить иконки ↑↓ на текстовые кнопки «Экспорт» / «Импорт» или добавить подписи\n"
     "под иконками. Это устранит критические ошибки у 60% участников."),
    (RED, "P1", "Добавить обучающий экран (onboarding)",
     "Короткий тур (2–3 экрана) при первом запуске с объяснением\n"
     "хранилищ, экспорта и фильтров."),
    (YELLOW, "P2", "Упростить объяснение хранилищ",
     "В меню хранилища добавить понятное сравнение: «для работы оффлайн» (SQLite)\n"
     "vs «для обмена файлами» (JSON), убрать технические термины."),
    (YELLOW, "P2", "Улучшить видимость фильтров",
     "Добавить визуальную подсказку о горизонтальной прокрутке (стрелка или градиент).\n"
     "Рассмотреть перенос фильтров в выпадающее меню."),
    (GREEN, "P3", "Интерфейс добавления тегов",
     "Добавить кнопку «+ тег» вместо пустого поля с подсказкой.\n"
     "Теги отображать как чипы с крестиком для удаления."),
]

for i, (color, pri, title, desc) in enumerate(recs):
    y = 0.85 + i * 1.23
    colored_badge(sl, pri, 3.75, y+0.08, w=0.45, h=0.35, bg=color, size=11)
    add_text(sl, title, 4.3, y+0.08, 8.6, 0.35, size=13, bold=True, color=DARK)
    add_text(sl, desc,  3.75, y+0.55, 9.15, 0.62, size=11, color=DARK)


# ═══════════════════════════════════════════════════════════════════════════════
# Слайд 12 — Заключение
# ═══════════════════════════════════════════════════════════════════════════════
sl = prs.slides.add_slide(BLANK)
add_rect(sl, 0, 0, 13.33, 7.5, fill=DARK)
add_rect(sl, 0, 0, 13.33, 0.08, fill=PRIMARY)
add_rect(sl, 0, 7.42, 13.33, 0.08, fill=PRIMARY)

add_text(sl, "Заключение", 1.0, 0.5, 11.0, 0.9,
         size=36, bold=True, color=WHITE, align=PP_ALIGN.CENTER)

metrics = [
    ("74/100", "SUS Score\n(хорошо)", GREEN),
    ("85%",    "Среднее выполнение\nзадач", PRIMARY),
    ("2",      "Критических\nпроблемы", RED),
    ("5",      "Рекомендаций\nпо улучшению", YELLOW),
]
for i, (val, label, color) in enumerate(metrics):
    x = 0.8 + i * 3.0
    add_rect(sl, x, 1.7, 2.6, 2.0, fill=RGBColor(0x2D,0x2D,0x44))
    add_text(sl, val,   x, 1.85, 2.6, 0.9,
             size=36, bold=True, color=color, align=PP_ALIGN.CENTER)
    add_text(sl, label, x, 2.8, 2.6, 0.8,
             size=12, color=WHITE, align=PP_ALIGN.CENTER)

add_text(sl, "Выводы", 1.0, 4.0, 11.0, 0.45,
         size=18, bold=True, color=PRIMARY, align=PP_ALIGN.LEFT)

conclusions = [
    "Приложение получило оценку SUS 74/100 — выше порога «хорошо» (70)",
    "Базовые функции (создание, поиск, удаление) интуитивны и не вызывают затруднений",
    "Функции экспорта и импорта требуют доработки — выявлены критические проблемы UX",
    "После внедрения рекомендаций ожидается рост SUS до 82–85 и повышение успешности до 95%",
]
for i, c in enumerate(conclusions):
    add_text(sl, f"• {c}", 1.0, 4.55 + i*0.62, 11.0, 0.55,
             size=13, color=WHITE)

add_text(sl, "Производственная практика · Кейс-задача №4 · 2026",
         1.0, 7.05, 11.0, 0.35, size=10, color=GRAY, align=PP_ALIGN.CENTER)


# ── Сохранение ────────────────────────────────────────────────────────────────
out = r"c:\Users\mne65\praktika\case4_flutter\docs\usability_testing_noteflow.pptx"
prs.save(out)
print(f"Saved: {out}")
