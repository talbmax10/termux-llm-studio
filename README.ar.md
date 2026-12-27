<div align="center">

# 📱 استوديو Termux LLM


![عرض Termux LLM Studio](assets/demo.gif)

## 📊 قياس حقيقي على الهاتف

Galaxy S25 Ultra، نموذج Qwen3.6-35B-A3B، محرك MoE pager، خيطان، كاش دافئ، 128 توكن:

| السياق | سرعة التوليد | أول توكن | معالجة البرومبت |
|---|---|---|---|
| 262,144 (256K) | **20.74 توكن/ثانية** | 1.13 ثانية | 19.57 توكن/ثانية |

![سجل llama-server الخام](assets/benchmark-s25-ultra.png)

*سجل خام من هاتف المؤلف (2026-12-27). قياس الإحماء البارد كان 14.17 توكن/ثانية؛ الجدول للقياس الدافئ.*

**حوّل هاتفك الذكي العامل بنظام أندرويد إلى خادم استنتاج ذكاء اصطناعي عالي الأداء يعمل دون إنترنت ومركز للوكلاء المستقلين.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20Termux-3DDC84?logo=android&logoColor=white)](https://termux.dev)
[![Engine](https://img.shields.io/badge/Engine-llama.cpp-orange)](https://github.com/ggml-org/llama.cpp)
[![API](https://img.shields.io/badge/API-OpenAI%20Compatible-black)](#-المنظومة-والعملاء-المدعومون)

*تثبيت وبناء محرك llama.cpp بسطر واحد مع تحسينات معمارية ARM64، وإعدادات مضبوطة لتشغيل نماذج MoE بحجم 35B على هواتف بذاكرة 12GB RAM، وتحميل تفاعلي للنماذج، وجسور ربط جاهزة لتطبيقات RikkaHub وHermes Agent وDroid Agent.*

🌐 [English](README.md) | العربية

[البدء السريع](#-البدء-السريع) • [الميزات](#-الميزات-الرئيسية) • [العملاء المدعومون](#-المنظومة-والعملاء-المدعومون) • [مرجع الأوامر](#-مرجع-أوامر-llmctl) • [اختبارات الأداء](#-اختبارات-الأداء)

</div>

---

## ✨ الميزات الرئيسية

* **⚡ بناء أصلي بسطر واحد:** يثبّت الاعتماديات تلقائياً ويترجم محرك `llama.cpp` (`llama-server` و`llama-cli`) مع تحسينات خاصة بمعالجات أندرويد ARM64 (`NEON` و`OpenMP`).
* **🧠 نماذج MoE الكبيرة على 12GB:** تشغيل نماذج مزيج الخبراء مثل **Qwen3.6-35B-A3B** بسياق 64K على هواتف بذاكرة 12GB RAM عبر `mmap` + كاش KV من نوع `q8_0` وإعدادات دفعات مضبوطة. النسخة الأصلية من `llama.cpp` لا تملك pager للخبراء — راجع [docs/BENCHMARKS.ar.md](docs/BENCHMARKS.ar.md) للملاحظة الصادقة وطريق النسخة المعدّلة الاختياري.
* **🔀 محرك MoE Pager اختياري (تجريبي):** محرك ثانٍ اختياري مبني من النسخة المعدّلة (fork) لمشروع [smolmaxxing](https://github.com/hyperionaidev/smolmaxxing) (الالتزام المثبّت `eb88dd2`، ‏`llama.cpp` v0.8.0 + التصحيح) يمرّر خبراء MoE من التخزين مع كاش repack. ثبّته عبر `bash install.sh pager`، ثم `llmctl engine pager`. المحرك الأصلي يبقى الافتراضي.
* **📦 محمّل نماذج ذكي:** مستشار عتاد مدمج يفحص ذاكرة هاتفك ويحمّل نماذج GGUF المختارة مباشرة من منصة Hugging Face.
* **🔌 واجهة برمجية متوافقة مع OpenAI:** يوفّر العنوان `http://127.0.0.1:8080/v1` في الخلفية لكي تتشارك تطبيقات أندرويد ووكلاء البرمجة في الطرفية عقلاً محلياً واحداً.
* **🛠️ أداة سطر أوامر نظيفة (`llmctl`):** إدارة دورة حياة الخادم، ومراقبة استهلاك الذاكرة الفعلي `VmRSS` لحظياً، والتبديل بين النماذج، وتعديل نافذة السياق بسهولة.

---

## 🚀 البدء السريع

افتح تطبيق **Termux** على هاتفك ونفّذ الأمر التالي:

```bash
curl -sSL https://raw.githubusercontent.com/talbmax10/termux-llm-studio/main/install.sh | bash
```

بعد اكتمال التثبيت، حمّل نموذجاً وشغّل الخادم:

```bash
# 1. اختر وحمّل نموذج GGUF
llmctl download

# 2. شغّل خادم الـ API المحلي في الخلفية
llmctl start

# 3. احصل على بيانات الربط لتطبيقاتك ووكلائك
llmctl connect
```

**وضع MoE pager (تجريبي، اختياري):** المحرك الأصلي أعلاه هو الافتراضي. لتشغيل نموذج 35B عبر الـ pager بدلاً منه — وهو الإعداد الذي يستخدمه صاحب المشروع على Galaxy S25 Ultra — ثبّت بالوسيط `pager`، ثم حمّل ملف الهاتف، وابنِ كاش repack لمرة واحدة، وبدّل المحرك:

```bash
curl -sSL https://raw.githubusercontent.com/talbmax10/termux-llm-studio/main/install.sh | bash -s pager

llmctl download          # الخيار 5: ملف الهاتف Qwen3.6-35B-A3B (experts-last، ~12.3 GB)
bash ~/.termux-llm-studio/scripts/build_repack_cache.sh   # لمرة واحدة، كاش ~12 GB
llmctl engine pager      # التبديل (الأصلي يبقى متاحاً عبر: llmctl engine stock)
llmctl start
```

يحتاج وضع الـ pager إلى ~25GB مساحة حرة إجمالاً (12.3GB للنموذج + ~12GB للكاش)، وهاتف ARMv8.2+dotprod، وبناء طويل (30–60 دقيقة). أرقامه منشورة من المشروع الأصلي ولم تُقَس بهذا المثبّت بعد — راجع [docs/BENCHMARKS.ar.md](docs/BENCHMARKS.ar.md).

---

## 🌐 المنظومة والعملاء المدعومون

يعمل `termux-llm-studio` كخادم استنتاج محلي لكامل منظومة الذكاء الاصطناعي على الهاتف:

| الفئة | التطبيق / الوكيل | طريقة الربط |
| :--- | :--- | :--- |
| واجهات دردشة أندرويد | **[RikkaHub](https://github.com/rikkahub)** / **ChatterUI** / **Layla** | أضف مزود OpenAI مخصص -> `http://127.0.0.1:8080/v1` |
| تطبيق مستقل | **PocketPal AI** | خيار ممتاز دون Termux للنماذج الأصغر من 4B؛ استخدم **Termux LLM Studio** عندما تحتاج نماذج 35B MoE، وسياق 64K+، أو أدوات الوكلاء. |
| الوكلاء المستقلون | **Hermes Agent** / **OpenClaw** / **OpenCode** | استخدم ملف `configs/hermes_bridge.yaml` أو اضبط `OPENAI_API_BASE=http://127.0.0.1:8080/v1` |
| أتمتة الواجهات | **Droid Agent** / **Mobile-Agent** | وجّه نقطة نهاية النموذج في الوكيل إلى `http://127.0.0.1:8080/v1` للتحكم بالهاتف دون إنترنت بنسبة 100% |

👉 راجع شرح الإعداد الكامل في **[docs/CLIENTS.ar.md](docs/CLIENTS.ar.md)**.

---

## 💻 مرجع أوامر llmctl

| الأمر | الوصف |
| :--- | :--- |
| `llmctl start` | تشغيل `llama-server` في الخلفية مع ضبط الذاكرة تلقائياً |
| `llmctl stop` | إيقاف خادم الاستنتاج العامل بأمان |
| `llmctl restart` | إعادة تشغيل الخادم لتطبيق إعدادات النموذج أو السياق الجديدة |
| `llmctl status` | عرض حالة الخادم، النموذج النشط، واستهلاك الرام الفعلي `VmRSS` |
| `llmctl download` | محمّل نماذج GGUF التفاعلي من Hugging Face |
| `llmctl model` | التبديل بين نماذج `.gguf` المحمّلة على الجهاز |
| `llmctl ctx 65536` | تحديد حجم نافذة السياق (`16384`، `32768`، `65536`، `131072`) |
| `llmctl engine [stock\|pager]` | تبديل المحرك (pager = بناء smolmaxxing التجريبي) |
| `llmctl update-pager` | بناء / إعادة بناء محرك الـ pager التجريبي |
| `llmctl connect` | عرض الروابط والإعدادات الجاهزة للنسخ لـ RikkaHub وHermes وDroid Agent |
| `llmctl logs` | متابعة سجلات الخادم وسرعة توليد التوكنات لحظياً |
| `llmctl update` | سحب وإعادة بناء أحدث إصدار من محرك `llama.cpp` |

---

## 📊 اختبارات الأداء

اختُبر على **Samsung Galaxy S25 Ultra (Snapdragon 8 Elite، ذاكرة 12GB RAM، أندرويد / Termux)** بالبناء الأصلي من `llama.cpp`. هذه أرقامك المقاسة على هاتفك (تشغيل واحد لكل نموذج):

| النموذج | الكمّية | أعلام المحرك | السياق | تقييم الموجّه (`pp`) | توليد التوكنات (`tg`) | ذروة الرام (`VmRSS`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Qwen3.6-35B-A3B** | `UD-Q2_K_XL` | `-b 128 -ub 16 -ctk q8_0 -ctv q8_0` | `65,536` | ~42 t/s | ~11.5 t/s | ~7.4 GB |
| **Qwen2.5-Coder-7B** | `Q4_K_M` | Default NEON + OpenMP | `32,768` | ~115 t/s | ~18.2 t/s | ~5.6 GB |
| **Gemma-4-9B-it (E4B)** | `Q4_K_M` | Default NEON + OpenMP | `16,384` | ~95 t/s | ~14.8 t/s | ~6.4 GB |
| **Qwen2.5-3B** | `Q4_K_M` | Default NEON + OpenMP | `16,384` | ~240 t/s | ~34.0 t/s | ~2.7 GB |

للتفاصيل الكاملة ومنهجية القياس وأرقام محرك الـ pager الاختياري، راجع [docs/BENCHMARKS.ar.md](docs/BENCHMARKS.ar.md).

---

## 📁 هيكلية المستودع

```text
termux-llm-studio/
├── install.sh              # المثبّت التلقائي بسطر واحد
├── CHANGELOG.md            # سجل التعديلات
├── CHANGELOG.ar.md         # الترجمة العربية لسجل التعديلات
├── .gitignore              # مخرجات البناء والنماذج المنزلة والحالة المحلية
├── README.ar.md            # هذه الترجمة العربية
├── bin/
│   └── llmctl              # أداة التحكم الرئيسية من سطر الأوامر
├── scripts/
│   ├── build_engine.sh     # بناء المحرك الرسمي llama.cpp لـ ARM64
│   ├── build_pager_engine.sh  # بناء محرك الـ pager التجريبي (eb88dd2)
│   ├── build_repack_cache.sh  # بناء كاش repack لمرة واحدة لمحرك الـ pager
│   ├── download_model.sh   # محمّل نماذج GGUF مع فحص الرام والمساحة
│   └── optimize_ram.sh     # ضبط الخيوط وكاش KV والذاكرة
├── configs/
│   ├── presets.json        # ملفات ضبط جاهزة حسب الذاكرة (6GB / 8GB / 12GB+)
│   └── hermes_bridge.yaml  # إعداد جاهز لوكيل Hermes Agent
└── docs/
    ├── CLIENTS.md          # دليل الربط مع التطبيقات والوكلاء
    ├── CLIENTS.ar.md       # الترجمة العربية لدليل الربط
    ├── BENCHMARKS.md       # قياسات الأداء الحقيقية على معالجات Snapdragon
    └── BENCHMARKS.ar.md    # الترجمة العربية لملف اختبارات الأداء
```

---

## 🤝 المساهمة

المساهمات وإضافة نتائج اختبارات الأداء على معالجات Snapdragon وDimensity المختلفة وقوالب الوكلاء الجديدة مرحب بها دائماً. لا تتردد في فتح Issue أو إرسال Pull Request.

## 📄 الترخيص

المشروع منشور تحت [رخصة MIT](LICENSE).
