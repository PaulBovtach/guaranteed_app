"""Generator for Laboratory Report 6 (.docx): Firestore + Supabase Storage."""

import re
from pathlib import Path

from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_BREAK
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import nsdecls, qn
from docx.shared import Cm, Pt, RGBColor

ROOT = Path(__file__).resolve().parents[2]
APP = ROOT / "guaranteed_app"
SHOTS = ROOT / "lab6" / "screenshots"
OUT = ROOT / "lab6" / "Бовтач_Павло_ЛР6.docx"

fig_no = 0


# ---------- formatting helpers ----------
def set_run(run, size=14, bold=False, italic=False, font="Times New Roman", color=None):
    run.font.name = font
    run._element.rPr.rFonts.set(qn("w:eastAsia"), font)
    run.font.size = Pt(size)
    run.bold = bold
    run.italic = italic
    if color:
        run.font.color.rgb = color
    return run


def body(doc, text="", *, bold=False, italic=False, indent=True, align=WD_ALIGN_PARAGRAPH.JUSTIFY):
    p = doc.add_paragraph()
    p.alignment = align
    pf = p.paragraph_format
    pf.first_line_indent = Cm(1) if indent else Cm(0)
    pf.line_spacing = 1.25
    pf.space_before = Pt(0)
    pf.space_after = Pt(0)
    # **bold** inline markup
    for i, part in enumerate(re.split(r"\*\*(.+?)\*\*", text)):
        if part:
            set_run(p.add_run(part), 14, bold=bold or i % 2 == 1, italic=italic)
    return p


def bullets(doc, items):
    for item in items:
        body(doc, f"– {item}", align=WD_ALIGN_PARAGRAPH.LEFT)


def heading(doc, text, level=1):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pf = p.paragraph_format
    pf.first_line_indent = Cm(0)
    pf.line_spacing = 1.25
    pf.space_before = Pt(12 if level == 1 else 8)
    pf.space_after = Pt(6 if level == 1 else 4)
    pf.keep_with_next = True
    set_run(p.add_run(text), 14, bold=True)
    return p


def caption(doc, text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pf = p.paragraph_format
    pf.first_line_indent = Cm(0)
    pf.space_before = Pt(4)
    pf.space_after = Pt(8)
    set_run(p.add_run(text), 12, italic=True)


def next_fig(title):
    global fig_no
    fig_no += 1
    return f"Рис. {fig_no}. {title}"


def code(doc, text, title=None):
    if title:
        body(doc, title, italic=True, indent=False, align=WD_ALIGN_PARAGRAPH.LEFT)
    for line in text.rstrip("\n").split("\n"):
        p = doc.add_paragraph()
        pf = p.paragraph_format
        pf.first_line_indent = Cm(0)
        pf.left_indent = Cm(0.3)
        pf.line_spacing = 1.0
        pf.space_before = pf.space_after = Pt(0)
        p._p.get_or_add_pPr().append(
            parse_xml(f'<w:shd {nsdecls("w")} w:val="clear" w:fill="F5F6F8"/>')
        )
        set_run(p.add_run(line if line else " "), 9, font="Courier New")
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def code_file(doc, rel_path, title=None, start=None, end=None):
    text = (APP / rel_path).read_text(encoding="utf-8")
    if start is not None:
        a = text.index(start)
        b = text.index(end, a) if end else len(text)
        text = text[a:b]
    code(doc, text, title or f"Лістинг файлу {rel_path}:")


def image(doc, name, title, width_cm=6.5):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.keep_with_next = True
    p.add_run().add_picture(str(SHOTS / name), width=Cm(width_cm))
    caption(doc, next_fig(title))


def images_row(doc, items, width_cm=5.2):
    """Several phone screenshots side by side with one caption each."""
    tbl = doc.add_table(rows=2, cols=len(items))
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    for i, (name, title) in enumerate(items):
        pic = tbl.cell(0, i).paragraphs[0]
        pic.alignment = WD_ALIGN_PARAGRAPH.CENTER
        pic.add_run().add_picture(str(SHOTS / name), width=Cm(width_cm))
        cap = tbl.cell(1, i).paragraphs[0]
        cap.alignment = WD_ALIGN_PARAGRAPH.CENTER
        set_run(cap.add_run(next_fig(title)), 11, italic=True)
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def placeholder(doc, what, title, height_cm=6):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = tbl.cell(0, 0)
    cell._tc.get_or_add_tcPr().append(parse_xml(f'<w:shd {nsdecls("w")} w:fill="F2F4F7"/>'))
    cp = cell.paragraphs[0]
    cp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cp.paragraph_format.space_before = Pt(height_cm * 10)
    cp.paragraph_format.space_after = Pt(height_cm * 10)
    set_run(cp.add_run(f"[Вставте скриншот]\n{what}"), 12, bold=True, color=RGBColor(0x47, 0x54, 0x67))
    caption(doc, next_fig(title))


def table(doc, header, rows, widths):
    tbl = doc.add_table(rows=1 + len(rows), cols=len(header))
    tbl.style = "Table Grid"
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    for r, values in enumerate([header] + rows):
        for c, value in enumerate(values):
            cell = tbl.cell(r, c)
            cell.width = Cm(widths[c])
            p = cell.paragraphs[0]
            p.paragraph_format.line_spacing = 1.0
            set_run(p.add_run(value), 12, bold=(r == 0))
    doc.add_paragraph().paragraph_format.space_after = Pt(0)


def add_page_numbers(section):
    p = section.footer.paragraphs[0]
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    run = p.add_run()
    for tag, extra in (("begin", None), (None, "PAGE"), ("end", None)):
        if tag:
            el = OxmlElement("w:fldChar")
            el.set(qn("w:fldCharType"), tag)
        else:
            el = OxmlElement("w:instrText")
            el.set(qn("xml:space"), "preserve")
            el.text = extra
        run._r.append(el)
    set_run(run, 12)


# ---------- report ----------
def build():
    doc = Document()
    normal = doc.styles["Normal"]
    normal.font.name = "Times New Roman"
    normal.font.size = Pt(14)
    normal.paragraph_format.space_after = Pt(0)
    normal.paragraph_format.line_spacing = 1.25
    s = doc.sections[0]
    s.page_width, s.page_height = Cm(21), Cm(29.7)
    s.top_margin = s.bottom_margin = s.left_margin = s.right_margin = Cm(2)
    s.different_first_page_header_footer = True
    add_page_numbers(s)

    # Title page
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(p.add_run(
        "МІНІСТЕРСТВО ОСВІТИ І НАУКИ УКРАЇНИ\nНАЦІОНАЛЬНИЙ УНІВЕРСИТЕТ \"ЛЬВІВСЬКА ПОЛІТЕХНІКА\"\n"
        "Інститут комп'ютерних наук та інформаційних технологій\nКафедра програмного забезпечення"), 13, bold=True)
    for _ in range(5):
        doc.add_paragraph()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(p.add_run("ЗВІТ\n"), 16, bold=True)
    set_run(p.add_run("до лабораторної роботи № 6\n"), 14, bold=True)
    set_run(p.add_run("З дисципліни: «Кросплатформне програмування»\n"), 13)
    set_run(p.add_run("На тему: «Синхронізація даних із хмарним сховищем. Робота з файлами та медіа»"), 14, bold=True)
    for _ in range(3):
        doc.add_paragraph()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    set_run(p.add_run(
        "Лектор:\nст. викл. каф. ПЗ\nУгриновський Б. В.\n\nВиконав:\nстудент гр. ПЗ-34\nБовтач П. І.\n\n"
        "Прийняв:\nасистент каф. ПЗ\nГавдульський Р. І."), 13)
    for _ in range(2):
        doc.add_paragraph()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    set_run(p.add_run("Львів – 2026"), 13)
    doc.add_page_break()

    body(doc, "**Тема роботи:** Синхронізація даних із хмарним сховищем. Робота з файлами та медіа.")
    body(doc, "**Мета роботи:** Навчитись працювати із хмарним сховищем даних Firebase та інструментами "
              "для роботи з файлами й медіаконтентом у застосунках Flutter.")

    heading(doc, "ПОСТАНОВКА ЗАВДАННЯ")
    for t in [
        "1. Сформувати таблицю зі статусами реалізації кожної функціональної вимоги, визначеної в лабораторній роботі №2.",
        "2. Для функціональних вимог без реалізації описати причину та обґрунтування невиконання.",
        "3. Підключити Firestore Database до Firebase-проєкту, додати колекції для об'єктів даних з лабораторної роботи №2. "
        "Відобразити створені колекції та підколекції з описом полів.",
        "4. Налаштувати правила доступу для створених колекцій і відобразити вкладку Rules.",
        "5. Додати пакет для роботи з Cloud Firestore, реалізувати репозиторії та моделі даних. Відобразити код репозиторіїв.",
        "6. Використати оновлені репозиторії для завантаження спискових структур даних, реалізованих у лабораторній роботі №5.",
        "7. Реалізувати створення та редагування записів під керуванням менеджера стану з лабораторної роботи №5. "
        "Відобразити код двох менеджерів стану.",
        "8. Інтегрувати хмарне файлове сховище (Firebase Storage або Supabase Storage), реалізувати завантаження файлів "
        "та отримання посилань через репозиторій і менеджер стану.",
        "9. За наявності інтеграції зі сторонніми REST API описати її та навести приклад коду.",
    ]:
        body(doc, t)

    heading(doc, "ОТРИМАНІ РЕЗУЛЬТАТИ")

    # ---- 1 ----
    heading(doc, "1. Статуси реалізації функціональних вимог", 2)
    body(doc, "У лабораторній роботі №2 для застосунку Guaranteed (облік покупок, чеків і гарантійних термінів) "
              "було визначено сім функціональних вимог. Їхній стан після виконання цієї роботи наведено в таблиці 1.")
    body(doc, "Таблиця 1. Статуси реалізації функціональних вимог", italic=True, indent=False, align=WD_ALIGN_PARAGRAPH.LEFT)
    table(doc, ["№", "Назва вимоги із специфікації", "Статус виконання"], [
        ["FR1", "Реєстрація, авторизація та відновлення пароля", "Виконано в лаб №4"],
        ["FR2", "Керування профілем користувача (ім'я, пароль)", "Виконано в лаб №4; документ профілю у Firestore – лаб №6"],
        ["FR3", "Головний екран зі швидким доступом", "Виконано в лаб №5; дані з Firestore – лаб №6"],
        ["FR4", "CRUD-операції для покупок і гарантій", "Виконано в лаб №6 (Cloud Firestore)"],
        ["FR5", "Робота з медіафайлами (фото чеків, фото профілю)", "Виконано в лаб №6 (Supabase Storage)"],
        ["FR6", "Нагадування про закінчення гарантії (push-сповіщення)", "Частково: екран нагадувань – лаб №5; push не виконано (див. завдання 2)"],
        ["FR7", "Пошук та фільтрація покупок", "Виконано в лаб №5"],
    ], [1.5, 8, 7.5])

    # ---- 2 ----
    heading(doc, "2. Обґрунтування невиконаних вимог", 2)
    bullets(doc, [
        "**FR6 – push-сповіщення про закінчення гарантії.** Надсилання push-повідомлень у визначений день, коли застосунок "
        "закритий, потребує серверного коду: запланованої Cloud Function, яка щодня переглядає колекції purchases, "
        "знаходить гарантії, що спливають, і надсилає повідомлення через Firebase Cloud Messaging. Згідно з пунктом 2a "
        "завдання ця функція належить до винятків. Клієнтську частину вимоги реалізовано: екран Alerts обчислює "
        "терміни на основі даних з Firestore і показує товари, гарантія яких завершується протягом 14 днів.",
    ])

    # ---- 3 ----
    heading(doc, "3. Колекції Cloud Firestore", 2)
    body(doc, "У Firebase Console створено базу даних Cloud Firestore (режим Production, розміщення nam5). Дані кожного "
              "користувача зберігаються в його документі users/{uid}, а покупки – у вкладеній підколекції "
              "users/{uid}/purchases. Така структура ізолює дані користувачів і спрощує правила доступу: шлях документа "
              "вже містить ідентифікатор власника.")
    body(doc, "Таблиця 2. Колекція users (документ профілю)", italic=True, indent=False, align=WD_ALIGN_PARAGRAPH.LEFT)
    table(doc, ["Поле", "Тип", "Опис"], [
        ["(id документа)", "string", "UID користувача з Firebase Auth"],
        ["name", "string", "Ім'я користувача"],
        ["email", "string", "Електронна пошта"],
        ["photoUrl", "string | null", "Публічне посилання на аватар у Supabase Storage"],
        ["updatedAt", "timestamp", "Час останнього оновлення (serverTimestamp)"],
    ], [4, 3.5, 9.5])
    body(doc, "Таблиця 3. Підколекція users/{uid}/purchases", italic=True, indent=False, align=WD_ALIGN_PARAGRAPH.LEFT)
    table(doc, ["Поле", "Тип", "Опис"], [
        ["(id документа)", "string", "Автоматично згенерований ідентифікатор покупки"],
        ["name", "string", "Назва товару (не менше 2 символів)"],
        ["store", "string", "Магазин"],
        ["price", "number", "Ціна (≥ 0)"],
        ["category", "string", "Категорія: electronics, phones, audio, appliances, home, furniture"],
        ["purchaseDate", "timestamp", "Дата покупки"],
        ["warrantyMonths", "int", "Тривалість гарантії, місяців (1–240)"],
        ["expirationDate", "timestamp", "Дата завершення гарантії (обчислюється)"],
        ["receiptUrl", "string | null", "Публічне посилання на фото чека в Supabase Storage"],
        ["createdAt / updatedAt", "timestamp", "Час створення та оновлення (serverTimestamp)"],
    ], [4, 3.5, 9.5])
    image(doc, "09_firestore_data.png",
          "Документ профілю в колекції users і підколекція purchases у Firestore", width_cm=16.5)

    # ---- 4 ----
    heading(doc, "4. Правила доступу Firestore", 2)
    body(doc, "Правила дозволяють користувачу читати й змінювати лише власний документ профілю та власні покупки. "
              "Під час створення й оновлення покупки сервер додатково перевіряє типи й діапазони полів, тому "
              "некоректні дані не потраплять у базу навіть в обхід валідації форми. Доступ до всіх інших шляхів закрито. "
              "Правила зберігаються у файлі firestore.rules і розгортаються командою firebase deploy --only firestore:rules.")
    code_file(doc, "firestore.rules", "Лістинг файлу firestore.rules:")
    image(doc, "06_firestore_rules.png", "Вкладка Rules із правилами доступу", width_cm=16.5)

    # ---- 5 ----
    heading(doc, "5. Моделі даних і репозиторії Cloud Firestore", 2)
    body(doc, "До проєкту додано пакет cloud_firestore (flutter pub add cloud_firestore). Модель Purchase доповнено "
              "фабрикою fromFirestore та методом toFirestore. Дати зберігаються як Timestamp, категорія – як назва "
              "значення enum.")
    code_file(doc, "lib/core/models/purchase.dart", "Модель Purchase – серіалізація для Firestore (lib/core/models/purchase.dart):",
              start="  /// Firestore document -> model")
    body(doc, "Інтерфейс PurchaseRepository отримав метод watchAll(), що повертає Stream зі списком покупок. "
              "FirestorePurchaseRepository працює з підколекцією поточного користувача, а MockPurchaseRepository з "
              "лабораторної роботи №5 залишився для модульних тестів.")
    code_file(doc, "lib/core/repositories/purchase_repository.dart",
              "Лістинг lib/core/repositories/purchase_repository.dart (інтерфейс і реалізація Firestore):",
              end="/// In-memory mock")
    code_file(doc, "lib/core/repositories/user_repository.dart",
              "Лістинг lib/core/repositories/user_repository.dart (документ профілю users/{uid}):")

    # ---- 6 ----
    heading(doc, "6. Завантаження списків через репозиторій", 2)
    body(doc, "Репозиторії реєструються через RepositoryProvider у корені застосунку. Замість тестового "
              "MockPurchaseRepository тепер використовується FirestorePurchaseRepository.")
    code_file(doc, "lib/app.dart", "Реєстрація репозиторіїв (lib/app.dart):",
              start="    return MultiRepositoryProvider(", end="      child: BlocProvider(")
    body(doc, "PurchasesBloc на подію PurchasesRequested підписується на потік watchAll() за допомогою emit.forEach. "
              "Тому будь-яке створення, редагування чи видалення документа, зокрема з іншого пристрою, одразу "
              "відображається у списку, на екрані деталей і на екрані нагадувань.")
    code_file(doc, "lib/features/purchases/bloc/purchases_bloc.dart",
              "Підписка на Firestore у PurchasesBloc (lib/features/purchases/bloc/purchases_bloc.dart):",
              start="class PurchasesBloc", end="  Future<void> _onDeleted(")
    images_row(doc, [("01_list.png", "Список покупок з Firestore"),
                     ("03_details.png", "Деталі покупки з фото чека")])

    # ---- 7 ----
    heading(doc, "7. Створення та редагування записів (BLoC)", 2)
    body(doc, "Як і в лабораторній роботі №5, для керування станом використано flutter_bloc. Операції створення й "
              "редагування винесено з PurchasesBloc в окремі блоки зі своїми подіями та станами:")
    bullets(doc, [
        "CreatePurchaseBloc: подія CreatePurchaseSubmitted; стани PurchaseCreateInitialState, PurchaseCreatingState, "
        "PurchaseCreateSuccessState, PurchaseCreateErrorState;",
        "UpdatePurchaseBloc: подія UpdatePurchaseSubmitted; стани PurchaseUpdateInitialState, PurchaseUpdatingState, "
        "PurchaseUpdateSuccessState, PurchaseUpdateErrorState.",
    ])
    code_file(doc, "lib/features/purchases/bloc/create_purchase_bloc.dart",
              "Лістинг lib/features/purchases/bloc/create_purchase_bloc.dart:")
    code_file(doc, "lib/features/purchases/bloc/update_purchase_bloc.dart",
              "Лістинг lib/features/purchases/bloc/update_purchase_bloc.dart:")
    body(doc, "Екран PurchaseFormScreen створює обидва блоки через MultiBlocProvider. Залежно від режиму він надсилає "
              "відповідну подію, а MultiBlocListener закриває екран після успіху або показує SnackBar у разі помилки. "
              "Поки триває збереження, кнопка Save замінюється індикатором.")
    code_file(doc, "lib/features/purchases/purchase_form_screen.dart",
              "Використання блоків у формі (lib/features/purchases/purchase_form_screen.dart):",
              start="  void _save() {", end="      child: Scaffold(")

    # ---- 8 ----
    heading(doc, "8. Хмарне файлове сховище Supabase Storage", 2)
    body(doc, "Для зберігання фото чеків і аватарів обрано Supabase Storage. У проєкті Supabase створено публічний "
              "bucket media з обмеженням розміру файлу 5 МБ і дозволеними типами image/jpeg, image/png, image/heic, "
              "image/webp. Файли розкладаються за папками receipts/{uid}/ і avatars/{uid}/. Автентифікація в застосунку "
              "виконується через Firebase Auth, тому політики Storage застосовано до ролей anon та authenticated: читання "
              "дозволене для всього bucket, а завантаження, заміна й видалення – лише в папках receipts та avatars. "
              "Для навчального проєкту такий рівень доступу допустимий.")
    code(doc, """insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('media', 'media', true, 5242880,
        array['image/jpeg','image/png','image/heic','image/webp']);

create policy "media: upload to receipts and avatars"
on storage.objects for insert to anon, authenticated
with check (bucket_id = 'media'
  and (storage.foldername(name))[1] in ('receipts','avatars'));

create policy "media: replace own folders"
on storage.objects for update to anon, authenticated
using (bucket_id = 'media'
  and (storage.foldername(name))[1] in ('receipts','avatars'));

create policy "media: delete from folders"
on storage.objects for delete to anon, authenticated
using (bucket_id = 'media'
  and (storage.foldername(name))[1] in ('receipts','avatars'));

create policy "media: read"
on storage.objects for select to anon, authenticated
using (bucket_id = 'media');""", "Налаштування bucket і політик доступу (SQL-міграція Supabase):")
    image(doc, "07_supabase_bucket.png", "Bucket media у Supabase Storage", width_cm=16.5)
    image(doc, "08_supabase_policies.png", "Політики доступу Storage Policies", width_cm=16.5)
    body(doc, "У застосунку підключено пакети supabase_flutter та image_picker. Supabase ініціалізується в main.dart "
              "публічним (publishable) ключем. Взаємодію зі сховищем інкапсульовано в StorageRepository.")
    code_file(doc, "lib/core/repositories/storage_repository.dart",
              "Лістинг lib/core/repositories/storage_repository.dart:")
    body(doc, "UploadCubit вибирає зображення з галереї чи камери, завантажує його через репозиторій і повертає "
              "публічне посилання у стані UploadSuccess. У формі покупки отримане посилання записується в поле "
              "receiptUrl документа Firestore. Для аватара ProfileCubit.uploadPhoto завантажує файл у папку avatars, "
              "після чого зберігає посилання у Firebase Auth (photoURL) та в документі users/{uid}.")
    code_file(doc, "lib/features/upload/upload_cubit.dart", "Лістинг lib/features/upload/upload_cubit.dart:")
    code_file(doc, "lib/features/profile/cubit/profile_cubit.dart",
              "Завантаження аватара в ProfileCubit (lib/features/profile/cubit/profile_cubit.dart):",
              start="  /// Picks a photo, uploads it", end="  Future<void> load()")
    images_row(doc, [("02_edit_receipt.png", "Форма з прев'ю завантаженого чека"),
                     ("04_avatar_sheet.png", "Вибір фото профілю"),
                     ("05_profile_avatar.png", "Аватар із Supabase Storage")], width_cm=4.9)

    # ---- 9 ----
    heading(doc, "9. Інтеграція зі сторонніми REST API", 2)
    body(doc, "Застосунок Guaranteed не використовує сторонніх REST API: дані зберігаються в Cloud Firestore, файли – у "
              "Supabase Storage, а звернення до обох сервісів виконуються через їхні офіційні SDK. Тому завдання 9 "
              "пропущено згідно з умовою.")

    # ---- conclusions ----
    heading(doc, "ВИСНОВКИ")
    for t in [
        "1. Складено таблицю статусів функціональних вимог з лабораторної роботи №2. Шість вимог реалізовано повністю. "
        "Вимога FR6 виконана частково: push-сповіщення потребують серверних Cloud Functions і належать до дозволених винятків.",
        "2. Підключено Cloud Firestore і спроєктовано структуру users/{uid} із підколекцією purchases. Правила безпеки "
        "надають доступ лише власнику даних і перевіряють поля документів на сервері.",
        "3. Реалізовано FirestorePurchaseRepository і FirestoreUserRepository. Списки покупок завантажуються через Stream, "
        "тож зміни в базі одразу з'являються в інтерфейсі.",
        "4. Створення й редагування записів винесено в окремі CreatePurchaseBloc та UpdatePurchaseBloc із явними станами "
        "завантаження, успіху та помилки. Модульні тести підтверджують коректність їхньої роботи.",
        "5. Інтегровано Supabase Storage: фото чеків і аватари завантажуються через StorageRepository та UploadCubit, а "
        "посилання на них зберігаються у Firestore. Весь сценарій перевірено в симуляторі iPhone 16: реєстрацію, "
        "створення покупки з фото чека та зміну аватара.",
    ]:
        body(doc, t)

    OUT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(OUT)
    print(f"Saved: {OUT} (figures: {fig_no})")


if __name__ == "__main__":
    build()
