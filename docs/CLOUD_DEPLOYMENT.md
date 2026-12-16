# ☁️ CareMind 24/7 Free Cloud Deployment Guide

This guide walks you through deploying the complete CareMind platform (**MySQL Database**, **Node.js Express Server**, and **Python AI Engine**) to **100% Free 24/7 Cloud Hosting** with zero server costs.

---

## 🏗 Architecture in the Cloud

```text
┌────────────────────────────────────────────────────────┐
│               CareMind Mobile Client (Flutter)         │
│           (Runs on any Android phone worldwide)        │
└───────────────────────────┬────────────────────────────┘
                            │ HTTPS API
                            ▼
┌────────────────────────────────────────────────────────┐
│           Node.js Express Server on Render.com         │
│          (https://caremind-api.onrender.com)           │
└─────────────┬────────────────────────────┬─────────────┘
              │ SSL SQL                    │ HTTP Internal
              ▼                            ▼
┌───────────────────────────┐  ┌─────────────────────────┐
│ Cloud MySQL on Aiven.io   │  │ Python AI on Render.com │
│ (100% Free Managed MySQL) │  │ (Gunicorn + FastEmbed)  │
└───────────────────────────┘  └─────────────────────────┘
```

---

## Step 1: Create a Free Cloud MySQL Database (Aiven.io)

1. Go to **[https://aiven.io](https://aiven.io)** and click **Sign Up** (Free, no credit card required).
2. Click **Create Service** and choose:
   - **Service**: `MySQL`
   - **Cloud**: `Google Cloud` or `AWS` (choose the region closest to you, e.g. Singapore / Mumbai / Frankfurt).
   - **Plan**: `Free Tier` ($0/mo).
   - **Service Name**: `caremind-db`
3. Click **Create Free Service**.
4. Once created, you will see your **Connection Parameters**:
   - **Host**: e.g., `mysql-xxxx.aivencloud.com`
   - **Port**: e.g., `12345`
   - **User**: `avnadmin`
   - **Password**: `AVNS_xxxxxxxx`
   - **Database**: `defaultdb`

### 📥 Seed the Cloud Database in 1 Step:
On your computer, open PowerShell or Terminal in the `Caremind_app` folder and run:
```bash
$env:MYSQL_HOST="mysql-xxxx.aivencloud.com"
$env:MYSQL_PORT="12345"
$env:MYSQL_USER="avnadmin"
$env:MYSQL_PASSWORD="YOUR_PASSWORD"
$env:MYSQL_DATABASE="defaultdb"
$env:MYSQL_SSL="true"

node scripts/setup_db.js
```
*(This loads all CareMind tables, AI question schemas, confusion detection rules, and demo evaluation accounts automatically into your cloud database!)*

---

## Step 2: Deploy to Render.com (1-Click Blueprint)

1. Go to **[https://render.com](https://render.com)** and sign in with your **GitHub Account** (`ahaliMz`).
2. In the Render Dashboard, click **New +** > **Blueprint**.
3. Select your repository: `https://github.com/ahaliMz/caremind`.
4. Render will automatically detect [`render.yaml`](../render.yaml) and configure two services:
   - `caremind-api` (Node.js)
   - `caremind-ai` (Python AI Engine)
5. Fill in the MySQL environment variables when prompted (from Step 1):
   - `MYSQL_HOST`: (your Aiven host)
   - `MYSQL_PORT`: (your Aiven port)
   - `MYSQL_USER`: (your Aiven user)
   - `MYSQL_PASSWORD`: (your Aiven password)
   - `MYSQL_DATABASE`: `defaultdb`
   - `MYSQL_SSL`: `true`
6. Click **Apply**.
7. Render will build and deploy both services! Once finished, you will receive your public API URL:
   ```text
   https://caremind-api.onrender.com
   ```

---

## Step 3: Connect Mobile App to the Cloud API

1. Open `apps/mobile/lib/config.dart`.
2. Update `serverHost` or `apiBase` with your live Render URL:
   ```dart
   class AppConfig {
     static const String liveCloudUrl = 'https://caremind-api.onrender.com/api';

     static String get apiBase => liveCloudUrl;
   }
   ```
3. Build the release APK:
   ```bash
   cd apps/mobile
   flutter build apk --release
   ```
4. Install `app-release.apk` on any smartphone. The app will now connect to the cloud 24/7 without needing your laptop or home Wi-Fi to be on!

---

## Keeping the API awake (free plan)

Render stops a free service after about 15 minutes without requests. While it is stopped, the missed-dose check does not run and the first request takes up to a minute. Medicine alarms are not affected: they are set on the elderly person's phone.

A free monitor that calls the API every 10 minutes keeps it running:

1. Create a free account at https://uptimerobot.com and confirm the email.
2. Press **New monitor** and choose the type **HTTP(s)**.
3. Friendly name: `CareMind API`. URL: `https://caremind-api-bhlv.onrender.com/health`.
4. Monitoring interval: **10 minutes** (anything under 15 works).
5. Save. After a few minutes the monitor shows **Up**. It also emails you if the API goes down.

Add only the API, not the AI engine. Render's free plan has a monthly limit of running hours for the whole account (750 when this was written; check it in the Render dashboard). One service running all month fits in it, two do not. If the AI engine is asleep, only the first question is slow.

If a dose was not checked in time anyway, the server closes it as "Missed" after 24 hours without sending an old alert, so reports stay correct.
