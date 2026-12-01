<div align="center">
  <img src="logo.svg" alt="Rooktrace Logo" width="96" height="96" />
  <h1>ROOKTRACE</h1>
  <p><strong>Design and Development of a Web-Based Honeypot for Cyber Attack Detection and Attacker Behavior Analysis</strong></p>
  <p><em>BCA Major Project — JECRC University</em></p>
</div>

---

## About the Project
**Rooktrace** is a web-based honeypot and monitoring console that captures unauthorized login attempts, endpoint probing, and attacker behavior.

* **Decoy Portal:** Simulated sign-in (`/admin`, `/signin`) and archive/API routes (`/status`, `/catalog`, `/robots.txt`) that log visitor activity.
* **Analyst Console:** Key-protected dashboard (`/console/`) showing matched rules, severity levels, and source activity.
* **Live & Sample Data:** Supports both live sensor capture and a bundled 24-hour sample dataset for demonstrations.

---

## How to Run

### Windows PowerShell
```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m rooktrace