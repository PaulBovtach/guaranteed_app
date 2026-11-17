"""Generator for Laboratory Report 4 (.docx) according to Lviv Polytechnic requirements."""

import os
from pathlib import Path

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement, parse_xml
from docx.oxml.ns import qn, nsdecls
from docx.shared import Cm, Pt, RGBColor

ROOT = Path("/Users/pbovtach/Desktop/University/Кросплатформенне програмування (Гавдульський)")
OUT_LAB4 = ROOT / "lab4" / "Бовтач_Павло_ЛР4.docx"
OUT_APP = ROOT / "guaranteed_app" / "report" / "Бовтач_Павло_ЛР4.docx"

def set_cell_background(cell, fill_hex="F8F9FA"):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = parse_xml(f'<w:shd {nsdecls("w")} w:fill="{fill_hex}"/>')
    tcPr.append(shd)

def set_cell_border(cell, color="CCCCCC", sz="12", val="single"):
    tcPr = cell._tc.get_or_add_tcPr()
    borders = parse_xml(
        f'<w:tcBorders {nsdecls("w")}>\n'
        f'  <w:top w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>\n'
        f'  <w:left w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>\n'
        f'  <w:bottom w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>\n'
        f'  <w:right w:val="{val}" w:sz="{sz}" w:space="0" w:color="{color}"/>\n'
        f'</w:tcBorders>'
    )
    tcPr.append(borders)

def set_run(run, size=14, bold=False, italic=False, font="Times New Roman", color=None):
    run.font.name = font
    run.font.size = Pt(size)
    run.bold = bold
    run.italic = italic
    if color:
        run.font.color.rgb = color
    return run

def p_body(doc, text="", *, align=WD_ALIGN_PARAGRAPH.JUSTIFY, first_line=True, space_after=0, bold=False, italic=False):
    p = doc.add_paragraph()
    p.alignment = align
    p.paragraph_format.first_line_indent = Cm(1) if first_line else Cm(0)
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(space_after)
    set_run(p.add_run(text), 14, bold=bold, italic=italic)
    return p

def p_heading(doc, text, *, level=1):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER if level == 1 else WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.space_before = Pt(14 if level == 1 else 10)
    p.paragraph_format.space_after = Pt(8 if level == 1 else 4)
    p.paragraph_format.line_spacing = 1.25
    set_run(p.add_run(text), 14, bold=True)
    return p

def p_caption(doc, text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(8)
    p.paragraph_format.line_spacing = 1.15
    set_run(p.add_run(text), 12, italic=True)
    return p

def p_code(doc, code_text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(0.6)
    p.paragraph_format.right_indent = Cm(0.2)
    p.paragraph_format.line_spacing = 1.0
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(4)
    r = p.add_run(code_text)
    set_run(r, 9.5, font="Courier New")
    return p

def screenshot_placeholder(doc, label_text, fig_caption, height_cm=7.5):
    tbl = doc.add_table(rows=1, cols=1)
    tbl.alignment = WD_TABLE_ALIGNMENT.CENTER
    cell = tbl.cell(0, 0)
    cell.width = Cm(15.5)
    set_cell_background(cell, "F2F4F7")
    set_cell_border(cell, color="9AA4B2", sz="8", val="dashed")
    
    cp = cell.paragraphs[0]
    cp.alignment = WD_ALIGN_PARAGRAPH.CENTER
    cp.paragraph_format.space_before = Pt(round(height_cm * 10))
    cp.paragraph_format.space_after = Pt(round(height_cm * 10))
    r = cp.add_run(f"📷 [Вставте скриншот сюди]\n{label_text}")
    set_run(r, 12, bold=True, color=RGBColor(0x47, 0x54, 0x67))
    
    p_caption(doc, fig_caption)

def build_report():
    doc = Document()
    
    # Margins: 2 cm all sides
    for s in doc.sections:
        s.top_margin = Cm(2)
        s.bottom_margin = Cm(2)
        s.left_margin = Cm(2)
        s.right_margin = Cm(2)
        s.page_width = Cm(21)
        s.page_height = Cm(29.7)
        # Header / footer unlinking
        s.different_first_page_header_footer = True
        
    # --- TITLE PAGE ---
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.line_spacing = 1.15
    p.paragraph_format.space_after = Pt(2)
    set_run(p.add_run("МІНІСТЕРСТВО ОСВІТИ І НАУКИ УКРАЇНИ\nНАЦІОНАЛЬНИЙ УНІВЕРСИТЕТ \"ЛЬВІВСЬКА ПОЛІТЕХНІКА\"\nІнститут комп'ютерних наук та інформаційних технологій\nКафедра програмного забезпечення"), 13, bold=True)
    
    for _ in range(7):
        p_blank = doc.add_paragraph()
        p_blank.paragraph_format.space_before = Pt(0)
        p_blank.paragraph_format.space_after = Pt(0)
        
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_after = Pt(4)
    set_run(p.add_run("ЗВІТ\n"), 16, bold=True)
    set_run(p.add_run("до лабораторної роботи № 4\n"), 14, bold=True)
    set_run(p.add_run("З дисципліни: «Кросплатформне програмування»\n"), 13)
    set_run(p.add_run("На тему: «Реалізація автентифікації та інтеграція з Firebase»"), 14, bold=True)

    for _ in range(6):
        p_blank = doc.add_paragraph()
        p_blank.paragraph_format.space_before = Pt(0)
        p_blank.paragraph_format.space_after = Pt(0)

    p_meta = doc.add_paragraph()
    p_meta.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    p_meta.paragraph_format.line_spacing = 1.2
    p_meta.paragraph_format.space_after = Pt(0)
    set_run(p_meta.add_run("Лектор:\nст. викл. каф. ПЗ\nУгриновський Б. В.\n\nВиконав:\nстудент гр. ПЗ-34\nБовтач П. І.\n\nПрийняв:\nасистент каф. ПЗ\nГавдульський Р. І.\n"), 13)

    for _ in range(4):
        p_blank = doc.add_paragraph()
        p_blank.paragraph_format.space_before = Pt(0)
        p_blank.paragraph_format.space_after = Pt(0)

    p_city = doc.add_paragraph()
    p_city.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p_city.paragraph_format.space_after = Pt(0)
    set_run(p_city.add_run("Львів – 2026"), 13)

    doc.add_page_break()

    # --- BODY ---
    p_body(doc, "Тема роботи: Реалізація автентифікації та інтеграція з Firebase.", bold=True)
    p_body(doc, "Мета роботи: Навчитися інтегрувати Firebase у Flutter-застосунок та реалізовувати автентифікацію користувачів.", bold=True)
    
    p_heading(doc, "ПОСТАНОВКА ЗАВДАННЯ")
    p_body(doc, "1. Виконати інтеграцію Firebase Analytics. У звіті відобразити сторінку аналітики Firebase для свого проєкту.")
    p_body(doc, "2. Виконати інтеграцію Firebase Crashlytics. Згенерувати помилку, яка відобразиться у Firebase Crashlytics. У звіті відобразити сторінку звіту про помилки Firebase для свого проєкту.")
    p_body(doc, "3. Налаштувати вхід через Firebase Auth відповідно до вимог, що були визначені у результаті виконання лабораторної роботи №2 (обов'язково основний метод email/password). У звіті відобразити сторінку із налаштованими способами авторизації для свого проєкту.")
    p_body(doc, "4. Зробити програмну реалізацію бізнес-логіки та взаємодії із Firebase Auth відповідно до функціональних вимог: реєстрація та авторизація з можливістю відновлення пароля через електронну пошту; керування профілем користувача із можливістю заміни пароля та вибору фотографії профілю за HTTPS-посиланнями. Винести реалізацію взаємодії з Firebase в окремий клас AuthRepository. Відобразити код репозиторію та приклад виклику в інтерфейсі.")
    p_body(doc, "5. Додати валідацію полів даних через Form для екранів реєстрації та входу. Відобразити код форми для екрана реєстрації.")
    p_body(doc, "6. Відобразити у звіті зміст файлу main.dart після усіх змін.")
    p_body(doc, "7. Відобразити у звіті структуру проєкту після усіх змін.")
    p_body(doc, "8. Надати ґрунтовні відповіді на контрольні питання для самоперевірки.")

    p_heading(doc, "ОТРИМАНІ РЕЗУЛЬТАТИ")

    # 1. Firebase Analytics
    p_heading(doc, "1. Інтеграція Firebase Analytics", level=2)
    p_body(doc, "Для інтеграції аналітики у проєкт Guaranteed було підключено офіційний пакет firebase_analytics. У структурі проєкту створено сервісний клас-одинак AnalyticsService (фасад), що інкапсулює виклики SDK та надає спостерігач переходів FirebaseAnalyticsObserver для маршрутизатора MaterialApp. Було реалізовано автоматичне логування перегляду екранів (LoginScreen, SignUpScreen, ForgotPasswordScreen, ChangePasswordScreen), подій авторизації (logLogin), створення акаунта (logSignUp), запитів відновлення пароля (password_reset_requested) та оновлення профілю.")
    screenshot_placeholder(doc, "Скриншот панелі Firebase Analytics (Dashboard або Events)", "Рис. 1. Панель аналітики Firebase Analytics у проєкті Guaranteed")

    # 2. Firebase Crashlytics
    p_heading(doc, "2. Інтеграція Firebase Crashlytics", level=2)
    p_body(doc, "Для забезпечення стабільності та моніторингу помилок у застосунок інтегровано пакет firebase_crashlytics. У файлі main.dart налаштовано глобальні обробники для перехоплення фатальних помилок Flutter-фреймворку (FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError) та асинхронних винятків кореневого ізоляту (PlatformDispatcher.instance.onError).")
    p_body(doc, "У класі CrashlyticsService реалізовано методи recordError() з підтримкою виклику sendUnsentReports() для негайного вивантаження звітів на сервер. На екрані профілю користувача реалізовано тестовий блок діагностики, що дозволяє змоделювати нефатальну помилку (triggerNonFatalTestError) та примусовий аварійний збій (triggerFatalCrash) для верифікації отримання звітів у веб-консолі.")
    screenshot_placeholder(doc, "Скриншот звіту про збої/помилки у консолі Crashlytics", "Рис. 2. Сторінка звітів про аварійні збої та нефатальні помилки Firebase Crashlytics")

    # 3. Firebase Auth Providers
    p_heading(doc, "3. Налаштування способів авторизації Firebase Auth", level=2)
    p_body(doc, "У консолі Firebase у розділі Authentication на вкладці Sign-in method було активовано основний провайдер Email/Password згідно з функціональними вимогами проєкту Guaranteed, розробленими у Лабораторній роботі №2. Цей метод забезпечує захищене збереження хешованих паролів на серверах Google, генерацію JWT токенів доступу (ID token) та підтримку процедури відновлення забутого пароля.")
    screenshot_placeholder(doc, "Скриншот сторінки Sign-in method з увімкненим Email/Password", "Рис. 3. Налаштовані способи авторизації у Firebase Console")

    # 4. AuthRepository
    p_heading(doc, "4. Програмна реалізація бізнес-логіки та взаємодії з Firebase Auth (AuthRepository)", level=2)
    p_body(doc, "Відповідно до принципу розділення відповідальності (Separation of Concerns), усю логіку взаємодії з хмарним бекендом винесено в окремий клас AuthRepository (пакет lib/core/repositories/auth_repository.dart). Репозиторій забезпечує:")
    p_body(doc, "• Реєстрацію (signUp) та вхід (signIn) з прив'язкою ідентифікатора користувача (UID) до сервісів Crashlytics та фіксацією подій в Analytics;\n"
                 "• Відновлення доступу (sendPasswordResetEmail);\n"
                 "• Безпечну зміну пароля (updatePassword) із обов'язковою повторною аутентифікацією поточним паролем через EmailAuthProvider.credential, що усуває критичну помилку requires-recent-login;\n"
                 "• Оновлення даних профілю (updateDisplayName, updatePhotoURL);\n"
                 "• Трансляцію системних кодів помилок Firebase у зрозумілі користувачеві локалізовані повідомлення через типізований клас AuthException;\n"
                 "• Надання реактивного потоку стану сесії (authStateChanges).")
    
    p_body(doc, "Лістинг класу AuthRepository (файл lib/core/repositories/auth_repository.dart):", bold=True)
    with open(ROOT / "guaranteed_app" / "lib" / "core" / "repositories" / "auth_repository.dart", "r", encoding="utf-8") as f:
        auth_repo_code = f.read()
    p_code(doc, auth_repo_code)

    p_body(doc, "Приклад виклику методу AuthRepository в інтерфейсі (обробник входу в login_screen.dart з відображенням стану завантаження, блокуванням кнопки та обробкою помилок):", bold=True)
    login_sample = (
        "Future<void> _logIn() async {\n"
        "  FocusScope.of(context).unfocus();\n"
        "  if (!_formKey.currentState!.validate()) return;\n"
        "\n"
        "  setState(() => _isLoading = true);\n"
        "  try {\n"
        "    final credential = await _authRepository.signIn(\n"
        "      email: _email.text.trim(),\n"
        "      password: _password.text,\n"
        "    );\n"
        "    if (!mounted) return;\n"
        "    final user = credential.user;\n"
        "    Navigator.of(context).pushAndRemoveUntil(\n"
        "      CupertinoPageRoute(\n"
        "        builder: (_) => HomeShell(\n"
        "          name: user?.displayName ?? 'Jordan Doe',\n"
        "          email: user?.email ?? _email.text.trim(),\n"
        "          photoURL: user?.photoURL,\n"
        "        ),\n"
        "      ),\n"
        "      (_) => false,\n"
        "    );\n"
        "  } on AuthException catch (e) {\n"
        "    if (!mounted) return;\n"
        "    ScaffoldMessenger.of(context).showSnackBar(\n"
        "      SnackBar(content: Text(e.message), backgroundColor: AppColors.red),\n"
        "    );\n"
        "  } finally {\n"
        "    if (mounted) setState(() => _isLoading = false);\n"
        "  }\n"
        "}"
    )
    p_code(doc, login_sample)

    p_body(doc, "Відповідно до умов ЛР4, зміну фотографії профілю реалізовано через діалогову шторку (Bottom Sheet) з можливістю вибору зі списку підготовлених HTTPS-зображень або введення власного HTTPS-посилання з попереднім інтерактивним переглядом (Live Preview). Після підтвердження URL передається методу user.updatePhotoURL(photoURL) та зберігається в профілі Firebase Auth.")
    screenshot_placeholder(doc, "Скриншот екрана профілю та вибору фотографії", "Рис. 4. Екран профілю користувача з вибором аватара та діагностикою Crashlytics")
    screenshot_placeholder(doc, "Скриншот екрана зміни пароля", "Рис. 5. Екран зміни пароля з переавтентифікацією")

    # 5. Form validation
    p_heading(doc, "5. Валідація полів даних через Form", level=2)
    p_body(doc, "Для забезпечення надійності введених даних віджет GuaranteedTextField було переведено на використання TextFormField. Віджет підтримує зовнішні валідатори (validator), режими перевірки (autovalidateMode), блокування при активних запитах (enabled: !_isLoading) та відображення повідомлень про помилки у фірмовому стилі.")
    p_body(doc, "На екрані реєстрації реалізовано комплексну клієнтську валідацію:\n"
                 "• Ім'я користувача: обов'язкове поле, мінімум 2 символи;\n"
                 "• Електронна пошта: обов'язкове поле, перевірка коректності синтаксису адреси регулярним виразом ^[\\w-\\.]+@([\\w-]+\\.)+[\\w-]{2,4}$;\n"
                 "• Пароль: обов'язкове поле, довжина не менше 6 символів;\n"
                 "• Підтвердження пароля: обов'язковий точний збіг із введеним паролем.")
    screenshot_placeholder(doc, "Скриншот екрана реєстрації з помилками валідації", "Рис. 6. Валідація полів форми реєстрації при некоректному введенні даних")

    p_body(doc, "Лістинг коду екрана реєстрації з формою та валідацією (файл lib/features/auth/sign_up_screen.dart):", bold=True)
    with open(ROOT / "guaranteed_app" / "lib" / "features" / "auth" / "sign_up_screen.dart", "r", encoding="utf-8") as f:
        signup_code = f.read()
    p_code(doc, signup_code)

    # 6. Main.dart
    p_heading(doc, "6. Зміст файлу main.dart після усіх змін", level=2)
    p_body(doc, "Файл main.dart виконує асинхронну ініціалізацію зв'язування Flutter, сервісів Firebase через DefaultFirebaseOptions.currentPlatform, активує збір аналітики та Crashlytics у Debug-режимі, перехоплює необроблені винятки та відправляє накопичені звіти на сервер.")
    with open(ROOT / "guaranteed_app" / "lib" / "main.dart", "r", encoding="utf-8") as f:
        main_code = f.read()
    p_code(doc, main_code)

    # 7. Project Structure
    p_heading(doc, "7. Структура проєкту після усіх змін", level=2)
    p_body(doc, "Після виконання лабораторної роботи структура каталогу lib/ набула вигляду:")
    project_structure = (
        "guaranteed_app/lib/\n"
        "├── app.dart                          # Головний MaterialApp, тема та AnalyticsObserver\n"
        "├── firebase_options.dart             # Автогенерована FlutterFire конфігурація Firebase\n"
        "├── main.dart                         # Точка входу, ініціалізація Firebase та Crashlytics\n"
        "├── core/\n"
        "│   ├── repositories/\n"
        "│   │   └── auth_repository.dart      # Репозиторій бізнес-логіки Firebase Authentication\n"
        "│   ├── services/\n"
        "│   │   ├── analytics_service.dart    # Фасад для логування подій Firebase Analytics\n"
        "│   │   └── crashlytics_service.dart  # Фасад моніторингу помилок Crashlytics\n"
        "│   ├── theme/\n"
        "│   │   └── app_colors.dart           # Константи кольорів за гайдлайнами iOS\n"
        "│   └── widgets/\n"
        "│       ├── auth_layout.dart          # Базовий шаблон екранів авторизації\n"
        "│       ├── guaranteed_button.dart    # Фірмова кнопка з підтримкою індикатора isLoading\n"
        "│       └── guaranteed_text_field.dart# Віджет введення на базі TextFormField з валідацією\n"
        "├── features/\n"
        "│   ├── auth/\n"
        "│   │   ├── forgot_password_screen.dart# Екран відновлення пароля через email\n"
        "│   │   ├── login_screen.dart          # Екран входу з валідацією форми\n"
        "│   │   └── sign_up_screen.dart        # Екран створення акаунта з валідацією полів\n"
        "│   ├── home/\n"
        "│   │   ├── home_shell.dart            # Навігаційний контейнер (BottomBar)\n"
        "│   │   └── purchases_screen.dart      # Екран списку гарантійних покупок\n"
        "│   └── profile/\n"
        "│       ├── change_password_screen.dart# Екран зміни пароля з переавтентифікацією\n"
        "│       └── profile_screen.dart        # Профіль, вибір аватара та діагностика Crashlytics\n"
        "└── test/\n"
        "    └── validation_and_auth_test.dart  # Набір автоматизованих юніт- та віджет-тестів"
    )
    p_code(doc, project_structure)

    # 8. Questions and answers
    p_heading(doc, "ВІДПОВІДІ НА КОНТРОЛЬНІ ПИТАННЯ ДЛЯ САМОПЕРЕВІРКИ")

    qa_pairs = [
        (
            "1. Що означають складові номера версії MAJOR.MINOR.PATCH?",
            "Відповідно до специфікації SemVer (семантичного версіонування): "
            "MAJOR (мажорна версія) збільшується при внесенні несумісних змін у публічний API (breaking changes); "
            "MINOR (мінорна версія) збільшується при додаванні нової функціональності із збереженням зворотної сумісності; "
            "PATCH (патч-версія) збільшується при внесенні зворотньо сумісних виправлень виявлених помилок."
        ),
        (
            "2. Які діапазони версій задають записи ^1.2.0 та ^0.2.3?",
            "Символ ^ (caret notation) дозволяє автоматичне оновлення до версій без зсуву першої ненульової цифри: "
            "Запис ^1.2.0 еквівалентний діапазону '>=1.2.0 <2.0.0' (дозволені всі новіші випуски в межах гілки 1.x.x, але заборонено перехід на версію 2.0.0). "
            "Для пакетів до релізу 1.0.0 межа суворо вужча: запис ^0.2.3 означає '>=0.2.3 <0.3.0', оскільки у версіях 0.x будь-яка зміна другої цифри може містити ламаючі зміни API."
        ),
        (
            "3. Як у pubspec.yaml зафіксувати точну версію пакета без автооновлень?",
            "Для точної фіксації версії пакета вказують номер версії без будь-яких префіксів чи операторів діапазону (наприклад: 'http: 1.2.0'). Також можна явно використати оператор суворої рівності у лапках (наприклад: 'http: \"==1.2.0\"')."
        ),
        (
            "4. Чим відрізняються команди flutter pub get та flutter pub upgrade?",
            "Команда flutter pub get завантажує залежності з максимальним збереженням зафіксованих у файлі pubspec.lock версій бібліотек (гарантує стабільність робочого оточення між розробниками). "
            "Команда flutter pub upgrade ігнорує обмеження з pubspec.lock та намагається оновити всі прямі й транзитивні пакети до найвищих дозволених правилами у pubspec.yaml версій, після чого перезаписує pubspec.lock."
        ),
        (
            "5. Який офіційний репозиторій є основним джерелом пакетів для Flutter?",
            "Офіційним відкритим реєстром пакетів і плагінів для екосистеми мови Dart та фреймворку Flutter є веб-репозиторій pub.dev, підтримуваний компанією Google."
        ),
        (
            "6. Як підключити локальний пакет із сусідньої директорії?",
            "Для підключення локального модуля у блоці dependencies файлу pubspec.yaml вказують параметр path: "
            "dependencies:\n  my_package:\n    path: ../my_package"
        ),
        (
            "7. Як додати залежність із Git?",
            "Для підключення пакета безпосередньо з Git-сховища використовують секцію git із посиланням на репозиторій та, за потреби, гілку чи тег:\n"
            "dependencies:\n  my_plugin:\n    git:\n      url: https://github.com/user/my_plugin.git\n      ref: main"
        ),
        (
            "8. Для чого використовують платформні канали та як працює взаємодія через MethodChannel?",
            "Платформні канали (Platform Channels) слугують асинхронним мостом між кодом на мові Dart та нативним середовищем операційної системи (Kotlin/Java для Android, Swift/Objective-C для iOS/macOS). "
            "Взаємодія через MethodChannel базується на схемі «виклик методу – відповідь»: у Dart-коді викликається invokeMethod('methodName', arguments), бінарні дані серіалізуються через стандартний кодек (StandardMessageCodec), нативна частина отримує подію через зареєстрований MethodCallHandler, виконує нативні функції ОС і повертає результат (result.success) або помилку (result.error)."
        ),
        (
            "9. Чим відрізняються помилки PlatformException та MissingPluginException?",
            "PlatformException виникає, коли нативна частина плагіна успішно знайшла метод, але під час його виконання в операційній системі сталася помилка (наприклад, відхилено дозвіл на доступ до камери або відсутнє інтернет-з'єднання). "
            "MissingPluginException виникає, коли виклик із Dart звертається до методу каналу, для якого в нативній частині не зареєстровано жодного обробника (часто трапляється при додаванні плагіна без перезапуску застосунку або відсутності реалізації для поточної платформи)."
        ),
        (
            "10. Чому перед підключенням Firebase-плагіна потрібно перевіряти підтримку цільової платформи? Які є альтернативи за відсутності підтримки?",
            "Різні сервіси Firebase мають відмінний рівень готовності офіційних SDK для різних операційних систем (наприклад, Crashlytics підтримує iOS, Android, macOS, але не має офіційної підтримки для Web та Linux). "
            "Якщо плагін не підтримує платформу, спроба виклику призведе до помилок виконання. За відсутності підтримки альтернативами є використання офіційного Firebase REST API (наприклад, firebase_auth_rest для Linux), або перехід на сторонні альтернативні кросплатформні сервіси (Sentry для збору збоїв, Amplitude чи Aptabase для аналітики)."
        ),
        (
            "11. Яку роль відіграють firebase_core, firebase_options.dart і виклик Firebase.initializeApp()?",
            "firebase_core є обов'язковим фундаментом екосистеми FlutterFire, що ініціалізує нативні бібліотеки Firebase. "
            "Файл firebase_options.dart містить типізовані конфігураційні об'єкти FirebaseOptions (ключі API, App ID, Project ID) для кожної платформи, згенеровані утилітою FlutterFire CLI. "
            "Виклик Firebase.initializeApp(options: ...) створює та конфігурує кореневий додаток Firebase ('[DEFAULT]'), без якого жоден інший плагін (Auth, Analytics, Firestore) не зможе функціонувати."
        ),
        (
            "12. Що таке подія та її параметри у Firebase Analytics? Чим автоматично зібрані події відрізняються від подій, які реєструє розробник?",
            "Подія (Event) у Firebase Analytics — це факт здійснення користувачем певної дії у застосунку (натискання кнопки, вхід, перехід на екран). Параметри події — це додаткові пари ключ-значення, що деталізують контекст події (наприклад, назва екрана, метод входу, сума покупки). "
            "Автоматично зібрані події (first_open, session_start, app_update) фіксуються SDK автоматично без написання коду розробником. Події розробника реєструються явно у Dart-коді (logEvent) для відстеження специфічних сценаріїв предметної області (наприклад, додавання товару на гарантію)."
        ),
        (
            "13. Як зареєструвати власну подію та організувати відстеження переходів між Flutter-екранами?",
            "Власна подія реєструється методом: await FirebaseAnalytics.instance.logEvent(name: 'event_name', parameters: {...}); "
            "Для відстеження екранів використовують або ручний виклик logScreenView(screenName: 'ScreenName'), або підключення FirebaseAnalyticsObserver до navigatorObservers у головному MaterialApp. У такому разі SDK автоматично фіксує переходи між маршрутами за умови задання RouteSettings(name: ...)."
        ),
        (
            "14. Яку інформацію містять звіти Firebase Crashlytics і як вони допомагають знаходити причини помилок?",
            "Звіти Crashlytics містять: повний стек викликів (stack trace) із зазначенням файлів і рядків коду, модель пристрою, версію ОС, вільний обсяг пам'яті й накопичувача, стан мережі, орієнтацію екрана, наявність Root/Jailbreak, спеціальні користувацькі логи (log) та ключі діагностики. Завдяки автоматичному групуванню подій у проблеми (Issues) розробник бачить статистику падінь, версії застосунку, де виник дефект, та може точно локалізувати помилку."
        ),
        (
            "15. Чим відрізняються фатальні й нефатальні помилки?",
            "Фатальні помилки (fatal errors) призводять до негайного аварійного завершення (крашу) процесу програми або позначаються розробником як критичні. "
            "Нефатальні помилки (non-fatal errors) — це перехоплені винятки (try-catch), після яких застосунок продовжує функціонувати і користувач не втрачає стан. Такі помилки фіксуються методом recordError(..., fatal: false) для аналізу прихованих збоїв (наприклад, невдала відповідь бекенду)."
        ),
        (
            "16. Чи завершує застосунок виклик recordError() із fatal: true?",
            "Ні. Метод recordError() лише маркує збережений звіт про помилку міткою критичності (fatal: true) для відповідної класифікації у звітах Firebase Console. Сам по собі виклик цього методу не зупиняє виконання Dart-ізоляту й не закриває застосунок."
        ),
        (
            "17. Чим відрізняються методи log() та recordError() у Crashlytics?",
            "Метод log('message') додає інформаційне текстове повідомлення до внутрішнього буфера сесії Crashlytics (breadcrumbs) і сам по собі не створює звіту. Ці записи будуть надіслані лише тоді, коли у додатку станеться збій чи виклик recordError. "
            "Метод recordError(error, stack) безпосередньо створює окремий зареєстрований інцидент (Issue) у базі даних Crashlytics."
        ),
        (
            "18. Для чого налаштовують FlutterError.onError та PlatformDispatcher.instance.onError?",
            "FlutterError.onError перехоплює всі синхронні помилки, що виникають у дереві віджетів та конвеєрі візуалізації самого фреймворку Flutter (помилки у методах build, layout, paint). "
            "PlatformDispatcher.instance.onError перехоплює всі необроблені асинхронні помилки та винятки кореневого ізоляту Dart, що виникають поза конвеєром Flutter (наприклад, помилки у Future, Timer чи колбеках потоків)."
        ),
        (
            "19. Які способи автентифікації підтримує Firebase Authentication?",
            "Firebase Auth підтримує: 1) Email та пароль; 2) Одноразові посилання на пошту (Email Link/Passwordless); 3) Вхід за номером телефону через SMS-код; 4) Анонімний гостьовий вхід (Anonymous); 5) Федеративні OAuth-провайдери (Google, Apple, Facebook, GitHub, Microsoft, Twitter, Yahoo); 6) Власні токени (Custom Auth) через корпоративний сервер розробника."
        ),
        (
            "20. Чим вхід за email і паролем відрізняється від входу за номером телефону?",
            "Вхід за email/password базується на перевірці статичного секрету (пароля), що зберігається у хешованому вигляді на сервері; він дозволяє відновлення через відправку email. "
            "Вхід за номером телефону є безпарольним (passwordless) і використовує двофакторне підтвердження через динамічний одноразовий SMS-код (OTP), вимагаючи наявності мобільної мережі та перевірки надійності пристрою через SafetyNet/Play Integrity або reCAPTCHA."
        ),
        (
            "21. Яке призначення Firebase ID token, refresh token, токенів зовнішніх провайдерів і Firebase custom token?",
            "• Firebase ID token: короткоживучий (1 година) криптографічно підписаний JWT, що засвідчує особу користувача перед сервісами Firebase та власним бекендом;\n"
            "• Refresh token: довгоживучий секретний токен, що автоматично використовується клієнтським SDK для оновлення вичерпаного ID token без повторного введення пароля;\n"
            "• Токени зовнішніх провайдерів (Google/Apple token): токени автентифікації сторонніх сервісів, які клієнт обмінює у Firebase Auth на внутрішні облікові дані (AuthCredential);\n"
            "• Firebase custom token: JWT, який генерує довірений сервер розробника для інтеграції існуючої зовнішньої бази користувачів з Firebase Auth через signInWithCustomToken()."
        ),
        (
            "22. Для чого використовують зв’язування кількох способів входу з одним обліковим записом?",
            "Зв'язування (Account Linking через linkWithCredential) дозволяє об'єднати різні провайдери (наприклад, анонімний акаунт, пошту та Google-профіль) під одним ідентифікатором користувача (UID). Це дає змогу зберегти всі персональні дані, історію покупок та гарантійні записи незалежно від обраного способу входу."
        ),
        (
            "23. Які дані профілю зберігає Firebase Authentication?",
            "Firebase Auth зберігає мінімальний набір системних даних користувача: унікальний ідентифікатор (uid), ім'я користувача (displayName), адресу електронної пошти (email), прапорець підтвердження пошти (emailVerified), номер телефону (phoneNumber), посилання на аватар (photoURL) та метадані дати створення/останнього входу (UserMetadata)."
        ),
        (
            "24. Як отримати поточного користувача та змінити його ім’я або URL фотографії?",
            "Поточний користувач отримується через властивість: final user = FirebaseAuth.instance.currentUser; "
            "Для зміни імені викликають: await user.updateDisplayName('Нове ім\\'я'); "
            "Для зміни фото викликають: await user.updatePhotoURL('https://...'); "
            "Після зміни рекомендовано викликати await user.reload() для оновлення локального кешу даних."
        ),
        (
            "25. Як виконується зміна пароля та чим вона відрізняється від відновлення забутого пароля?",
            "Зміна пароля (updatePassword) виконується вже авторизованим користувачем у додатку; для захисту від зловмисників Firebase вимагає підтвердження особи або нещодавнього входу. "
            "Відновлення пароля (sendPasswordResetEmail) виконується неавторизованим користувачем, який забув пароль: на його електронну скриньку надсилається лист із захищеним посиланням на веб-сторінку скидання пароля."
        ),
        (
            "26. Що означає помилка requires-recent-login і як її опрацювати?",
            "Ця помилка виникає при спробі виконати критичну для безпеки операцію (зміна пароля, зміна email, видалення акаунта), якщо після останньої авторизації користувача минуло забагато часу. "
            "Для її опрацювання необхідно запросити у користувача поточний пароль та виконати повторну аутентифікацію через user.reauthenticateWithCredential(EmailAuthProvider.credential(...)), після чого повторити дію."
        ),
        (
            "27. Для чого використовують Form і GlobalKey<FormState>?",
            "Віджет Form слугує контейнером для групування полів форми (TextFormField) та синхронного керування їхнім станом. "
            "GlobalKey<FormState> надає глобальне посилання на стан форми FormState, що дозволяє викликати метод validate() для одночасної перевірки всіх полів, метод save() для збереження даних та reset() для очищення значень."
        ),
        (
            "28. Чому ключ GlobalKey<FormState> не слід створювати заново в методі build()?",
            "Метод build() викликається фреймворком багаторазово при будь-якій зміні стану або анімації. Якщо створювати GlobalKey всередині build(), при кожній перебудові дерева створюватиметься новий екземпляр ключа, що призведе до втрати зв'язку зі станом полів форми, скидання результатів валідації та проблем із продуктивністю. Ключ має зберігатися як фінальне поле у State віджета."
        ),
        (
            "29. Як працюють TextFormField.validator та FormState.validate()?",
            "TextFormField.validator приймає функцію з аргументом поточного рядка вводу (String? value). Якщо значення коректне — функція повертає null, якщо ні — повертає рядок із текстом помилки. "
            "Метод FormState.validate() рекурсивно обходить усі дочірні поля форми, викликає їхні функції validator(), оновлює візуальний стан полів (відображає червону рамку та помилку) і повертає true, якщо абсолютно всі валідатори повернули null (форма дійсна), або false у разі виявлення помилок."
        ),
        (
            "30. Чим локальна валідація введених даних відрізняється від перевірок Firebase Authentication та оброблення помилок запиту?",
            "Локальна валідація (клієнтська) перевіряє лише формальні критерії синтаксису (непорожність поля, формат email через RegExp, мінімальна довжина пароля, збіг паролів) миттєво на пристрої без звернення до мережі. "
            "Перевірки Firebase Authentication здійснюються на віддаленому сервері й контролюють бізнес-правила (чи існує такий email, чи правильний пароль, чи не заблоковано акаунт). Навіть при успішній локальній валідації мережевий запит може повернути виняток, який необхідно обов'язково перехоплювати у блоці try-catch."
        ),
        (
            "31. Навіщо виносити взаємодію з Firebase в окремий клас AuthRepository?",
            "Винесення логіки в репозиторій забезпечує: 1) Архітектурну ізоляцію UI від специфіки бекенду; 2) Легкість модульного тестування (можна протестувати логіку авторизації з mock-об'єктами без запуску реального Firebase); 3) Зручну централізовану обробку помилок і трансляцію кодів у зрозумілі повідомлення; 4) Можливість змінити бекенд або провайдера без переписування коду екранів."
        ),
        (
            "32. Як інтерфейс повинен відображати виконання асинхронного запиту, його успішне завершення та помилку?",
            "Під час виконання запиту інтерфейс зобов'язаний блокувати елементи керування (enabled: false) та показувати індикатор завантаження (CircularProgressIndicator на кнопці), що запобігає повторним відправкам запитів. "
            "При успішному завершенні застосунок переходить на інший екран або показує позитивне підтвердження (зелений SnackBar). При виникненні помилки інтерфейс повертає активний стан кнопкам і виводить зрозуміле повідомлення (червоний SnackBar або модальний діалог) із підказкою щодо подальших дій."
        ),
    ]

    for q, a in qa_pairs:
        p_q = doc.add_paragraph()
        p_q.paragraph_format.first_line_indent = Cm(0)
        p_q.paragraph_format.space_before = Pt(8)
        p_q.paragraph_format.space_after = Pt(2)
        p_q.paragraph_format.line_spacing = 1.25
        set_run(p_q.add_run(q), 14, bold=True)
        
        p_a = doc.add_paragraph()
        p_a.paragraph_format.first_line_indent = Cm(1)
        p_a.paragraph_format.space_before = Pt(0)
        p_a.paragraph_format.space_after = Pt(4)
        p_a.paragraph_format.line_spacing = 1.25
        p_a.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        set_run(p_a.add_run(a), 14)

    # Conclusions
    p_heading(doc, "ВИСНОВКИ")
    p_body(doc, "У ході виконання лабораторної роботи № 4 було успішно опановано практичні навички інтеграції платформи Firebase у кросплатформний мобільний застосунок на базі фреймворку Flutter (цільова платформа iOS).")
    p_body(doc, "Основні досягнуті результати:\n"
                 "1. Підключено та налаштовано екосистему офіційних інструментів Firebase CLI та FlutterFire CLI. Для проєкту Guaranteed сформовано конфігураційний файл firebase_options.dart та зв'язано конфігураційний маніфест GoogleService-Info.plist із проєктом iOS Runner.\n"
                 "2. Інтегровано сервіс Firebase Analytics: налаштовано спостереження за екранами через FirebaseAnalyticsObserver у дереві віджетів MaterialApp та реалізовано реєстрацію ключових бізнес-подій.\n"
                 "3. Підключено інструмент моніторингу стабільності Firebase Crashlytics: встановлено перехоплювачі системних помилок фреймворку та асинхронного ізоляту, а також тестовано відправлення звітів про нефатальні та фатальні збої.\n"
                 "4. Налаштовано провайдер Email/Password у Firebase Authentication. У коді проєкту реалізовано чисту архітектуру з винесенням бізнес-логіки до класу AuthRepository, що підтримує реєстрацію, вхід, відновлення пароля та керування профілем (включаючи безпечну переавтентифікацію та вибір фото за HTTPS-посиланнями з попереднім переглядом).\n"
                 "5. Реалізовано комплексну клієнтську валідацію форм Form та TextFormField із візуальним відображенням помилок, блокуванням повторних натискань та локалізацією помилок бекенду.\n"
                 "Кодова база проєкту пройшла статичний аналіз командою dart analyze з результатом 0 зауважень, а всі автоматизовані тести flutter test виконано успішно.")

    OUT_LAB4.parent.mkdir(parents=True, exist_ok=True)
    OUT_APP.parent.mkdir(parents=True, exist_ok=True)
    
    doc.save(OUT_LAB4)
    doc.save(OUT_APP)
    print(f"Report saved to:\n  - {OUT_LAB4}\n  - {OUT_APP}")

if __name__ == "__main__":
    build_report()
