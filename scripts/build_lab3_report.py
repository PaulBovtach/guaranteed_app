"""Build the Laboratory 3 report from the finished Flutter project."""

from pathlib import Path

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt
from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
REPORT = ROOT / "report" / "Бовтач_Павло_ЛР3.docx"
SCREENSHOTS = ROOT / "report" / "screenshots"
REPOSITORY = "https://github.com/PaulBovtach/guaranteed_app"


def add_page_number(paragraph):
    field = OxmlElement("w:fldSimple")
    field.set(qn("w:instr"), "PAGE")
    paragraph._p.append(field)


def set_run(run, size=14, bold=False, italic=False, font="Times New Roman"):
    run.font.name = font
    run.font.size = Pt(size)
    run.bold = bold
    run.italic = italic
    return run


def paragraph(doc, text="", *, align=WD_ALIGN_PARAGRAPH.JUSTIFY,
              first_line=True, space_after=0):
    p = doc.add_paragraph()
    p.alignment = align
    p.paragraph_format.first_line_indent = Cm(1) if first_line else Cm(0)
    p.paragraph_format.line_spacing = 1.25
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(space_after)
    set_run(p.add_run(text))
    return p


def heading(doc, text, *, level=1):
    p = doc.add_paragraph(style="Heading 1" if level == 1 else "Heading 2")
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER if level == 1 else WD_ALIGN_PARAGRAPH.LEFT
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.space_before = Pt(12 if level == 1 else 8)
    p.paragraph_format.space_after = Pt(9 if level == 1 else 5)
    set_run(p.add_run(text), 14, bold=True)
    return p


def caption(doc, text):
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(5)
    p.paragraph_format.space_after = Pt(0)
    set_run(p.add_run(text), 12)
    return p


def code_block(doc, code):
    p = doc.add_paragraph()
    p.paragraph_format.first_line_indent = Cm(0)
    p.paragraph_format.left_indent = Cm(0.45)
    p.paragraph_format.right_indent = Cm(0.25)
    p.paragraph_format.line_spacing = 1.0
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(7)
    shade = OxmlElement("w:shd")
    shade.set(qn("w:fill"), "F5F5F5")
    p._p.get_or_add_pPr().append(shade)
    set_run(p.add_run(code.strip()), 8.5, font="Menlo")
    return p


def make_tree_image():
    out = SCREENSHOTS / "structure.png"
    lines = [
        "guaranteed_app/",
        "├── lib/",
        "│   ├── main.dart",
        "│   ├── app.dart",
        "│   ├── core/",
        "│   │   ├── theme/app_colors.dart",
        "│   │   └── widgets/",
        "│   │       ├── auth_layout.dart",
        "│   │       ├── guaranteed_button.dart",
        "│   │       └── guaranteed_text_field.dart",
        "│   └── features/",
        "│       ├── auth/",
        "│       │   ├── login_screen.dart",
        "│       │   ├── sign_up_screen.dart",
        "│       │   └── forgot_password_screen.dart",
        "│       ├── home/",
        "│       │   ├── home_shell.dart",
        "│       │   └── purchases_screen.dart",
        "│       └── profile/",
        "│           ├── profile_screen.dart",
        "│           └── change_password_screen.dart",
        "├── ios/",
        "├── report/screenshots/",
        "└── pubspec.yaml",
    ]
    image = Image.new("RGB", (1500, 1040), "#1e1e1e")
    draw = ImageDraw.Draw(image)
    mono = ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", 29)
    title = ImageFont.truetype("/System/Library/Fonts/Menlo.ttc", 31)
    draw.rounded_rectangle((12, 12, 1488, 1028), 18, fill="#252526", outline="#4a4a4a", width=2)
    for i, color in enumerate(("#ff5f57", "#febc2e", "#28c840")):
        draw.ellipse((42 + 34*i, 38, 62 + 34*i, 58), fill=color)
    draw.text((170, 32), "guaranteed_app — project structure", font=title, fill="#dadada")
    y = 96
    for line in lines:
        color = "#75beff" if line.endswith("/") else "#d4d4d4"
        draw.text((55, y), line, font=mono, fill=color)
        y += 38
    image.save(out)
    return out


def add_image_page(doc, path, figure, label):
    doc.add_page_break()
    if figure == 2:
        heading(doc, "3 Скриншоти застосунку")
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(4)
    p.paragraph_format.space_after = Pt(3)
    p.add_run().add_picture(str(path), width=Cm(8.35))
    caption(doc, f"Рис. {figure}. {label}")


def main():
    required = ["login", "signup", "forgot", "home", "profile", "change_password"]
    missing = [name for name in required if not (SCREENSHOTS / f"{name}.png").is_file()]
    if missing:
        raise FileNotFoundError(f"Missing simulator screenshots: {missing}")

    doc = Document()
    section = doc.sections[0]
    section.page_width, section.page_height = Cm(21), Cm(29.7)
    section.top_margin = section.bottom_margin = Cm(2)
    section.left_margin = section.right_margin = Cm(2)
    section.different_first_page_header_footer = True
    header = section.header.paragraphs[0]
    header.alignment = WD_ALIGN_PARAGRAPH.RIGHT
    add_page_number(header)

    normal = doc.styles["Normal"]
    normal.font.name = "Times New Roman"
    normal.font.size = Pt(14)
    normal.paragraph_format.line_spacing = 1.25

    # Cover page follows the supplied Laboratory 3 example.
    p = paragraph(doc, "МІНІСТЕРСТВО ОСВІТИ І НАУКИ УКРАЇНИ\nНАЦІОНАЛЬНИЙ УНІВЕРСИТЕТ \"ЛЬВІВСЬКА ПОЛІТЕХНІКА\"",
                  align=WD_ALIGN_PARAGRAPH.CENTER, first_line=False)
    for run in p.runs:
        run.bold = True
    paragraph(doc, "Інститут КНІТ\nКафедра ПЗ", align=WD_ALIGN_PARAGRAPH.RIGHT,
              first_line=False)
    paragraph(doc, "\n\n\n\n\n", align=WD_ALIGN_PARAGRAPH.CENTER, first_line=False)
    p = paragraph(doc, "ЗВІТ", align=WD_ALIGN_PARAGRAPH.CENTER, first_line=False)
    p.runs[0].bold = True
    paragraph(doc, "До лабораторної роботи № 3\nЗ дисципліни: «Кросплатформне програмування»\nНа тему: «Створення базової структури застосунку та основних екранів відповідно до розробленого дизайну»",
              align=WD_ALIGN_PARAGRAPH.CENTER, first_line=False)
    paragraph(doc, "\n\n", align=WD_ALIGN_PARAGRAPH.CENTER, first_line=False)
    paragraph(doc, "Лектор:\nст. викл. каф. ПЗ\nУгриновський Б. В.\n\nВиконав:\nстудент гр. ПЗ-34\nБовтач П. І.\n\nПрийняв:\nасистент каф. ПЗ\nГавдульський Р. І.",
              align=WD_ALIGN_PARAGRAPH.RIGHT, first_line=False)
    paragraph(doc, "\n\nЛьвів – 2026", align=WD_ALIGN_PARAGRAPH.CENTER, first_line=False)
    doc.add_page_break()

    paragraph(doc, "Тема роботи: Створення базової структури застосунку та основних екранів відповідно до розробленого дизайну.")
    paragraph(doc, "Мета роботи: Навчитися будувати інтерфейс Flutter і реалізувати необхідні екрани застосунку Guaranteed за макетом Figma та вимогами лабораторної роботи № 3.")
    heading(doc, "ТЕОРЕТИЧНІ ВІДОМОСТІ")
    paragraph(doc, "Flutter будує інтерфейс декларативно: стан застосунку визначає дерево віджетів, а метод build() описує відображення цього стану. Для постійних елементів використовують StatelessWidget, для локальних змін — StatefulWidget і setState().")
    paragraph(doc, "Навігацію між екранами реалізують через Navigator і маршрути CupertinoPageRoute. SafeArea зберігає вміст поза системними областями iPhone, а SingleChildScrollView забезпечує доступ до полів за появи клавіатури.")
    paragraph(doc, "Спільні поля та кнопки винесено в core/widgets. Це дає однакові відступи, кольори й поведінку на екранах входу, реєстрації, відновлення та зміни пароля.")
    heading(doc, "ЗАВДАННЯ")
    paragraph(doc, "Створити Git-репозиторій і вказати посилання на нього; побудувати екрани входу, реєстрації, відновлення пароля, головної сторінки, профілю та зміни пароля; надати скриншоти, приклади коду двох екранів, спільних віджетів і структури проєкту. Серверну авторизацію, базу даних та інші інтеграції на цьому етапі не реалізовувати.")
    heading(doc, "ХІД РОБОТИ")
    heading(doc, "1 Створення репозиторію", level=2)
    paragraph(doc, f"Для проєкту Guaranteed створено репозиторій GitHub: {REPOSITORY}. Локальний проєкт зберігає код Flutter, конфігурацію iOS і цей звіт.")
    heading(doc, "2 Структура проєкту", level=2)
    paragraph(doc, "Точка входу lib/main.dart запускає GuaranteedApp. Пакет core містить кольори та повторно використовувані віджети. Пакети features/auth, features/home і features/profile містять рівно шість екранів, потрібних для ЛР3.")
    tree = make_tree_image()
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.add_run().add_picture(str(tree), width=Cm(16.4))
    caption(doc, "Рис. 1. Структура пакетів і файлів проєкту Guaranteed")

    images = [
        ("login", "Екран входу до Guaranteed"),
        ("signup", "Екран реєстрації користувача"),
        ("forgot", "Екран відновлення пароля через електронну пошту"),
        ("home", "Головний екран зі списком покупок і швидким доступом"),
        ("profile", "Екран профілю користувача"),
        ("change_password", "Екран зміни пароля"),
    ]
    for figure, (name, label) in enumerate(images, start=2):
        add_image_page(doc, SCREENSHOTS / f"{name}.png", figure, label)

    doc.add_page_break()
    heading(doc, "4 Реалізація екранів входу та головного екрана")
    paragraph(doc, "Екран входу містить поля Email і Password. Натискання Log In відкриває демонстраційну домашню сторінку без перевірки облікових даних і без запиту до сервера. Кнопки Sign Up і Forgot password відкривають відповідні форми.")
    paragraph(doc, "Файл: lib/features/auth/login_screen.dart", first_line=False)
    code_block(doc, """void _logIn() {
  Navigator.of(context).pushAndRemoveUntil(
    CupertinoPageRoute(
      builder: (_) => HomeShell(
        email: _email.text.trim().isEmpty
            ? 'jordan.doe@icloud.com'
            : _email.text.trim(),
      ),
    ),
    (_) => false,
  );
}""")
    paragraph(doc, "Головний екран показує шість демонстраційних покупок зі статусами гарантії. Поле пошуку змінює лише видимий список; додавання товару та перегляд деталей позначені як функції наступних робіт.")
    paragraph(doc, "Файл: lib/features/home/purchases_screen.dart", first_line=False)
    code_block(doc, """@override
Widget build(BuildContext context) {
  final shown = _purchases
      .where((item) => item.name.toLowerCase()
          .contains(_query.toLowerCase()))
      .toList();
  return Column(children: [
    // Заголовок, поле пошуку та кількість записів.
    Expanded(child: ListView.separated(
      itemCount: shown.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _PurchaseCard(
        purchase: shown[index],
        onTap: () => _later(context),
      ),
    )),
  ]);
}""")

    doc.add_page_break()
    heading(doc, "5 Повторно використовувані віджети")
    paragraph(doc, "GuaranteedButton задає єдиний вигляд головних дій: висоту 52 pt, синій фон і заокруглені кути. Для кнопки Apple ті самі параметри застосовано з чорним фоном.")
    paragraph(doc, "Файл: lib/core/widgets/guaranteed_button.dart", first_line=False)
    code_block(doc, """class GuaranteedButton extends StatelessWidget {
  const GuaranteedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.blue,
    this.foregroundColor = Colors.white,
    this.leading,
  });

  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final Widget? leading;
}""")
    paragraph(doc, "GuaranteedTextField відображає підпис, піктограму, підказку та, для пароля, кнопку показу символів. Власний стан віджета керує лише видимістю введеного пароля.")
    paragraph(doc, "Файл: lib/core/widgets/guaranteed_text_field.dart", first_line=False)
    code_block(doc, """class _GuaranteedTextFieldState
    extends State<GuaranteedTextField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: Icon(widget.icon),
        suffixIcon: widget.isPassword
            ? IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(_obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined),
              )
            : null,
      ),
    );
  }
}""")

    doc.add_page_break()
    heading(doc, "6 Перевірка роботи застосунку")
    paragraph(doc, "Фінальну версію Guaranteed зібрано та запущено на симуляторі iPhone 15 з iOS 18.6. Усі шість необхідних екранів відображено та збережено на рис. 2–7. Команда dart analyze lib завершилася без зауважень. Перевірку на інших пристроях не виконували.")
    paragraph(doc, "Демонстраційний режим не надсилає листів, не змінює пароль на сервері та не зберігає дані після перезапуску. Відображення покупок і профілю використовує локальні дані, як дозволено умовою ЛР3.")
    heading(doc, "ВИСНОВКИ")
    paragraph(doc, "У лабораторній роботі побудовано базову структуру Flutter-застосунку Guaranteed та шість екранів за вимогами ЛР3. Інтерфейс входу, списку покупок і профілю відтворює стиль наданого макета Figma; форми реєстрації, відновлення й зміни пароля виконано в тій самій системі кольорів і компонентів. Застосунок успішно зібрано й запущено на iPhone 15 з iOS 18.6, а Dart-код пройшов статичний аналіз без зауважень.")

    REPORT.parent.mkdir(parents=True, exist_ok=True)
    doc.save(REPORT)
    print(REPORT)


if __name__ == "__main__":
    main()
