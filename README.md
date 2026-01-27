# Open WebUI + Ollama (Docker Compose)

A **clean, reproducible, and safe** setup for running **Open WebUI** with **Ollama** on a Linux host using **Docker Compose**.

This repository is designed to:

* keep **all chats and settings persistent**
* make updates **safe and reversible** (with backups)
* work reliably with **local Ollama models**
* be **public-friendly** (no secrets, no data in git)

---

## ✨ What this setup gives you

* Open WebUI running at **[http://localhost:8080](http://localhost:8080)**
* Ollama running **on the host** (not in Docker)
* GPU acceleration via **NVIDIA Container Toolkit**
* Chats/settings stored in a **persistent Docker volume**
* Automatic **database backup before every update**

---

## 📦 Requirements

You need the following **installed and working on the host**:

* **Linux** (tested on modern Ubuntu / Debian-based systems)
* **Docker** (daemon running)
* **Docker Compose v2** (`docker compose`, not `docker-compose`)
* **Ollama** running on the host
* **NVIDIA GPU + drivers** (optional but expected)
* **nvidia-container-toolkit** (for GPU access inside Docker)

You can verify everything with:

```bash
./check-requirements.sh
```

---

## 🧠 Architecture (important)

### Ollama

* Runs **directly on the host**
* Listens on: `http://127.0.0.1:11434`

### Open WebUI

* Runs in Docker
* Uses **host networking** (`network_mode: host`)
* Connects to Ollama via `127.0.0.1`

### Persistent data

All chats, settings, and vector DB live in the **external Docker volume**:

```
ollama-webui_webui-data
```

This volume is **never deleted** by any script in this repo.

---

## 🚀 Usage

### Start Open WebUI

```bash
./start-openwebui.sh
```

Then open:

```
http://localhost:8080
```

---

### Update Open WebUI (safe)

This will:

1. Back up the database
2. Pull the latest Open WebUI image
3. Stop & recreate the container

```bash
./update-openwebui.sh
```

Backups are created **before every update**.

---

## 💾 Backups

### What is backed up

Only the **SQLite database** containing:

* chats
* user settings
* conversation metadata

File inside the volume:

```
/app/backend/data/webui.db
```

### Where backups are stored (on host)

```
~/openwebui_backups/
```

Example:

```
webui_db_20260127_120143.tar.gz
```

### Restore from a backup

```bash
./restore-db-from-backup.sh ~/openwebui_backups/webui_db_YYYYMMDD_HHMMSS.tar.gz
./start-openwebui.sh
```

Chats will be restored instantly.

---

## 🔍 Useful commands

Check status:

```bash
docker compose ps
```

Follow logs:

```bash
docker logs -f open-webui
```

Inspect volume contents (read-only):

```bash
docker run --rm -v ollama-webui_webui-data:/data alpine ls -lah /data
```

---

## 🔐 Security notes

* No secrets are stored in this repo
* No databases are committed to git
* No tokens or credentials are required
* All sensitive data lives only in Docker volumes

Safe to publish.

---

## 🧹 Files in this repo

* `docker-compose.yml` – main service definition
* `start-openwebui.sh` – start Open WebUI
* `update-openwebui.sh` – backup + update + restart
* `check-requirements.sh` – sanity checks for host
* `restore-db-from-backup.sh` – restore chats from backup
* `.gitignore` – keeps data and backups out of git

---

## 📝 License

MIT

---

## ℹ️ Notes

* If Ollama is not running, Open WebUI will start but **no models will appear**
* If the external volume does not exist, Open WebUI will start with a **fresh instance**
* Host networking is intentional to avoid Docker ↔ Ollama routing issues on Linux

---

Happy self-hosting 🚀

