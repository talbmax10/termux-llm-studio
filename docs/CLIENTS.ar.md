# دليل المنظومة وربط العملاء

🌐 [English](CLIENTS.md) | العربية

يوفّر `termux-llm-studio` واجهة REST قياسية متوافقة مع OpenAI على `http://127.0.0.1:8080/v1`. يتيح ذلك التكامل السلس مع تطبيقات الدردشة الأصلية في أندرويد، ووكلاء الطرفية المستقلين، وأدوات أتمتة الواجهات.

---

## 1. واجهات الدردشة الأصلية في أندرويد

### RikkaHub (موصى به)
1. افتح **RikkaHub** ← **الإعدادات** ← **المزودون (Providers)**.
2. اضغط **إضافة مزود (Add Provider)** واختر **متوافق مع OpenAI (OpenAI Compatible)**.
3. اضبط **الرابط الأساسي (Base URL)** على: `http://127.0.0.1:8080/v1`
4. اضبط **مفتاح API** على: `sk-local-termux`
5. اجلب النماذج أو أضف اسم ملف GGUF يدوياً.
6. *نصيحة:* عطّل موجّهات النظام الافتراضية المثقلة في RikkaHub لتوفير وقت المعالجة المسبقة في السياقات الطويلة.

### ChatterUI وLayla
* انتقل إلى **اتصالات API (API Connections)** ← **نقطة نهاية متوافقة مع OpenAI (OpenAI-Compatible Endpoint)**.
* أدخل `http://127.0.0.1:8080/v1/chat/completions` واختر نموذجك النشط.

### PocketPal AI (بديل مستقل)
* يشغّل **PocketPal AI** نماذج GGUF مباشرة داخل تطبيق أندرويد معزول (APK) دون Termux.
* **متى تستخدم PocketPal:** محادثات سريعة دون إنترنت مع نماذج صغيرة (1B–4B) دون إعداد طرفية.
* **متى تستخدم Termux LLM Studio:** تشغيل نماذج MoE كبيرة (35B عبر `mmap` + كاش KV من نوع `q8_0`)، ونوافذ سياق 64K–256K، وربط الوكلاء المستقلين (`Hermes` و`OpenCode` و`Droid Agent`).

---

## 2. الوكلاء المستقلون ووكلاء البرمجة في الطرفية

### Hermes Agent
اضبط `~/.hermes/config.yaml` (أو انسخ `configs/hermes_bridge.yaml`):
```yaml
model:
  provider: openai
  base_url: http://127.0.0.1:8080/v1
  api_key: sk-local-termux
```

### OpenCode / Claude Code / OpenClaw
وجّه متغيرات البيئة المتوافقة مع OpenAI إلى خادمك المحلي:
```bash
export OPENAI_API_BASE="http://127.0.0.1:8080/v1"
export OPENAI_API_KEY="sk-local-termux"
```

---

## 3. وكلاء أتمتة واجهات أندرويد

### Droid Agent / Mobile-Agent
1. امنح أذونات إمكانية الوصول (Accessibility) / ADB لوكيل أتمتة أندرويد.
2. في إعدادات النموذج في الوكيل، اختر **نقطة نهاية OpenAI مخصصة (Custom OpenAI Endpoint)**.
3. اضبط الرابط على `http://127.0.0.1:8080/v1` لكي يُنفَّذ استدلال الشاشة وتخطيط الإجراءات على الجهاز بنسبة 100%.
