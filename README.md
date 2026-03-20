# Cert-Sentinel

A lightweight PowerShell tool designed to monitor SSL/TLS certificate validity across multiple environments.

The script performs direct TCP connections on port **443** to retrieve certificate metadata such as expiration date, remaining validity days, and issuing authority.

All results are automatically consolidated into a structured, Excel-friendly CSV report, enabling proactive operational monitoring and helping prevent unexpected certificate expiration incidents.

---

## 🚀 Features

* Automated SSL/TLS certificate inspection
* Configurable subdomain prefix lists
* Connection timeout handling for offline or unreachable hosts
* Direct TLS handshake (independent of HTTP response codes)
* Certificate issuer extraction
* Expiration monitoring with remaining days calculation
* Sorted CSV report generation (Excel-friendly delimiter)
* UTF-8 console support

---

## 🎯 Use Cases

* Infrastructure health checks
* Preventing unexpected certificate expiration incidents
* DevOps monitoring routines
* Security compliance audits
* Environment validation during deployments

---

## 🛠️ How to Use

### 1️⃣ Clone the repository

```bash
git clone https://github.com/ShellFelipeSilva/cert-sentinel.git
cd cert-sentinel
```

---

### 2️⃣ Configure the script

Open the file `Verifica-Certificados.ps1` and adjust the main configuration block:

* **Environment lists** → Add or remove subdomain prefixes according to your environments (Production, Staging, Development).
* **$dominioBase** → Set your organization domain (example: `.company.com`).
* **$caminhoArquivoCSV** → Define where the report file will be generated (optional).

---

### 3️⃣ Run the script

Open PowerShell in the project directory and execute:

```powershell
.\Verifica-Certificados.ps1
```

---

## 📊 CSV Output Example

The script generates a structured CSV report such as:

| Environment | Hostname         | Status                     | DaysRemaining | ExpirationDate   | Issuer        |
| ----------- | ---------------- | -------------------------- | ------------- | ---------------- | ------------- |
| Production  | app.example.com  | OK                         | 140           | 04/04/2026 23:59 | GlobalSign    |
| Production  | api.example.com  | OK                         | 89            | 18/06/2026 12:00 | Let's Encrypt |
| Production  | core.example.com | Error - Connection timeout | ---           | ---              | ---           |

---

## ⚙️ Requirements

* Windows PowerShell **5.1+** or PowerShell Core
* Network connectivity to target hosts on **TCP port 443**

---

## 👨‍💻 Maintainer

**Felipe Sousa Silva**
Linux System Administrator | DevOps & Cloud Enthusiast

* 🔗 LinkedIn: https://www.linkedin.com/in/felipesousasilva/
* 🐙 GitHub: https://github.com/ShellFelipeSilva