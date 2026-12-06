# اختبارات الأداء على الجهاز

🌐 [English](BENCHMARKS.md) | العربية

تم الاختبار على **Samsung Galaxy S25 Ultra (Snapdragon 8 Elite، ذاكرة 12GB RAM، أندرويد / Termux)**، ببناء `llama.cpp` الأصلي (راجع `scripts/build_engine.sh`).

| النموذج | الكمّية | أعلام المحرك | السياق | تقييم الموجّه (`pp`) | توليد التوكنات (`tg`) | ذروة الرام (`VmRSS`) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Qwen3.6-35B-A3B** | `UD-Q2_K_XL` | `-b 128 -ub 16 -ctk q8_0 -ctv q8_0` | `65,536` | ~42 t/s | ~11.5 t/s | ~7.4 GB |
| **Qwen2.5-Coder-7B** | `Q4_K_M` | Default NEON + OpenMP | `32,768` | ~115 t/s | ~18.2 t/s | ~5.6 GB |
| **Gemma-4-9B-it (E4B)** | `Q4_K_M` | Default NEON + OpenMP | `16,384` | ~95 t/s | ~14.8 t/s | ~6.4 GB |
| **Qwen2.5-3B** | `Q4_K_M` | Default NEON + OpenMP | `16,384` | ~240 t/s | ~34.0 t/s | ~2.7 GB |

> **منهجية القياس:** تشغيل واحد لكل نموذج، وسجل `llama-server` لقيم `pp`/`tg`، وأمر `llmctl status` (`VmRSS`) لذروة الرام. أعد القياس بعد أي تغيير في المحرك أو النموذج — الأرقام تتغير مع التطبيقات العاملة في الخلفية ودرجة الحرارة والتزام `llama.cpp` المبني.

## محرك MoE pager الاختياري (تجريبي)

البناء الأصلي أعلاه لا يملك MoE pager: النسخة الأصلية من `llama.cpp` لا تملك
`GGML_MOE_PAGER` / `GGML_MOE_BIAS` / `GGML_MOE_OVERLAP` — هذه المتغيرات
موجودة فقط في النسخة التجريبية [smolmaxxing](https://github.com/hyperionaidev/smolmaxxing)
(MIT، حقوق النشر (c) 2026 Mohamed Rashad). يدمجها هذا المشروع كمحرك ثانٍ
**اختياري**، مثبّت على الإعداد نفسه الذي يشغله صاحب المشروع على Galaxy S25 Ultra:

- **المحرك:** `llama.cpp` v0.8.0 (الالتزام `8642541`) + التصحيح
  `llama.cpp-v0.8.0-tvbox.patch` من smolmaxxing عند الالتزام `eb88dd2`
  (E166: يصلح افتراض الـ pager لثمانية خبراء في Qwen3-Next).
  يُبنى محلياً في Termux بمكتبات مشتركة
  (`scripts/build_pager_engine.sh`)؛ وتأكد أن التصحيح يُطبق نظيفاً
  على v0.8.0 في 2026-12-06 (35 ملفاً).
- **ملف النموذج:** `q36-q2-full.gguf` (12,348,766,912 بايت) من
  `hyperionaidev/Qwen3.6-35B-A3B-phone-GGUF` — بصيغة experts-last.
  ملف Unsloth الأصلي **لا** يعمل مع الـ pager.
- **كاش repack:** ~12GB، يُبنى لمرة واحدة عبر
  `scripts/build_repack_cache.sh` (اختبار موثق من رمز واحد).
  يقرأ الـ pager الخبراء من هذا الكاش، لا من ملف `.gguf`.
- **الإعدادات** (من `docs/phone.md` في smolmaxxing عند `eb88dd2`):
  `GGML_MOE_PAGER=1 GGML_MOE_POOL=80 GGML_MOE_BIAS=0.005
  GGML_MOE_PREFETCH_K=8 GGML_MOE_PREFETCH_AHEAD=2 GGML_MOE_READERS=8`,
  وأعلام الخادم `-c 1024 -np 1 --reasoning off -cram 0 -fa on
  -ctk q8_0 -ctv q8_0 -ub 4 -b 64 -t 2 -C 0xC0 --cpu-strict 1`.
  الأمر `llmctl engine pager` يطبق هذه القيم بالضبط.
- **تأكد على هاتف صاحب المشروع** (2026-12-06): مجموعة مفاتيح الـ pager
  كاملة موجودة في `libggml-cpu.so` / `libllama.so` المبنية، وكاش repack
  موجود مع علامة `.ok` — وفحص "pager not found" السابق كان خاطئاً
  (كان يفحص ملف المشغّل البالغ ~6KB بدل المكتبات المشتركة).

### أرقام الـ pager (منشورة من المشروع الأصلي، على هاتف مختلف)

قاسها مشروع smolmaxxing على **OnePlus Nord CE 2**
(Dimensity 900، ذاكرة 7.4GB RAM، أندرويد 13) — هاتف أضعف بكثير من
S25 Ultra، لذا فهذه الأرقام حد أدنى لا توقع:

| النموذج | الملف | التوجيه | توكن/ثا | ذروة الرام |
| :--- | :--- | :--- | :--- | :--- |
| Qwen3.6-35B-A3B | `q36-q2-full.gguf` (12.3 GB) | دقيق، pool 80 | **4.9** | 4.8 GB |
| Qwen3.6-35B-A3B | نفسه | bias 0.005 | **5.7** | 4.9 GB |

> **لم تُقَس بعد بهذا المثبّت:** سرعة الـ pager وذاكرته على S25 Ultra
> بسياقات أكبر. السياق الموثق للـ pager هو 1024؛ رفعه عبر `llmctl ctx`
> مدعوم لكنه غير مُقاس — أعد القياس قبل الاعتماد عليه، ولا تقارن هذه
> الأرقام مع الجدول الأصلي أعلاه (محرك وملف وإعداد مختلف).
