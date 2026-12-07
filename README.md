# TerminalSQL

> Web-based SSH Terminal · SQL Query Editor · SFTP Manager · Native Desktop App Paradigm.

![Version](https://img.shields.io/badge/Version-1.5.33-purple)
![Stack](https://img.shields.io/badge/Backend-Node.js%20%2B%20Fastify-green)
![Stack](https://img.shields.io/badge/Frontend-React%20%2B%20Vite-blue)
![Database](https://img.shields.io/badge/Engines-MySQL%20%7C%20PostgreSQL%20%7C%20ClickHouse%20%7C%20SQLite-orange)
![Security](https://img.shields.io/badge/Security-AES--256--GCM%20%2B%20Argon2-red)
![Deployment](https://img.shields.io/badge/Deployment-Systemd%20%7C%20Docker%20%7C%20Offline%20Air--Gapped-success)

---

## Overview

TerminalSQL brings the productivity and density of enterprise desktop clients directly into a lightweight, high-performance web application. It runs either as a single unified service or containerized via Docker.

---

## Key Features

| Module | Capabilities |
|--------|-------------|
| 🖥️ **SSH Terminal** | xterm.js v5 with WebGL acceleration, multi-tab session management, terminal resize, auto-reconnect, SSH Bastion / Jump Host tunneling, **HTTP Streaming Tunnel Fallback** (bypasses corporate proxies / firewalls blocking WebSocket code 1006), **Live Active Status Dot** (sidebar & header indicator reflects real live socket state, automatically clearing on disconnect), **2-minute detached session grace period**, **Terminal Session Log Downloader**, and **Mobile Virtual Touch Keypad**. |
| 🪟 **Zero-Reconnect Split Screen** | Drag-and-drop tab splitting (`Split Down` & `Split Right`) with visual drop zone suggestions. Sessions and WebSockets persist seamlessly across layout splits without disconnecting. |
| 🗄️ **Database Engine** | Native drivers for **ClickHouse**, **PostgreSQL**, **MySQL**, and **SQLite**. Monaco Editor SQL execution, clean query text, backend limit injection (respects user-defined LIMIT, with defaults 100, 200, 500, 1000, Unlimited), automatic connection pool lifecycle management, **SQL Editor Draft Auto-Save** (persists query across page reloads), and **SQL Script Templates & Snippets Library** (SQLite server-backed CRUD). |
| ⌨️ **Monaco `Ctrl+Enter` Execution** | Press `Ctrl+Enter` (or `Cmd+Enter`) inside Monaco Editor or anywhere in the tab to instantly execute the highlighted SQL selection, or the entire statement if unselected. |
| 🌐 **Resilient ClickHouse Support** | Direct `SELECT 1` ping verification that bypasses proxy `/ping` path restrictions. Scoped schema introspection preventing client timeouts on large enterprise clusters. |
| 🔒 **Safe Mode** | Read-Only safety lock enabled by default with a dedicated amber toolbar badge preventing unintended DDL/DML mutations. |
| 📊 **High-Density Results Table** | Smooth horizontal and vertical scrolling with CSS `sticky` headers and sticky `#` row index. Cell value click-to-copy, column sorting, and instant row search filtering with live match counters. |
| 📤 **Advanced Export Suite** | **Semicolon (`;`) default** CSV delimiter (standard enterprise / Excel format). Quick export dropdown for Comma (`,`), Tab (`\t`), Pipe (`\|`), JSON, and an Advanced Export Modal with live formatted previews, custom quotes, and header toggles. |
| 🌳 **Hierarchical Schema Navigator** | Centralized left sidebar with database trees categorized into **Tables**, **Foreign Tables**, **Views**, and **Materialized Views** with structured icons and column introspection. |
| 📁 **SFTP File Manager** | Native Desktop paradigm remote file explorer with single & dual-pane views, resizable sticky columns, column sorting, in-folder search/filter, direct PC downloads, desktop drag & drop uploads, archive inspection, and instant quick view previews. |
| 📱 **Mobile & Zoom Responsive** | Adaptive off-canvas drawer navigation for mobile viewports (`< 768px`), responsive toolbar wrapping, and zoom scalability up to 200%. |
| 🛡️ **Native Desktop App Guard** | Complete elimination of default browser context menus in favor of dark custom context menus. Blocks accidental browser back/forward gestures from mouse side buttons (Mouse 4/5), trackpad swipes (`overscroll-behavior: none`), and `Alt+ArrowLeft`. |
| 🔐 **Enterprise Security** | AES-256-GCM encryption for stored connection credentials, Argon2id password hashing, JWT in `httpOnly; SameSite=Strict` cookies, CORS origin filtering via `ALLOWED_ORIGINS`, and TOTP MFA. |

---

## Deployment Methods Comparison

TerminalSQL supports multiple deployment paradigms depending on your target infrastructure:

| Method | Target Infrastructure | Internet Required? | Process Manager | Default Ports | Best Suited For |
|--------|----------------------|--------------------|-----------------|---------------|-----------------|
| **Method 1: Local / Development** | Workstation (Linux / macOS / WSL) | Yes (first install) | Node.js / tsx | UI: `5175`, API: `3002` / `5176` | Development, testing, local workstation |
| **Method 2: Native Linux Daemon** | Production Linux Server | Yes (first install) | systemd daemon (`terminalsql.service`) | Unified: `5176` | High performance, single bare-metal server |
| **Method 3: Docker Compose (Online)** | Server with Docker & Internet | Yes | Docker Engine / Compose | UI: `5175`, API: `3002` | Standard containerized environments |
| **Method 4: Docker Compose (Offline / Air-Gapped)** | On-Premise Server with NO Internet | **NO (100% Offline)** | Docker Engine / Compose | UI: `5175`, API: `3002` | Isolated banking / telco / intranet servers |

---

## Installation & Deployment Guides

### Method 1: Local Development / Manual Run

Prerequisites: Node.js 20+, npm, and basic build tools (`gcc`, `g++`, `make`, `python3`).

```bash
# 1. Clone repository and enter directory
cd terminalsql

# 2. Run automated setup (generates master keys and installs dependencies)
bash setup.sh

# 3. Start development servers with hot-reload
./start.sh
```

Aplikasi langsung aktif di:
- **Web UI**: `http://localhost:5175`
- **Backend API**: `http://localhost:3002/api/health`

---

### Method 2: Native Linux Server Deployment (Systemd Daemon)

Digunakan pada server Linux (Rocky Linux, RHEL, CentOS, Ubuntu, Debian) sebagai service background mandiri.

#### 2A. One-Click Sync & Deploy (Dari Laptop / Workstation)
Jika Anda memiliki akses SSH ke server target:

```bash
# Otomatis build lokal, sinkronisasi file, dan restart daemon systemd di server
./sync_to_server.sh
```

#### 2B. Manual Installation di Server (From Scratch)
Jika Anda login langsung di server via SSH:

```bash
# 1. Pastikan Node.js 20 terpasang di server
node -v # >= 20.x

# 2. Masuk ke direktori aplikasi
cd /root/dashboard/terminalsql

# 3. Jalankan setup awal untuk generate .env.local dan install dependencies
bash setup.sh

# 4. Build frontend dan backend
npm run build

# 5. Pasang service systemd
cat > /etc/systemd/system/terminalsql.service << 'EOF'
[Unit]
Description=TerminalSQL Production Server Daemon
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/root/dashboard/terminalsql
ExecStart=/usr/local/bin/node /root/dashboard/terminalsql/backend/dist/index.js
Restart=always
RestartSec=3
Environment=NODE_ENV=production
Environment=PORT=5176
EnvironmentFile=-/root/dashboard/terminalsql/.env.local

[Install]
WantedBy=multi-user.target
EOF

# 6. Aktifkan dan jalankan service
systemctl daemon-reload
systemctl enable --now terminalsql
```

#### 2C. Mengelola Service di Server (`manage.sh`)
```bash
./manage.sh status     # Cek status dan healthcheck
./manage.sh restart    # Restart service
./manage.sh logs       # Stream real-time log (Ctrl+C untuk keluar)
./manage.sh rebuild    # Rebuild native modul C++ better-sqlite3
```

---

### Method 3: Docker & Docker Compose (Standard / Online)

Digunakan pada server yang memiliki Docker Engine dan koneksi internet publik:

```bash
# 1. Pastikan file .env.local sudah tersedia
bash setup.sh

# 2. Build dan jalankan container di background
docker compose up -d --build

# 3. Cek status container
docker compose ps
```

- **Web UI**: `http://<IP-SERVER>:5175`
- **Backend Health**: `http://<IP-SERVER>:3002/api/health`

---

### Method 4: Docker & Docker Compose (Offline / On-Premise Air-Gapped)

Digunakan khusus untuk server on-premise perusahaan (seperti perbankan / telekomunikasi / server tanpa akses internet publik).

> [!IMPORTANT]
> Di server tanpa internet, **JANGAN** menggunakan flag `--build` karena server tidak bisa mendownload image dari Docker Hub atau npm registry. Gunakan metode image transfer berikut:

#### 4A. One-Click Offline Deploy Script (Paling Mudah)
Dari komputer workstation lokal Anda yang memiliki akses SSH ke server on-premise:

```bash
# 1. Smart Sync (Otomatis mendeteksi perubahan: build & transfer jika ada kode baru, fast-sync jika hanya metadata)
./sync_to_docker.sh

# 2. Force Rebuild & Full Transfer (Memaksa build ulang dan upload penuh 146MB)
./sync_to_docker.sh force
```

> [!TIP]
> **Smart Hash Diffing & Fast-Sync Mode:**
> Script secara otomatis melacak checksum perubahan kode sumber (`.last_built_source_hash`). Jika source code tidak berubah, sinkronisasi hanya memakan waktu **~2 detik** untuk mentransfer file konfigurasi & metadata (~6 KB) tanpa mengupload ulang image 150MB. Arsip image Docker disimpan permanen di `./docker-images/terminalsql-images.tar.gz`.

**Perintah Manajemen Server Offline:**
```bash
./sync_to_docker.sh status    # Cek status container & healthcheck di server remote
./sync_to_docker.sh logs      # Stream log real-time dari server remote
./sync_to_docker.sh restart   # Restart container di server remote
./sync_to_docker.sh stop      # Stop container di server remote
```

#### 4B. Manual Air-Gapped Transfer (Tanpa Script / Menggunakan USB atau SCP)
Jika Anda ingin mengeksekusi langkah demi langkah secara manual:

1. **Di Komputer Workstation (Lokal):**
   ```bash
   # Build image lokal
   docker compose build
   
   # Simpan image ke file tar terkompresi
   docker save terminalsql-backend:latest terminalsql-frontend:latest | gzip > terminalsql-images.tar.gz
   
   # Transfer file ke server on-premise
   scp terminalsql-images.tar.gz root@<IP-SERVER>:/root/docker_compose/terminalsql/
   ```

2. **Di Server On-Premise (Offline):**
   ```bash
   cd /root/docker_compose/terminalsql
   
   # Load image ke Docker daemon lokal server (100% offline)
   docker load -i terminalsql-images.tar.gz
   rm -f terminalsql-images.tar.gz
   
   # Pastikan permission folder data SQLite writable
   chmod -R 777 backend/data
   
   # Jalankan container
   docker compose up -d
   ```

Lihat [DOCKER_GUIDE.md](file:///home/pi/zabbixboy/terminalsql/DOCKER_GUIDE.md) untuk detail arsitektur container dan backup/restore.

---

## Firewall & Port Configuration

Pastikan port berikut telah diizinkan pada firewall server Anda:

| Port | Protocol | Usage | Mode |
|------|----------|-------|------|
| `5176` | TCP | Unified Web UI & Backend API | Systemd Native |
| `5175` | TCP | Nginx Web Frontend | Docker Compose |
| `3002` | TCP | Fastify Backend API & WebSocket | Docker Compose |

### Membuka Port di Linux Server:
```bash
# RHEL / Rocky Linux / CentOS (firewalld):
firewall-cmd --add-port=5175/tcp --permanent
firewall-cmd --add-port=3002/tcp --permanent
firewall-cmd --add-port=5176/tcp --permanent
firewall-cmd --reload

# Ubuntu / Debian (ufw):
ufw allow 5175/tcp
ufw allow 3002/tcp
ufw allow 5176/tcp
ufw reload
```

---

## Data Storage & User Persistence

Semua data akun, preferensi, riwayat query, dan koneksi database tersimpan secara persisten di database SQLite tertanam:

| Komponen | Lokasi & Penjelasan |
|----------|---------------------|
| 📂 **Database File** | `./backend/data/terminalsql.db` (Host path yang sama persis digunakan oleh Systemd maupun Docker volume mount). |
| 👤 **Tabel Akun (`users`)** | Menyimpan `email`, `password_hash` (**Argon2id** algorithm), `totp_secret`, `totp_enabled`, `created_at`, `last_login`. |
| 🔑 **Tabel Koneksi (`connections`)** | Menyimpan profil SSH, ClickHouse, Postgres, MySQL, dan SFTP. Password dan private key terenkripsi **AES-256-GCM** dengan `ENCRYPTION_KEY`. |
| 📜 **Tabel Template (`sql_templates`)** | Menyimpan template query SQL per database engine beserta parameter substitution. |
| 💾 **Backup & Restore** | Untuk backup seluruh data, Anda hanya perlu menyalin folder `backend/data/` dan file `.env.local`. |

---

## Environment Configuration (`.env.local`)

File konfigurasi kredensial utama (dibuat otomatis oleh `setup.sh` / `sync_to_server.sh` / `sync_to_docker.sh`):

```env
NODE_ENV=production
PORT=3002
FRONTEND_PORT=5175
FRONTEND_URL=http://localhost:5175
ALLOWED_ORIGINS=http://localhost:5175,http://localhost:3002,http://127.0.0.1:5175
JWT_SECRET=<48+ bytes random string dari openssl>
ENCRYPTION_KEY=<tepat 32 bytes AES-256 master key>
DB_PATH=/app/data/terminalsql.db
```

> [!WARNING]
> Jangan pernah mengubah `ENCRYPTION_KEY` setelah membuat koneksi database, karena seluruh password database dienkripsi menggunakan kunci tersebut.

---

## Architecture & Design Guidelines

TerminalSQL tunduk pada standar antarmuka **Native Desktop App Paradigm**:
- **High-Density Typography**: Item sidebar dan tree berukuran compact `11px` (tinggi baris `20px`); toolbar & input `11.5px` ~ `12px`; badge & mono `9.5px` ~ `10px`.
- **Zero Browser Context Menus**: Klik kanan browser default (`Back`, `Forward`, `Reload`, `Inspect`, `View Source`) diblokir 100% di seluruh viewport dan digantikan oleh custom dark context menu (`shadcn/ui` style).
- **Categorized Schema Tree**: Schema database dikelompokkan ke dalam 4 folder standar (Tables, Foreign Tables, Views, Materialized Views).
- **Monaco SQL Priority**: Shortcut `Ctrl+Enter` (dan `Cmd+Enter`) memprioritaskan teks SQL yang di-blok/highlight sebelum mengeksekusi seluruh isi query editor.

---

## Terminal & SSH Interaction Standard (PuTTY Paradigm & Smart Clipboard)

Modul SSH Terminal dirancang dengan interaksi setingkat native desktop terminal (PuTTY / iTerm2):

1. **PuTTY Clipboard Workflow**:
   - **Copy on Select**: Ketika kursor mouse menyeleksi teks pada terminal dan tombol mouse dilepas (`mouseup`), teks yang disorot otomatis disalin ke buffer clipboard aplikasi dan system clipboard OS.
   - **Direct Right-Click Paste**: Klik kanan pada layar terminal langsung mengeksekusi penempelan teks (*paste*) ke cursor shell yang sedang aktif tanpa harus membuka menu dropdown.
   - **Silent No-Op When Empty**: Jika clipboard belum terisi (belum ada teks yang di-copy), klik kanan akan senyap (*silent no-op*) tanpa memunculkan toast error atau popup yang mengganggu.

2. **Intelligent Dynamic Context Menu**:
   - **Kondisi Paste**: Menu **"Paste from Clipboard"** hanya akan muncul jika clipboard sudah memiliki teks salinan. Jika kosong, tombol Paste tidak akan ditampilkan.
   - **Kondisi Copy**: Menu **"Copy Selection"** hanya akan muncul ketika pengguna sedang menyeleksi teks di xterm. Jika tidak ada teks yang diblok, tombol Copy tidak akan muncul.
   - **In-App Persistent Clipboard**: Menggunakan fallback `sessionStorage` internal dan global listener window `copy`, menjamin operasi salin-tempel tetap instan dan berjalan lancar bahkan pada koneksi non-secure HTTP IP (`http://<ip>:5176`).

3. **Terminal Settings & Theme Sync**:
   - **1-Click PuTTY Mode Preset**: Tombol aktivasi instan di modal Appearance & Font Settings yang langsung mengaktifkan opsi *Copy on Select* dan *Right-Click: Direct Paste (PuTTY)*.
   - **Real-Time Cross-Tab Synchronization**: Perubahan font, tema (Tokyo Night, One Dark, Monokai, Nord, Dracula, dsb.), dan mode klik kanan langsung disinkronkan ke seluruh tab terminal yang terbuka tanpa memutuskan koneksi WebSocket shell yang aktif.

---

## SFTP Manager Architecture & High-Density Explorer

1. **True 100% Full-Width Explorer Table**:
   - Menghilangkan celah kosong (*void whitespace*) di sisi kanan tabel. Kolom `Filename` menggunakan model flex `w-auto` yang menyerap sisa lebar viewport secara otomatis dan presisi, menyatu rapi di bawah toolbar.
2. **Dedicated SSH & SFTP Tab Separation**:
   - Host SSH terkelola rapi pada tab navigasi `Terminal`. Akses SFTP untuk server terkait dapat dibuka langsung kapan saja melalui klik kanan -> `Open SFTP Manager`, mencegah duplikasi entri pada tab navigasi `SFTP`.
3. **Resilient SFTP Recovery & Concurrency Guard**:
   - Mekanisme retry otomatis 3x dengan *exponential backoff* menangani `ECONNRESET`, `ETIMEDOUT`, dan `ECONNREFUSED`.
   - Tombol refresh direktori dilengkapi indikator spinner animasi dan state disabled saat proses fetch berlangsung untuk mencegah tabrakan data ganda (*concurrent storms*).

---

## Deployment Separation: Native Linux Server vs Container

| Parameter | Native Linux Server (`./sync_to_server.sh`) | Container Stack (`./sync_to_docker.sh`) |
|---|---|---|
| **Target Host** | `root@10.54.68.230` (atau IP produksi native) | `root@10.54.68.151` (atau server on-premise container) |
| **Path Server** | `/root/dashboard/terminalsql` | `/root/docker_compose/terminalsql` |
| **Metode Sinkronisasi** | **Pure Rsync Delta Source + Dist** (~1-2 detik) | **SHA256 Image Hash Diffing + Fast-Sync** |
| **Eksklusi File** | Bersih 100% dari Docker (`docker-images/`, `*.tar.gz`, `Dockerfile*`, `docker-compose*`) | Mengecualikan file native server (`sync_to_server.sh`, `terminalsql.service`) |
| **Service Engine** | Systemd Daemon (`terminalsql.service`) | Docker Engine & Docker Compose |
| **Port Akses** | `5176` (Unified Web & API) | `5175` (Frontend Nginx) / `3002` (Backend API) |

### Twin-Server Identical Sync (`./sync_all.sh`)
Untuk membuat server **230** (Native) dan **151** (Docker) **kembar identik** baik dari sisi kode aplikasi maupun data SQLite terbaru:
- `./sync_all.sh`: Deploy kode ke 230 & 151, deteksi otomatis file DB (`terminalsql.db` + `-wal`) yang paling baru, buat *online SQLite WAL snapshot* (`better-sqlite3` `.backup()`), lalu mirror ke server satunya.
- `./sync_all.sh --data-only`: Sinkronisasi data DB saja (skip build/deploy aplikasi, aman untuk cronjob otomatis karena hash-checked dan melewati restart jika isi DB sudah identik).
- `./sync_all.sh --master 230` atau `--master 151`: Paksa arah mirror data secara manual.

---

## Changelog & Version History

### [v1.5.33] - 2026-12-07
- **Theme-Adaptive Query History Modal**: Replaced hardcoded dark `zinc`/`black` styling inside the Query History modal (`QueryEditor.tsx`) with semantic theme tokens (`bg-card`, `bg-background`, `bg-muted/25`, `border-border`, `text-foreground`, `text-muted-foreground`), ensuring crisp contrast and clean alignment across both Light and Dark themes.

### [v1.5.32] - 2026-12-07
- **Zero-Loss Session Persistence & In-App Quick Re-Login**: Extended default JWT session duration from `8h` to `7d`. When a session expires (`401`), an in-app re-authentication modal overlays the workspace without unmounting tabs, SQL editors, or losing unsaved queries, complemented by immediate per-tab + per-connection draft persistence (`beforeunload` + `200ms` debounce).
- **SQL Query History (Last 20 Executed Queries)**: Added a dedicated `History` button and modal in `QueryEditor.tsx` displaying the latest 20 executed queries (filterable by SQL text and scoped to This Connection or All Connections), complete with status, row count, duration, timestamp, 1-click Copy, and 1-click Load into Editor.

### [v1.5.31] - 2026-12-04
- **Wider Query Results Search Input**: Expanded the SQL results toolbar search bar (`Search text...`) from `w-36` to `w-56 sm:w-72 md:w-80` in `QueryEditor.tsx`, eliminating placeholder truncation and giving plenty of room for filtering long result values.

### [v1.5.30] - 2026-12-04
- **Universal Deep Sidebar Search**: Upgraded the left sidebar search bar (`ConnectionSidebar.tsx`) to search across connections, folders, tags, loaded database schemas, tables, foreign tables, views, materialized views, and table columns — automatically expanding matching tree branches and adding a 1-click clear (`✕`) button.

### [v1.5.29] - 2026-12-04
- **In-App Twin Mirror Switcher (`230` ⇄ `151`)**: Added a compact server indicator & switcher dropdown in the global header (`AppShell.tsx`) showing the active node (`230 · Native` vs `151 · Docker`), live latency probing (`ms`), and 1-click failover switching if one server feels slow.

### [v1.5.28] - 2026-12-04
- **Twin-Server Identical Sync (`sync_all.sh`)**: Added automated twin synchronization across `10.54.68.230` (Native) and `10.54.68.151` (Docker) to keep both application builds and SQLite databases byte-for-byte identical.
- **Safe Online SQLite WAL Snapshot**: Uses `better-sqlite3`'s online `.backup()` API to merge WAL pages cleanly before mirroring, comparing SHA-256 hashes to skip unnecessary restarts when both servers already match.
- **Data-Only Fast Sync Mode**: Added `--data-only` and `--master 230|151` flags for rapid scheduled or manual database synchronization.

### [v1.5.24] - 2026-11-05
- **Automatic Schema & Database Cache Invalidation**: Editing a database connection's target schema/database in the modal now immediately purges stale frontend caches (`connSchemas`) and broadcasts a `terminalsql:connection-updated` event.
- **Real-Time Sidebar & Tab Synchronization**: Active tree nodes and open SQL Editor tabs automatically synchronize with the newly updated schema/database credentials, eliminating ghost displays of outdated tables.
- **Instant Schema Refresh Controls**: Added one-click manual refresh icons inside the sidebar schema tree header, database selector dropdown, and connection context menus (`Refresh Schema`) for instant on-demand schema reload.
- **PostgreSQL / Citus Catalog Persistence**: Exposed decrypted `database` and `dbType` attributes across backend connection endpoints (`GET /`, `POST /`, `PATCH /:id`), ensuring the UI consistently recognizes database catalog modifications.

### [v1.5.23] - 2026-11-02
- **Documentation & Architectural Standard Update**: Documented the complete PuTTY interaction paradigm, dynamic conditional clipboard context menu, persistent in-app cross-session buffer, SFTP full-width table responsiveness, and pure native vs container deployment separation across `README.md` and `DOCKER_GUIDE.md`.
- **Zero-Error Verified Production Stack**: All TypeScript types, build bundles, and deployment scripts validated with zero compilation warnings.

### [v1.5.22] - 2026-11-02
- **Intelligent Conditional Copy & Paste Context Menu**: Dynamically evaluates clipboard and text selection states. When nothing has been copied yet, the "Paste from Clipboard" action is cleanly omitted; once copied, "Paste" appears immediately. Similarly, "Copy Selection" only renders when text is actively selected in the terminal.
- **Silent PuTTY Right-Click Paste (Zero Toast Spam)**: Eliminated distracting "Press Ctrl+Shift+V" or "Clipboard empty" error toasts when right-clicking on empty clipboards. Replicates true native PuTTY/desktop terminal behavior (silent no-op when empty, instant paste when text exists).
- **Persistent Cross-Session In-App Clipboard**: Enhanced `inAppTerminalClipboard` buffer with `sessionStorage` backing and global window copy event listeners, preserving copied text seamlessly across tabs, editors, and page refreshes on non-secure HTTP origins.

### [v1.5.21] - 2026-11-02
- **Full PuTTY Terminal Copy & Paste Workflow**: Integrated authentic PuTTY interaction with 1-click preset toggle in Terminal Settings. Releasing mouse selection (`mouseup`) auto-copies highlighted text to clipboard buffer, and right-clicking instantly pastes directly into the shell session.
- **Universal Capture-Phase Context Menu Dispatcher**: Bound native capture-phase event listeners to the xterm DOM container, guaranteeing right-click paste or context menu activation even if inner xterm canvas or addons intercept bubbling events.
- **Cross-Origin In-App Clipboard Buffer**: Implemented an internal in-memory clipboard cache (`inAppTerminalClipboard`) alongside the browser Async Clipboard API. Guarantees seamless right-click copy & paste operations across non-secure HTTP connections and restrictive browser permission environments.
- **Real-Time Cross-Tab Terminal Settings Synchronization**: Broadcasted `terminalsql:settings-updated` custom events across active tabs upon saving preferences, dynamically applying fonts, themes, and mouse interaction rules across all sessions without reconnecting.

### [v1.5.20] - 2026-10-30
- **Pure Native Delta Sync (Zero Docker Overhead)**: Excluded `docker-images`, archives (`*.tar.gz`), `Dockerfile*`, and `docker-compose*.yml` from `sync_to_server.sh`. Native server updates now transfer exclusively modified code and web assets via rsync delta algorithm, completing deployments in ~1 second.
- **Smart Container Fast-Sync Separation**: Enhanced `sync_to_docker.sh` to strictly exclude native server scripts while leveraging `.image_hash` diffing to skip redundant 150MB image transfers when remote container images are already up to date.
- **Guaranteed Full-Width Table Layout & Zero-Gap Columns**: Enforced `minWidth: '100%'` with flexible `w-auto` Filename column absorption. Column dividers stay resizable while the table seamlessly hugs the right viewport edge under the toolbar across any monitor width, eliminating empty void spaces.
- **Smart Session Tab Deduplication & Auto-Cleanup**: Prevented duplicate tabs from spawning when clicking existing connections in the sidebar. Automatically deduplicates historical tabs saved in `localStorage` upon page load, stopping concurrent SSH/SFTP connection storms against remote servers.
- **Resilient Multi-Attempt SFTP Connection Recovery**: Upgraded `getSftpClient` in `backend/src/modules/sftp/routes.ts` with 3 connection attempts, exponential backoff, and robust regex detection covering `ECONNRESET`, `read ECONNRESET`, `connect ECONNRESET`, `ETIMEDOUT`, and `ECONNREFUSED`.
- **SFTP Refresh Toolbar Feedback & Concurrency Guard**: Added active spinner feedback (`animate-spin text-sky-400`) and disabled states to toolbar refresh buttons in both local and remote panes, preventing duplicate concurrent directory fetches.
- **Native Browser Cache Prevention for Index Bundle**: Configured HTTP `Cache-Control: no-cache, no-store, must-revalidate` for `index.html` in Fastify static file server, ensuring refreshed native browsers instantly load the latest version without getting stuck on stale cached bundles.
- **Universal Monaco Worker Environment Scope**: Broadened `MonacoEnvironment` configuration across `self`, `window`, and `globalThis` to ensure Monaco Editor background workers are cleanly resolved in all runtime contexts.
- **True 100% Full-Width Explorer Table**: Fixed intrinsic shrink-to-fit container constraints (`inline-block` replaced by `w-full min-w-full block`), ensuring the remote and local file explorer table stretches completely to the right edge of any screen resolution without truncation or blank voids.
- **De-Duplicated SSH & SFTP Sidebar Categories**: Separated SSH Terminal connections and standalone SFTP connections in the left navigation sidebar. SSH servers now live exclusively under the `Terminal` category (with on-demand right-click `Open SFTP Browser` action), eliminating redundant duplicate entries in the `SFTP` tab.
- **Synchronized Offline Docker Image Archive**: Built and packaged `terminalsql-backend:latest` and `terminalsql-frontend:latest` into `./docker-images/terminalsql-images.tar.gz` (153MB) with updated image hashes, fully prepared for air-gapped on-premise container deployment alongside the native systemd stack.

### [v1.5.17] - 2026-10-30
- **Dedicated Monaco Web Workers Integration**: Offloaded Monaco Editor tokenization, syntax parsing, and language diagnostics into separate Vite Web Workers (`editor.worker`, `json.worker`, `css.worker`, `html.worker`, `ts.worker`), completely eliminating console fallback warnings and UI thread freezing during SQL editing.

### [v1.5.16] - 2026-10-30
- **Lazy Tab Remote Data Loading**: SFTP directory listings now load strictly on-demand when a tab is active. Inactive tabs no longer blast concurrent SSH/SFTP handshakes to remote hosts upon browser refresh, eliminating `ECONNRESET` connection flood rejections.
- **Background Error Toast Suppression**: Inactive background tabs suppress global error popups (`toast.error`), keeping notifications scoped strictly to the currently focused workspace tab.
- **Backend SFTP Connection Auto-Retry**: Added exponential backoff and automatic retry on `ECONNRESET` in `backend/src/modules/sftp/routes.ts` to seamlessly recover from transient connection bursts.
- **Tab-Level Isolated Error Boundary**: Wrapped workspace tab renders in `<TabErrorBoundary>` so any unexpected component failure is isolated to that specific tab pane with a retry/close button, keeping the entire application, sidebar, and other active sessions alive.
- **Comprehensive Defensive Nullish Rendering**: Hardened all numeric formatting (`.toLocaleString()`), stats calculations, and optional tab connection fields across SFTP and QueryEditor against `undefined`/`null` values.
- **100% Flexible Auto Table Layout**: Eliminating hardcoded table width constraints by allowing the table to span 100% (`w-full`) of the workspace canvas. The primary `Filename` column flexibly absorbs all available screen width, completely preventing long filenames from being truncated or clipped.
- **Dynamic Proportional Column Sizing**: Initialized explicit column widths for `Filesize`, `Filetype`, `Last modified`, and `Permissions` while keeping `Filename` auto-flexible, with seamless transition to fixed pixel widths upon dragging column borders.

### [v1.5.14] - 2026-10-30
- **Optimal Single-Pane Explorer View (Default)**: Full-width remote file explorer layout maximizing screen space for `Filename`, `Filesize`, `Filetype`, `Last modified`, and `Permissions`, with a one-click toggle between `Single View` and classic FileZilla `Dual Pane` view.
- **In-Folder Real-Time Search & Filter**: Added an instant search bar in the toolbar to quickly filter files and folders in the currently opened remote directory, with live matching count in the status bar.
- **Interactive Column Sorting**: Implemented column header sorting across all columns (`Filename`, `Filesize`, `Filetype`, `Last modified`, `Permissions`) with ascending/descending indicators, natural alphanumeric ordering, and directory priority grouping.
- **Clean Context Menu & Direct PC Downloads**: Cleaned context menu labels (e.g. `Quick View` without slashes), streamlined direct `Download` directly to client PC Downloads, and direct `Upload` from PC file dialog or desktop Drag & Drop.
- **Fixed Pane Footers**: Status footers pinned firmly at the bottom of panes, preventing displacement during horizontal or vertical file list scrolling.

### [v1.5.13] - 2026-10-30
- **Auto-Resolve Windows User Profile in WSL**: Automatically mounted Windows user profile (`C:\Users\KAM-IPS3I-4`) as the default local root when running inside WSL, showing genuine PC files (`Downloads`, `Documents`, etc.) directly on `Local site`.
- **Horizontal Scrolling & Overflow**: Implemented horizontal scrolling container (`overflow-auto`) with fixed column widths on both local and remote tables, enabling smooth horizontal panning and eliminating text clipping.
- **Folder Context Menu Parity**: Added `Open Folder` and `Download to Local site` for directories in the remote file explorer.

### [v1.5.12] - 2026-10-30
- **SFTP Sticky Headers & Resizable Table Columns**: Fixed headers on both local and remote tables so they stay pinned when scrolling vertically. Added interactive column divider drag handles on `Filename`, `Filesize`, `Filetype`, `Last modified`, and `Permissions`.
- **Extended Live Preview File Types**: Added support for `.cfg`, `.conf`, `.ini`, `.env`, `.html`, `.css`, and `.bash` to the instant live preview inspector.
- **Local Site Live Preview**: Enabled `Quick View / Preview` directly from the local filesystem pane without uploading to remote first.
- **Complete Local Context Menu Actions**: Implemented `New Folder`, `Rename`, `Delete Local Item`, `Copy Local Path`, and `Upload to Server` for complete parity with remote actions.

### [v1.5.11] - 2026-10-30
- **Fix SFTP Permissions Object React Error #31**: Corrected `permissions` rendering in `SFTPManager.tsx` and serialized `f.rights` in `backend/src/modules/sftp/routes.ts` so `{ user, group, other }` object is safely formatted into standard POSIX notation string (`rwxr-xr-x`), eliminating Minified React Error #31 crash.

### [v1.5.10] - 2026-10-30
- **Permanent 2-Screen Dual-Pane Layout**: Enforced standard Dual-Pane (FileZilla / WinSCP style) layout for SFTP Manager: Left Screen = Local site / staged PC files, Right Screen = Remote server filesystem with resizable split divider.
- **Header Transfer Controls**: Integrated high-density transfer control pills (`Upload ->` and `<- Download`) directly in the header bar for quick two-way synchronization.
- **Live Remote File Preview**: Added in-browser live preview modal for remote files without downloading to PC. Supports `.csv`, `.tsv`, `.txt`, `.log`, `.json`, `.sql`, `.conf`, `.env`, `.sh`, `.yml`, `.yaml`, and `.xml`.
- **Interactive CSV Grid Viewer**: Parsed CSV and TSV files into an interactive spreadsheet table grid with live row filtering search, column headers, and row numbering, alongside raw text view toggle.
- **On-the-Fly Archive Inspector**: Inspected `.tar`, `.tar.gz`, and `.tgz` archives directly on the server without extraction, allowing file-by-file exploration and live viewing of text/csv contents inside archives.
- **In-Memory Gzip Stream Decompression**: Decompressed `.gz` single files on-the-fly via streaming without disk I/O.
- **Chunked Stream Safety Limit**: Enforced a streaming preview limit (default 2MB) to protect server memory and prevent browser freezing on large files.

### [v1.5.9] - 2026-10-30
- **Live Remote File Preview**: Added in-browser live preview for files in the SFTP manager without downloading to PC. Supports `.csv`, `.tsv`, `.txt`, `.log`, `.json`, `.sql`, `.conf`, `.env`, `.sh`, `.yml`, `.yaml`, and `.xml`.
- **Interactive CSV Grid Viewer**: Parsed CSV and TSV files into an interactive spreadsheet table grid with live row filtering search, column headers, and row numbering, alongside raw text view toggle.
- **On-the-Fly Archive Inspector**: Inspected `.tar`, `.tar.gz`, and `.tgz` archives directly on the server without extraction, allowing file-by-file exploration and live viewing of text/csv contents inside archives.
- **In-Memory Gzip Stream Decompression**: Decompressed `.gz` single files on-the-fly via streaming without disk I/O.
- **Chunked Stream Safety Limit**: Enforced a streaming preview limit (default 2MB) to protect server memory and prevent browser freezing on large files.

### [v1.5.8] - 2026-10-30
- **Seamless SFTP Integration & Persistent Tab**: Always displayed the dedicated SFTP category tab in the left sidebar switcher (`Database`, `Terminal`, `SFTP`) regardless of manual connection type, automatically including all SSH hosts as immediate SFTP storage targets.
- **Full Remote Explorer Mode**: Introduced a dedicated Full Remote File Explorer view (100% width) in `SFTPManager` as the default display, avoiding confusing blank staged file panes. Added a toggle button for dual-pane FileZilla style.
- **Direct Upload & Drag-and-Drop**: Added a direct "Upload" button on the remote toolbar and direct drag-and-drop support over the remote file explorer to immediately transfer files into the active remote directory.
- **Cross-Launch Context Menus**: Enabled 1-click cross-launching between SSH Terminal and SFTP File Manager from custom native right-click context menus.

### [v1.5.7] - 2026-10-30
- **Resilient Multi-Key Credential Decryption**: Implemented multi-key fallback decryption in `backend/src/utils/crypto.ts`. If environment encryption keys differ across container or host migrations, credentials automatically fall back to known keys without throwing `Unsupported state or unable to authenticate data`.

### [v1.5.6] - 2026-10-30
- **Action Button Precision Positioning**: Refined sidebar connect button spacing (`pr-1`), optically centered play icon (`ml-0.5`), and removed native HTML `title` attributes to eliminate conflicting horizontal browser tooltips.
- **Smart Image Build & Sync Tracking**: Enhanced `sync_to_docker.sh` with codebase source change tracking (`.last_built_source_hash`) so Docker rebuilds are triggered whenever source code changes while keeping metadata sync instant (~2s) for config edits.

### [v1.5.5] - 2026-10-29
- **Smart Docker Image Hash Diffing**: Upgraded `sync_to_docker.sh` to compare local vs remote image hashes before deployment. Skips redundant 150MB transfers and `docker load` if remote images already match, completing metadata & config syncs in ~2 seconds.
- **Persistent Local Image Storage**: Stored compressed Docker bundle in `./docker-images/terminalsql-images.tar.gz` instead of volatile `/tmp`, preserving offline archive readiness across host reboots.

### [v1.5.4] - 2026-10-29
- **Sidebar Action Tooltip**: Repositioned quick-action hover tooltip (`Connect` / `Reconnect`) to `side="top" align="end"` with a smooth 400ms delay, eliminating cross-border protrusion into the terminal editor.
- **Clean Alignment**: Added padding right spacing (`pr-0.5`) on the action button container for uniform alignment.

### [v1.5.3] - 2026-10-29
- **Live Status Dot Relocation**: Moved the active connection green dot (`titik ijo`) from overlapping the terminal icon to neatly alongside the connection name (`name ●`).
- **Icon Integrity**: Kept terminal (`>_`), database, and SFTP brand icons 100% clean and unobstructed.

### [v1.5.2] - 2026-10-29
- **Zero Noise Terminal Output**: Removed internal switching messages (`Corporate proxy detected...`) and handshake notices from the terminal canvas, launching straight into clean shell prompts.
- **Normal Status Badges**: Standardized the terminal toolbar status pill to show clean `● Connected`, omitting `(HTTP Tunnel)` text.
- **SSE Stream Hijack & Buffer Defeat**: Implemented Fastify `reply.hijack()` and 2KB comment padding to immediately defeat corporate proxy buffering (Squid, BlueCoat, Fortinet).

### [v1.5.1] - 2026-10-29
- **Live Socket State Sync**: Integrated global `tabStatuses` store in Zustand. Sidebar green dots and top header badge (`N SSH`) now strictly reflect live connected sessions, clearing automatically on disconnect or session closure.

### [v1.5.0] - 2026-10-29
- **HTTP Streaming Tunnel Fallback**: Added automated dual-transport resilience. When strict enterprise corporate proxies intercept raw WebSocket traffic (`Session closed code 1006`), the client transparently switches to HTTP Streaming (`text/event-stream` + HTTP POST).
