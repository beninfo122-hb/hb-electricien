# HB Électricien Services — نسخة Supabase

الملفات:
- `index.html`: التطبيق (نفس التصميم والوظائف) مع الدخول بـ Google أو البريد والمزامنة.
- `supabase.sql`: إنشاء الجداول وحماية بيانات كل مستخدم.

## الخطوات

### 1) إنشاء مشروع Supabase
1. ادخل إلى supabase.com وأنشئ حساباً، ثم **New project**.
2. بعد اكتمال الإنشاء افتح **SQL Editor > New query**، والصق محتوى `supabase.sql` واضغط **Run**.

### 2) تفعيل الدخول بحساب Google
1. في Google Cloud Console أنشئ مشروعاً، ثم **APIs & Services > OAuth consent screen** واملأ البيانات الأساسية.
2. **Credentials > Create credentials > OAuth client ID** من نوع **Web application**.
3. في **Authorized redirect URIs** ضع: `https://رمز-مشروعك.supabase.co/auth/v1/callback`
4. انسخ **Client ID** و**Client secret**.
5. في Supabase افتح **Authentication > Sign In / Providers > Google**، فعّله والصق القيمتين.

الدخول بالبريد (رابط سحري) مفعّل افتراضياً في **Providers > Email**.

### 3) رفع التطبيق على استضافة
اختر واحدة:
- **Netlify Drop**: اسحب مجلد `hb-supabase` إلى app.netlify.com/drop.
- **GitHub Pages**: ارفع `index.html` إلى مستودع وفعّل Pages.

انسخ رابط الموقع النهائي (مثل `https://hb-electricien.netlify.app`).

### 4) ضبط روابط الدخول
في Supabase: **Authentication > URL Configuration**
- **Site URL**: رابط موقعك.
- **Redirect URLs**: أضف رابط موقعك نفسه (مع المسار إن كان في مجلد فرعي).

### 5) إدخال إعدادات المشروع في التطبيق
في Supabase: **Project Settings > API**. انسخ:
- **Project URL**
- مفتاح **anon public**

وفي أعلى `index.html` عدّل السطر:
```js
window.HB_CONFIG={url:"https://YOUR-PROJECT-ID.supabase.co",key:"YOUR-ANON-PUBLIC-KEY"};
```
ثم أعد رفع الملف.

> لا تضع مفتاح `service_role` أبداً داخل التطبيق. مفتاح anon مصمّم ليكون علنياً، والحماية تتم عبر سياسات RLS في `supabase.sql`.

### 6) نقل بياناتك الحالية
1. في النسخة القديمة (داخل Claude): **Paramètres > تنزيل نسخة احتياطية**.
2. افتح النسخة الجديدة وسجّل الدخول.
3. **Paramètres > استرجاع من ملف**، اختر الملف، ثم **تأكيد الاسترجاع**.
4. ستُرفع البيانات إلى Supabase وتظهر على أي جهاز تسجّل منه بنفس الحساب.

## ما الذي يعمل
- حفظ تلقائي عند كل إضافة أو تعديل (على الجهاز ثم في Supabase)، ومزامنة فورية بين الأجهزة.
- نسخة احتياطية تلقائية كل 24 ساعة عند فتح التطبيق، وتُحفظ آخر 7 نسخ مع الاسترجاع منها.
- نسخة احتياطية يدوية (JSON)، ومشاركتها بالبريد أو Google Drive من قائمة المشاركة، والاسترجاع من ملف.
- تصدير Excel وPDF.
- عند تسجيل الخروج أو دخول مستخدم آخر على نفس الهاتف تُمسح البيانات المحلية حفاظاً على الخصوصية.

## ملاحظات
- الرسائل الافتراضية لرابط الدخول بالبريد في Supabase محدودة العدد في الساعة. للاستخدام الكثيف اربط خدمة SMTP من **Authentication > Emails**.
- لم أستطع اختبار الربط مع مشروعك. إن ظهرت رسالة خطأ عند الدخول أو المزامنة، أرسلها لي.

## ما الجديد في هذه النسخة
- شاشتا **Projets** و**Ouvriers** لتسجيل دفعات أصحاب المشاريع ودفعات العمال مع التاريخ، وكشف حساب PDF لكل منهما.
- **نصف يوم** في الحضور.
- تقرير الحضور الشهري يعرض جميع أيام الشهر في جدول واحد.
- لا حاجة لتعديل `supabase.sql`: الدفعات تُحفظ في الجدول نفسه.
