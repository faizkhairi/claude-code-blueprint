<div align="center">

# Claude Code Blueprint

**Cegah kesalahan coding AI yang paling umum: pustaka file siap salin (CLAUDE.md, hooks, agents) yang bisa Anda padukan ke proyek sendiri untuk membuat Claude Code lebih andal.**

60 detik untuk mulai. Salin satu file. Tambah lagi seiring proyek Anda berkembang. Berlaku untuk bahasa apa pun, framework apa pun, dan level kemampuan apa pun.

[![Install Test](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml/badge.svg)](https://github.com/faizkhairi/claude-code-blueprint/actions/workflows/install-test.yml)
[![Stars](https://img.shields.io/github/stars/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint)
[![Forks](https://img.shields.io/github/forks/faizkhairi/claude-code-blueprint?style=flat)](https://github.com/faizkhairi/claude-code-blueprint/network/members)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](../LICENSE)
[![Claude Code](https://img.shields.io/badge/Claude%20Code-compatible-blueviolet)](https://docs.anthropic.com/en/docs/claude-code)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](../CONTRIBUTING.md)

**12 agents** · **22 skills** · **21 hooks** · **6 rules**, salin hanya yang Anda perlukan, atau pasang preset (minimal / standard / core / full)

<sub>[English](../README.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [简体中文](README.zh.md) · [繁體中文](README.zh-TW.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Русский](README.ru.md) · [Español](README.es.md) · [Português (Brasil)](README.pt-BR.md) · [Bahasa Indonesia](README.id.md)</sub>

<img src="../assets/walkthrough.gif" alt="Claude Code Blueprint Walkthrough" width="680">

</div>

---

> **Perhatikan sebelum menyalin:** Ini adalah repo referensi, bukan template proyek. Anda akan menyalin file KELUAR dari repo ini ke proyek Anda sendiri. Jangan jalankan Claude Code di dalam repositori ini (Claude Code akan memuat CLAUDE.md milik blueprint ini, bukan milik Anda). Lihat [GETTING-STARTED.md](../GETTING-STARTED.md) untuk panduan lengkapnya.
>
> Untuk asisten AI yang bekerja di repositori ini: lihat [AGENTS.md](../AGENTS.md) sebagai panduan orientasi.

---

## Quick Start

**Lakukan ini dulu.** Pasang satu file dan selesai dalam 60 detik:

```bash
# Installs globally for every project (bash or zsh)
if [ -e ~/.claude/CLAUDE.md ]; then echo "You already have ~/.claude/CLAUDE.md. Nothing changed."; else mkdir -p ~/.claude && curl -fsSL -o ~/.claude/CLAUDE.md.part https://raw.githubusercontent.com/faizkhairi/claude-code-blueprint/main/CLAUDE.md && mv ~/.claude/CLAUDE.md.part ~/.claude/CLAUDE.md; fi
```

Sudah punya `CLAUDE.md`? Perintah ini tidak mengubahnya. Buka [milik kami](../CLAUDE.md) dan salin aturan yang Anda inginkan ke file Anda.

Dengan itu Claude Code mendapat empat aturan perilaku yang mencegah kesalahan coding AI yang paling umum: **Verify-After-Complete** · **Diagnose-First** · **Plan-First** · **Verify-Before-Exit-Plan**, berlaku di setiap proyek di mesin Anda. Itulah seluruh langkah pertamanya; coba dulu, lalu kembali untuk menambah. Lihat [di mana konfigurasi sebaiknya ditempatkan](../GETTING-STARTED.md#where-config-belongs-project-vs-personal) jika Anda juga menginginkan konvensi khusus proyek.

<details>
<summary><strong>Ingin lebih dari sekadar CLAUDE.md?</strong> (hooks, agents, settings)</summary>

Setelah CLAUDE.md berjalan, tambahkan sisanya. Cara termudah: jalankan installer dari salinan hasil clone/fork:

```bash
./setup.sh --preset=standard
```

Atau minta Claude yang mengerjakannya: tempel ke sesi Claude Code: *"Set up the Claude Code Blueprint. Install CLAUDE.md to ~/.claude/CLAUDE.md, set up hooks and settings in ~/.claude/. Show me each step. If I already have a CLAUDE.md or settings.json, keep what is in them and add to them; do not replace them."*

Untuk semua opsi instalasi (fork / clone / cherry-pick / preset) beserta daftar periksa verifikasi, lihat **[SETUP.md](../SETUP.md)**.
</details>

**Baru mengenal Claude Code, atau ingin versi dengan panduan?** **[Panduan pemula](../GETTING-STARTED.md)** menuntun Anda langkah demi langkah melalui hal yang sama. Penasaran blueprint ini cocok untuk siapa? Lihat [Who Is This For](#who-is-this-for) di bawah.

Jika ini membuat Anda tidak perlu mengerjakan ulang, [sebuah bintang](https://github.com/faizkhairi/claude-code-blueprint) membantu orang lain menemukannya.

---

## What It Costs You (Token Budget)

Setiap file yang Anda salin menjadi biaya konteks berulang di setiap sesi. Berikut biaya tiap komponen dan kapan ia dimuat, supaya Anda bisa memutuskan apa yang perlu ditambahkan. Angka diukur dari file aslinya (~4 karakter per token):

| Komponen | Biaya token | Kapan dimuat |
|-----------|-----------|---------------|
| **CLAUDE.md** | ~3400 | Setiap sesi dimulai |
| **Rule yang selalu aktif** (session-lifecycle) | ~770 | Setiap sesi |
| **Rule dengan cakupan path** (testing, schema, api) | ~1070-1670 | Hanya saat mengedit file yang cocok, selain itu **nol** |
| **Sebuah skill** (review-full, test-check, deploy-check) | ~540-1490 | Hanya saat frasa pemicunya dipakai |
| **Hooks** (semuanya) | **Hampir nol** | Berjalan di luar konteks Claude; hanya catatan singkat yang dikirim balik oleh sebagian hook yang memakai token |
| **Sebuah agent** (per pemanggilan) | Seluruh context window | Hanya saat Anda memanggilnya |

**Ekonominya:** hooks hampir tidak memakai token, dan rule dengan cakupan path tidak memakan biaya sampai Anda menyentuh file yang cocok. Dengan preset minimal, beban dasar yang berulang hanyalah CLAUDE.md (~3400 token, kira-kira 2-7% dari sesi biasa); preset full menyimpan ~6800 token di konteks ([per preset](../docs/BENCHMARKS.md#always-loaded-per-preset)). Satu siklus pengerjaan ulang yang berhasil dicegah menghemat jauh lebih banyak dari itu. Lihat [rincian lengkap dan perhitungan penghematan](../docs/BENCHMARKS.md#token-cost-per-component).

---

## Who Is This For?

**Developer mana pun, framework apa pun, level kemampuan apa pun.** Blueprint ini mengatur perilaku Claude Code; ia tidak peduli bahasa atau framework apa yang dipakai proyek Anda.

| Anda | Mulai dari sini | Waktu hingga manfaat terasa |
|---------|-----------|---------------|
| **Pemula total** | [Start Here](../GETTING-STARTED.md#new-to-claude-code-start-here) | 1 menit: cukup salin CLAUDE.md |
| **Developer solo, proyek kecil** | [CLAUDE.md](../CLAUDE.md) + 2 hooks | 5 menit |
| **Startup kecil (2-5 developer)** | Di atas + shared rules + 2-3 agents | Lihat [Team Setup](../GETTING-STARTED.md#setting-up-for-teams) |
| **Tim mapan (5+ developer)** | Blueprint lengkap, disesuaikan | Fork, kustomisasi, commit konfigurasi bersama |
| **Sedang belajar coding** | Hanya [GETTING-STARTED.md](../GETTING-STARTED.md) | Abaikan agents/skills/memory sampai terbiasa |
| **Datang dari tool lain** | [CROSS-TOOL-GUIDE.md](../docs/CROSS-TOOL-GUIDE.md) | Konsepnya bisa dibawa ke Claude Code; lihat bagian *Copilot/Cursor in depth* |

### Your Progression

Berkembanglah sesuai kebutuhan: mulai dengan CLAUDE.md (di atas), tambahkan beberapa hooks, lalu tambahkan agents/skills/rules seiring alur kerja Anda matang. Preset `core` adalah langkah tengah yang baik. Urutan tepatnya ada di [Recommended adoption path](#recommended-adoption-path) di bawah, dan [Presets](../docs/PRESETS.md) berisi konfigurasi siap salin untuk setiap tingkat.

---

## What Makes This Different

Repo lain menjejali Anda dengan puluhan agent. Kami memberi Anda **12**, dan menjelaskan alasan keberadaan masing-masing.

| Blueprint ini | Repo konfigurasi generik |
|---------------|---------------------|
| Setiap komponen punya [battle story](../docs/WHY.md) yang menjelaskan mengapa ia ada | Konfigurasi tanpa konteks |
| [4 aturan perilaku](../CLAUDE.md) yang mencegah kesalahan coding AI | Daftar setelan untuk disalin |
| [Panduan lintas tool](../docs/CROSS-TOOL-GUIDE.md) untuk 10 tool lain (Copilot, Cursor, Cline, Roo Code, OpenCode, dan lainnya) | Hanya untuk satu tool |
| [Ramah pemula](../GETTING-STARTED.md) dengan 6 persona adopsi | Mengasumsikan sudah ahli |
| [Hooks yang sudah smoke-test](../hooks/test-hooks.sh) dengan lebih dari 1000 pemeriksaan otomatis | Skrip tanpa pengujian |
| Mengutamakan keamanan: [panduan penempatan konfigurasi](../GETTING-STARTED.md#where-config-belongs-project-vs-personal), peringatan privasi, [graceful degradation](../agents/README.md#agents-are-not-infallible) | Tanpa panduan keamanan |
| [Framework-agnostic](../FAQ.md#what-framework-or-language-does-this-work-with): berjalan dengan bahasa dan stack apa pun | Mengasumsikan bahasa/framework tertentu |

---

## What's Inside

<details>
<summary><strong>12 Agents</strong>: Subagent khusus dengan tingkatan model (opus/sonnet/haiku)</summary>

&nbsp;

| Agent | Model | Peran |
|-------|-------|------|
| project-architect | opus | Desain sistem, keputusan arsitektur, pemilihan teknologi |
| backend-specialist | sonnet | Endpoint API, service, operasi database, middleware |
| frontend-specialist | sonnet | Komponen UI, manajemen state, form, styling |
| code-reviewer | sonnet | Kualitas kode, pola, praktik terbaik (dimaksudkan read-only) |
| security-reviewer | sonnet | OWASP Top 10, celah autentikasi, serangan injection (dimaksudkan read-only) |
| db-analyst | sonnet | Analisis skema, optimasi query, perencanaan migrasi (dimaksudkan read-only) |
| devops-engineer | sonnet | Konfigurasi deployment, CI/CD, Docker, infrastruktur (dimaksudkan read-only) |
| qa-tester | sonnet | Unit test, integration test, E2E test |
| verify-plan | sonnet | Verifikasi rencana 7 poin yang bersifat mekanis (dimaksudkan read-only) |
| docs-writer | haiku | README, dokumentasi API, changelog, dokumentasi arsitektur |
| architecture-reviewer | sonnet | Arah dependensi, god file, dead code, modularitas (dimaksudkan read-only) |
| memory-curator | sonnet | Mengaudit direktori memory untuk mencari file yatim, indeks yang melenceng, link rusak, dan entri usang (hanya melapor) |

"Dimaksudkan read-only" berarti `permissionMode: plan`, yang hanya berlaku jika sesi utama Anda berjalan dalam mode default atau dontAsk; agent yang menyetel `memory` tetap bisa menulis. Lihat [agents/README.md](../agents/README.md) untuk permission mode, tingkatan biaya relatif, field frontmatter, dan maxTurns. Alias `opus`, `sonnet` dan `haiku` mengarah ke model terbaru di setiap keluarganya di Anthropic API, sehingga file agent tidak perlu diubah saat model baru dirilis.

</details>

<details>
<summary><strong>22 Skills</strong>: Workflow yang dipicu bahasa alami (masing-masing juga bisa dijalankan sebagai perintah `/name`)</summary>

&nbsp;

| Kategori | Skills | Pemicu |
|----------|--------|----------|
| Kualitas kode | review-full, review-diff | "is this secure?", "scan diff", "check for vulnerabilities" |
| Review PR | pr-review | "review this PR", "review PR #N", "post a PR review" |
| Pengujian | test-check, e2e-check | "run the tests", "browser test", "are tests passing?" |
| Deployment | deploy-check | "deploy", "push to prod", "ready to ship" |
| Perencanaan | sprint-plan, elicit-requirements, self-audit | "let's build", "new feature", "audit yourself", "did you check everything?" |
| Analisis dampak | blast-radius | "blast radius", "what does this break?", "who uses this?" |
| Dokumen proyek | delivery-docs | "what project documents are missing?", "write the handover report", "risk log" |
| Sesi | load-session, save-session, session-end, save-diary | Awal/akhir sesi, "save", "bye", "done" |
| Proyek | scaffold-project, register-project, status, changelog | "new project", "status", "changelog" |
| Database | db-check | "check the schema", "validate models" |
| Debugging | diagnose-before-finding | "diagnose", "root cause", "is this a bug?", "must fix" |
| Utilitas | tech-radar | "what's new?", "should we upgrade?" |

Lihat [skills/README.md](../skills/README.md) untuk kustomisasi dan pengaturan variabel placeholder.

</details>

<details>
<summary><strong>21 Hooks</strong>: Otomasi siklus hidup yang deterministik (selalu terpicu, tidak seperti aturan CLAUDE.md yang prioritasnya bisa diturunkan model)</summary>

&nbsp;

| Event | Hook | Tujuan |
|-------|------|---------|
| SessionStart | session-start.sh | Menyuntikkan konteks workspace |
| InstructionsLoaded | instructions-loaded.sh | Mencatat rule mana yang dimuat dan alasannya |
| PreToolUse (Bash, PowerShell) | block-git-push.sh | Memblokir push ke domain yang Anda daftarkan (tidak ada server nyata yang diblokir sebelum Anda menambahkannya) |
| PreToolUse (Bash, PowerShell) | pre-commit-secret-scan.sh | Memblokir commit yang berisi secret |
| PreToolUse (Write/Edit) | protect-config.sh | Menjaga konfigurasi linter/build |
| PreToolUse (Write/Edit) | protect-claude-settings.sh | Meminta konfirmasi untuk perubahan pada key keamanan di settings.json Anda sendiri, dan menandai rule allow yang tidak berfungsi untuk path yang dilindungi |
| PreToolUse (Write/Edit/Bash) | agent-write-guard.sh | Menjaga agent read-only tetap read-only di setiap permission mode |
| PreToolUse (ExitPlanMode) | guard-exit-plan.sh | Menolak keluar dari plan mode sebelum rencana memuat self-audit-nya |
| PostToolUse (Write/Edit) | notify-file-changed.sh | Pengingat verifikasi |
| PostToolUse (Write/Edit) | no-dash-check.sh | Memperingatkan pelanggaran gaya penulisan (contoh: em-dash) |
| PostToolUse (Bash) | post-commit-review.sh | Review setelah commit |
| PostToolUse (Agent/Task) | verify-subagent-findings.sh | Memperlakukan temuan subagent sebagai hipotesis yang harus diverifikasi |
| PostToolUse (semua tool) | context-budget.sh | Memperingatkan sekali pada 60% dan 85% anggaran konteks, dibaca dari transkrip |
| PostToolUseFailure (MCP) | mcp-failure-hint.sh | Panduan cadangan saat tool MCP gagal |
| PreCompact | precompact-state.sh | Menyerialisasi state ke disk + memberi tahu ringkasan kompaksi apa yang harus dipertahankan |
| Stop | cost-tracker.sh + session-checkpoint.sh | Metrik + simpan state |
| Stop | stop-verify-ran.sh | Mengembalikan Claude satu kali jika ia mengubah kode tanpa menjalankan pemeriksaan sesudahnya |
| StopFailure (opsional) | limit-resume.sh | Melanjutkan sesi secara otomatis setelah batas pemakaian 5 jam direset |
| SessionEnd | session-checkpoint.sh | Penyimpanan akhir yang terjamin |

2 di antaranya adalah skrip utilitas: `verify-mcp-sync.sh` (pemeriksa konfigurasi MCP) dan `status-line.sh` (status branch/proyek), keduanya di-deploy oleh preset full. Ada juga satu tool pendamping `check-no-dash-file.py` (pembersih gaya penulisan sebelum posting untuk hook `no-dash-check.sh`). File terakhir di folder itu adalah `test-hooks.sh`, harness pengujian lokal, dijalankan dengan `bash hooks/test-hooks.sh` untuk memverifikasi semua hooks. File ini satu-satunya yang tidak di-deploy ke `~/.claude/hooks/`, dan tidak dihitung dalam total "21 hooks".

Jalankan `bash hooks/test-hooks.sh` untuk memverifikasi semua hooks lolos (lebih dari 1000 pemeriksaan otomatis).

Lihat [hooks/README.md](../hooks/README.md) untuk siklus hidup lengkap, panduan pengujian, dan prinsip desain.

</details>

<details>
<summary><strong>6 Rules</strong>: Batasan perilaku dengan cakupan path (hanya dimuat saat mengedit file yang cocok)</summary>

&nbsp;

| Rule | Aktif pada | Tujuan |
|------|-------------|---------|
| api-endpoints | `**/server/api/**/*.{js,ts}` | Konvensi route API |
| database-schema | `**/prisma/**`, `**/drizzle/**`, `**/migrations/**` | Pola desain skema |
| testing | `**/*.test.*`, `**/*.spec.*` | Konvensi penulisan test |
| testing-general | `**/*.test.*`, `**/*.spec.*` | Konvensi pengujian yang tidak terikat framework (pendamping testing) |
| session-lifecycle | Selalu | Perilaku awal/akhir sesi |
| memory-session | `**/memory/**` | Manajemen sesi repositori memory |

Lihat [rules/README.md](../rules/README.md) untuk membuat rule kustom.

</details>

**Juga disertakan:**

| Komponen | Tujuan |
|-----------|---------|
| [**CLAUDE.md**](../CLAUDE.md) | Template aturan perilaku yang teruji di lapangan |
| [**Settings Template**](../examples/settings-template.json) | Konfigurasi lengkap hook + permission. Daftar allow menyetujui lebih dulu interpreter dan alat jaringan, jadi tinjau isinya |
| [**Memory System**](../memory/) | Fitur bawaan yang bersifat opt-in: Claude mengingat preferensi dan konteks sesi lintas eksekusi (diabaikan git demi privasi) |

---

## Philosophy

1. **Hooks untuk penegakan, CLAUDE.md untuk panduan**: Hooks terpicu secara deterministik setiap kali. Instruksi CLAUDE.md diikuti hampir sepanjang waktu, tetapi tidak dijamin; model bisa lupa atau menurunkan prioritas sebuah aturan. Jika sesuatu HARUS terjadi, jadikan hook.

2. **Pengetahuan yang dibatasi per agent, bukan beban global**: Prinsip desain berada di agent frontend, bukan di konteks setiap sesi. Pola keamanan berada di security-reviewer, bukan di CLAUDE.md.

3. **Konteks adalah mata uang**: Setiap token yang dimuat ke konteks adalah token yang tidak tersedia untuk kode Anda. Jaga MEMORY.md di bawah 100 baris. Pindahkan sisanya ke file topik. Gunakan rule dengan cakupan path agar rule yang tidak relevan tidak dimuat.

4. **Hooks gratis, konteks murah**: 21 skrip hook hampir tidak memakai token (berjalan di luar konteks Claude, hanya catatan singkat dari sebagian hook yang memakainya). CLAUDE.md menambah ~3400 token per sesi, kira-kira 2-7% dari sesi biasa. Blueprint ini menghemat lebih banyak token daripada yang dikeluarkannya dengan mencegah siklus pengerjaan ulang. Lihat [BENCHMARKS.md](../docs/BENCHMARKS.md#token-cost-per-component).

5. **Teruji di lapangan, bukan teoretis**: Setiap rule di repo ini ada karena sesuatu berjalan salah tanpanya. "MENGAPA" lebih penting daripada "APA".

---

## Getting Started

[Quick Start](#quick-start) di atas adalah jalur cepat: salin `CLAUDE.md` dan Anda langsung jalan dalam 60 detik. Untuk langkah berikutnya, pilih dokumen yang cocok untuk Anda: **baru mengenal Claude Code?** Baca **[GETTING-STARTED.md](../GETTING-STARTED.md)** (konsep + panduan langkah demi langkah). **Hanya butuh perintah instalasi dan preset?** Langsung ke **[SETUP.md](../SETUP.md)** (semua opsi + daftar periksa verifikasi). Untuk menghapusnya nanti, ikuti [Uninstall](../SETUP.md#uninstall).

Lalu kembangkan sisanya dengan urutan ini:

### Recommended adoption path

1. **Mulai dengan [CLAUDE.md](../CLAUDE.md)**: template aturan perilaku. Dampak terbesar tanpa pengaturan apa pun.
2. **Tambahkan 2-3 hooks**: [`protect-config.sh`](../hooks/protect-config.sh) + [`notify-file-changed.sh`](../hooks/notify-file-changed.sh) + [`cost-tracker.sh`](../hooks/cost-tracker.sh). Salin ke `~/.claude/hooks/` lalu sambungkan ke [`settings.json`](../examples/settings-template.json).
3. **Baca [WHY.md](../docs/WHY.md)** untuk memahami alasannya; adaptasi, jangan menyalin mentah-mentah.
4. **Tambahkan agents** seiring alur kerja Anda matang, mulai dari `verify-plan` dan `code-reviewer`.
5. **Siapkan [memory system](../memory/)** saat Anda butuh persistensi lintas sesi, opt-in saat menjalankan `./setup.sh` (jawab Y).

---

## Deep Dives

| | | |
|:--|:--|:--|
| **[Architecture](../docs/ARCHITECTURE.md)** | **[Settings Guide](../docs/SETTINGS-GUIDE.md)** | **[Battle Stories](../docs/WHY.md)** |
| Desain sistem, siklus hidup hook, hubungan antarkomponen | Setiap env var, permission, dan hook dijelaskan beserta alasannya | Insiden dan pelajaran di balik setiap komponen |
| **[Benchmarks](../docs/BENCHMARKS.md)** | **[Presets](../docs/PRESETS.md)** | **[Cross-Tool Guide](../docs/CROSS-TOOL-GUIDE.md)** |
| Penghematan token, dampak biaya, metrik kualitas | Konfigurasi siap salin untuk solo, tim, dan CI/CD | Copilot, Cursor, Cline, Roo Code, OpenCode, dan lainnya (10 tool lain) |
| **[FAQ](../FAQ.md)** | **[Getting Started](../GETTING-STARTED.md)** | **[Troubleshooting](../TROUBLESHOOTING.md)** |
| Jawaban atas pertanyaan teratas dari komunitas | Dari nol hingga produktif dalam 30 menit | Masalah umum dan solusinya |
| **[Setup Guide](../SETUP.md)** | **[Case Studies](../docs/CASE-STUDIES.md)** | **[Roadmap](../docs/ROADMAP.md)** |
| Installer otomatis + daftar periksa verifikasi | Kisah para pengguna dan metrik sebelum/sesudah (entri pertama milik maintainer sendiri; kiriman dari pengguna lain dipersilakan) | Arah proyek dan rencana berikutnya |
| **[Self-Monitoring](../docs/SELF-MONITORING.md)** | | |
| Pola opsional: gitleaks pre-commit + agent memory-curator | | |

---

## Common Questions

**Cocok dengan framework saya?** Ya. Blueprint ini framework-agnostic: yang dikonfigurasi adalah Claude Code, bukan stack Anda. [Selengkapnya...](../FAQ.md#what-framework-or-language-does-this-work-with)

**Terlalu rumit untuk saya?** Tidak. Mulai dengan satu file (CLAUDE.md). Tambah lagi hanya saat Anda membutuhkannya. [Selengkapnya...](../FAQ.md#im-a-juniorintermediate-developer-is-this-for-me)

**Paket mana yang saya butuhkan?** Berjalan di Pro, Max, Team, Enterprise, dan API. Hooks gratis di semua paket. [Selengkapnya...](../FAQ.md#which-claude-code-plan-do-i-need-does-this-work-with-pro--max--api)

**Dikirimi tautan ini oleh rekan kerja?** Mulai di sini: [quickstart untuk rujukan](../FAQ.md#a-colleague-sent-me-this-link-what-do-i-do-first).

---

<details>
<summary><strong>Plugin Compatibility</strong></summary>

&nbsp;

Blueprint ini dirancang sebagai **konfigurasi mandiri**; tidak memerlukan plugin. Bahkan, plugin bisa mengganggu setup kustom:

**Masalah yang diketahui:**
- **Plugin yang mengubah CLAUDE.md** bisa menimpa aturan perilaku kustom Anda
- **Plugin yang menambahkan hooks** pada event yang sama (misalnya Stop, PreToolUse) akan menumpuk dengan hooks Anda; ini bisa menyebabkan perlambatan atau instruksi yang saling bertentangan
- **Plugin yang menyuntikkan konteks** memakan token dari context window Anda, sehingga ruang untuk agents dan memory system Anda berkurang
- **Plugin server MCP** cocok dipakai bersama setup ini: mereka menambah tool, bukan rule, jadi tidak ada konflik

**Opsional: empat guard hook sebagai plugin.** Jika Anda hanya menginginkan guard-nya (block-git-push, pre-commit-secret-scan, protect-config, protect-claude-settings) tanpa sisanya, pasang dari marketplace milik repo ini sendiri:

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install blueprint-guards@claude-code-blueprint
```

Plugin ini hanya membawa hooks: tanpa CLAUDE.md, agents, skills, atau rules. Pilih satu jalur untuk guard: jika `setup.sh` sudah memasangnya ke `~/.claude/settings.json`, mengaktifkan plugin juga akan menjalankan setiap guard dua kali, dan `bash setup.sh --doctor` akan memperingatkan hal itu. Daftar domain yang diblokir oleh block-git-push hanya berisi placeholder `internal.example.com` sampai Anda mengaturnya sendiri dengan `/plugin configure blueprint-guards@claude-code-blueprint`. Sebelum itu, tidak ada push ke server nyata yang diblokir. Detail: [plugins/blueprint-guards](../plugins/blueprint-guards/README.md).

**Opsional: dua skill teruji sebagai plugin.** `diagnose-before-finding` memeriksa temuan sebelum Claude menyebutnya bug. `elicit-requirements` menanyakan apa yang harus dilakukan sebuah fitur sebelum Claude membuatnya.

```
/plugin marketplace add faizkhairi/claude-code-blueprint
/plugin install faizkhairi-claude-code-blueprint@claude-code-blueprint
```

Isinya hanya kedua skill itu dalam bentuk teks biasa: tanpa hooks, skrip, atau server. Jika `setup.sh` sudah menyalin skill ini, jangan pasang pluginnya, karena Claude Code akan menampilkan masing-masing dua kali. Hasil pengujian: [plugins/blueprint-skills](../plugins/blueprint-skills/README.md).

**Rekomendasi:** Jika Anda mengadopsi blueprint ini, audit plugin yang terpasang dan nonaktifkan yang:
1. Menimpa CLAUDE.md atau hooks di settings.json
2. Menyuntikkan prompt pada SessionStart (bentrok dengan rule session-lifecycle Anda)
3. Menambahkan permission luas yang menembus pembatasan permission Anda

Setup kustom > plugin generik, karena setup Anda mengodekan pengetahuan domain proyek ANDA. Plugin tidak bisa mengetahui arsitektur Anda, konvensi tim Anda, atau batasan produksi Anda.

</details>

---

## Acknowledgments

Pola memory system di blueprint ini terinspirasi oleh [Project-AI-MemoryCore](https://github.com/Kiyoraka/Project-AI-MemoryCore) karya Kiyoraka, sebuah arsitektur memori AI yang komprehensif dengan 11 ekstensi fitur (manajemen proyek LRU, konsolidasi memori, echo recall, dan lainnya). Jika Anda menginginkan memory system yang lebih mendalam dan kaya fitur daripada versi bawaan yang ringkas di sini, kunjungi proyek tersebut.

**Perbedaannya:** Blueprint ini mencakup *seluruh konfigurasi Claude Code* (agents, skills, hooks, rules, settings) dan menyertakan memory bawaan yang bersifat opt-in di `memory/`. Project-AI-MemoryCore fokus mendalam pada lapisan memori; keduanya saling melengkapi, bukan bersaing.

## Press

Ingin menulis tentang Claude Code Blueprint? [PRESS.md](../PRESS.md) berisi deskripsi, fakta, dan gambar yang bisa Anda gunakan ulang.

## License

MIT
