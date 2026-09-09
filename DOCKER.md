# 🐳 Docker Guide — Smart Online Assessment

This guide explains how to run the entire Smart Online Assessment platform using Docker and Docker Compose.

---

## 🚀 Quick Start

### 1. Ensure Docker Desktop is running
Before running any Docker commands, open **Docker Desktop** from your Windows Start Menu and ensure the engine has started.

### 2. Build & Start All Services
Open a terminal in this project directory and run:

```bash
docker compose up --build
```

To run in the background (detached mode):
```bash
docker compose up -d --build
```

---

## 🌐 Access Points

| Service | Host URL | Description |
|---|---|---|
| **Frontend Application** | [http://localhost:3000](http://localhost:3000) or [http://localhost:5173](http://localhost:5173) | React SPA served via Nginx with API/WebSocket reverse proxy |
| **Backend API Health** | [http://localhost:5000/api/health](http://localhost:5000/api/health) | Node.js Express REST API & Socket.io server |
| **MongoDB** | `localhost:27017` | Database server (connectable via MongoDB Compass) |

---

## 📤 Push Images to Docker Hub

You can push your built images to your Docker Hub repository in one step.

### Option A: Using the Automated Windows Script
Double-click or run from PowerShell/CMD:
```powershell
.\docker-run-and-push.bat
```

### Option B: Using the Makefile
```bash
# Build, run locally, and push to Docker Hub
make all

# Or just push:
make push
```

### Option C: Manual Commands (Step-by-Step)
```powershell
# 1. Log in to Docker Hub (enter your Docker Hub username and password/token)
docker login

# 2. Build and start containers locally
docker compose up -d --build

# 3. Push both backend and frontend images to Docker Hub
docker compose push
```

> **Note**: To use a custom username instead of `praju7022`, set `DOCKER_USERNAME`:
> ```powershell
> $env:DOCKER_USERNAME="your-docker-username"
> docker compose push
> ```

---

## 🔑 Demo Accounts (Auto-Seeded)

The database automatically seeds default credentials on first launch:

| Role | Email | Password |
|---|---|---|
| **Admin** | `admin@smartexam.com` | `admin123` |
| **Student** | `asha@student.com` | `student123` |
| **Student** | `ravi@student.com` | `student123` |
| **Student** | `neha@student.com` | `student123` |

---

## 🛠️ Useful Docker Commands

### View Live Logs
```bash
# All services
docker compose logs -f

# Only backend logs
docker compose logs -f backend

# Only frontend logs
docker compose logs -f frontend
```

### Stop Services
```bash
# Stop containers without deleting data
docker compose stop

# Stop and remove containers and network
docker compose down
```

### Reset Database & Uploads
To completely reset the database and start fresh:
```bash
docker compose down -v
docker compose up --build
```

---

## 🏗️ Architecture & How It Works

1. **`smart-exam-mongo`**:
   - Runs official MongoDB 7 (`mongo:7-jammy`).
   - Persists data in a named Docker volume (`mongo_data`).
   - Performs automated health checks before starting the backend.

2. **`smart-exam-backend`**:
   - Built from [backend/Dockerfile](file:///backend/Dockerfile) using lightweight `node:20-alpine`.
   - Connects to the containerized MongoDB service via Docker internal DNS (`mongodb://mongodb:27017/smart_exam`).
   - Stores proctoring snapshot photos inside the `backend_uploads` Docker volume so uploaded photos survive container restarts.

3. **`smart-exam-frontend`**:
   - Multi-stage build in [frontend/Dockerfile](file:///frontend/Dockerfile): builds the Vite React production bundle, then copies it into an `nginx:alpine` container.
   - Nginx seamlessly proxies `/api/`, `/uploads/`, and `/socket.io/` WebSocket connections to the backend container.
   - Eliminates CORS issues and provides zero-config routing for React Router.
