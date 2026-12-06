# راهنمای ساخت APK بازی آبادی

گردش‌کار ساخت اندروید در مسیر `.github/workflows/build-android.yml` آماده شده است.

## وضعیت فعلی
مخزن هنوز فایل‌های منبع بازی را ندارد. برای اجرای ساخت، پوشه کامل `Abadi_Godot_Project` باید در ریشه مخزن قرار بگیرد؛ یعنی فایل‌های زیر موجود باشند:
- `Abadi_Godot_Project/project.godot`
- `Abadi_Godot_Project/export_presets.cfg`
- `Abadi_Godot_Project/scenes/main.tscn`
- `Abadi_Godot_Project/scripts/game.gd`
- تمام پوشه‌ها و فایل‌های همراه پروژه، از جمله فونت‌ها

## ساخت با گوشی
1. مخزن ABADI را در GitHub باز کنید.
2. از **Add file → Upload files** استفاده کنید.
3. محتویات پوشه `Abadi_Godot_Project` را بارگذاری کنید (خود پوشه را باز کنید و همه محتویات داخلش را انتخاب کنید).
4. در پایین صفحه **Commit changes** را بزنید.
5. وارد **Actions → Build ABADI Android APK** شوید.
6. اجرای workflow را باز کنید و پس از موفقیت، فایل ZIP بخش **Artifacts** را دریافت کنید؛ APK داخل آن است.

خروجی فعلی Debug و فقط برای آزمایش است؛ برای انتشار در مایکت باید کلید امضای اختصاصی ساخته و امن نگهداری شود.
