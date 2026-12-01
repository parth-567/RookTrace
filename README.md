<div align="center">

<img src="docs/rooktrace-logo.svg" width="120" alt="Rooktrace logo" />

# ROOKTRACE

**Web-Based Honeypot & Attacker Behavior Analysis**

*Observe. Detect. Analyze.*

![Python](https://img.shields.io/badge/Python-3.11%20%7C%203.12-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-3.1.3-202124?logo=flask)
![SQLite](https://img.shields.io/badge/SQLite-Database-003B57?logo=sqlite)
![JavaScript](https://img.shields.io/badge/JavaScript-Frontend-F7DF1E?logo=javascript&logoColor=black)
![Docker](https://img.shields.io/badge/Docker-Supported-2496ED?logo=docker&logoColor=white)

[Features](#key-features) · [Architecture](#how-it-works) · [Quick start](#run-the-project) · [Evaluation](#reproduce-the-evaluation)

</div>

---

## Overview

Rooktrace is a low-interaction, web-based honeypot. It simulates an archive sign-in portal and HTTP API, captures request metadata, classifies suspicious behavior using passive rules, and presents the evidence through a separate, operator-key-protected analyst console.

The project focuses on making security telemetry understandable through interactive visualization, session reconstruction and privacy-aware logging. It is an educational research prototype, not a production intrusion prevention system.

## Key features

| Feature | Description |
| --- | --- |
| Web decoy | Simulated sign-in and API endpoints with fixed responses |
| Interactive traffic dial | Tilt-adjustable 3D-style traffic visualization with interval replay |
| Source activity | Individual source traces, activity strips and session timelines |
| Threat classification | Passive signatures and behavioral thresholds with severity and evidence |
| Analyst console | Protected dashboard, event stream, filters and high-severity alerts |
| Data export | CSV export respecting selected time windows and event filters |
| Privacy-aware capture | Keyed source pseudonyms; credentials and raw request bodies are not persisted |
| Demo mode | Separate reproducible dataset of 170 synthetic HTTP interactions |

## Dashboard preview

![Rooktrace traffic dial](docs/traffic-dial.svg)

*Traffic dial rendered from the bundled synthetic dataset.*

## Detection capabilities

| Category | Severity |
| --- | --- |
| SQL injection | High |
| Cross-site scripting | High |
| Path traversal | High |
| Brute force | High |
| Reconnaissance | Medium |
| Login attempt | Low |
| Observation | Info |

Rule matches are indicators, not proof of a successful attack or a malicious individual.

## Technology stack

Python, Flask and Waitress power the HTTP services; SQLite stores event and session history. The interface uses HTML, CSS, JavaScript and locally bundled Chart.js. Docker Compose provides an optional containerized deployment, and GitHub Actions runs Python and JavaScript checks.

## Run the project

Use Python 3.11 or 3.12. Open a terminal in the extracted folder containing this README. The commands below use a virtual environment directly, so activation is optional.

**Windows PowerShell**

```powershell
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m rooktrace
```

**Linux or macOS**

```bash
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python -m rooktrace
```

Keep that terminal running. Open a second terminal in the same project folder to display your generated operator key.

| Platform | Command |
| --- | --- |
| Windows PowerShell | `.\.venv\Scripts\python.exe -m rooktrace key` |
| Linux or macOS | `.venv/bin/python -m rooktrace key` |

| Open in your browser | Purpose |
| --- | --- |
| [Analyst console](http://127.0.0.1:8081/console/) | Sign in with the operator key. The **Live sensor** dataset starts empty on a new installation. |
| [Decoy sign-in](http://127.0.0.1:8080/admin) | Visit and submit the simulated form to create live events. You can leave both fields empty. |

The key persists across restarts. Both listeners bind to loopback by default. Press Ctrl+C in the first terminal to stop the lab. If a port is occupied, run `python -m rooktrace --sensor-port 8180 --console-port 8181` with your virtual-environment interpreter. Use `--data DIRECTORY` with both the run and key commands to select another data directory. Keep that directory outside your Git checkout if you customize it.

## Quick demonstration

1. Open the analyst console and select **Live sensor**. Note the initial event count.
2. Open the decoy in another tab. Submit the empty sign-in form five times within one minute. The service denies each attempt.
3. Return to **Overview**. It refreshes every eight seconds while visible. Open **Event log**, set **Category** to **Brute force**, then select an event. Its evidence explains the 60-second rule.
4. Select **View source timeline**. On a fresh lab, the first four submissions appear as low-severity login attempts and the fifth as high severity, all in one session. An ordinary page visit or browser icon request can also appear.
5. Switch to **Sample dataset** to show the other signatures and historical sessions. **Last 7 days** contains 170 generated HTTP interactions. **Export CSV** downloads the selected window. On the Event log it also respects the category and severity filters.

### Explore the capture

- **Traffic dial.** Midnight sits at the top of the 24-hour face, with 06:00 on the right. Raised crimson bars show request volume, the silver middle ring shows rule matches, and diamonds mark hours with high-severity activity. Adjust **Tilt** from 0° to 50°. The one-hour face starts at minute zero and the seven-day face starts at Monday midnight.
- **Interval inspector.** Select **Peak traffic**, click a sector, or step through the 24 intervals with **Replay**. The inspector and source traces follow the selected time. In the 24-hour sample, the 17:00 UTC interval on 20 October contains 22 requests, 12 rule matches and five high-severity events. **Inspect events** opens those 22 rows. Filter by **High** and **Export CSV** to download the five matching rows. **Use full window** removes the time selection.
- **Source activity.** Each of the six busiest sources has its own trace on a shared square-root scale. Drag across the traces or use the arrow keys to compare the counts for a single interval. **Highlight active** dims quiet traces. In **Sources**, each card includes its own activity strip, running from the oldest interval to the newest. Open a card to read the sessions and their individual events.
- **Other views.** **Line**, **Bars**, and **Chart data** show the same measurements in different forms. Select a detection family or severity to open matching events. **HTTP responses** groups responses by status class. The **Event stream** opens the most recent evidence directly.

Previous installations can run `python -m nightjar` or `python -m honeytrail` with their existing data directory. Rooktrace reads the same SQLite history and operator key.

To demonstrate alerting, enable **Alert on new high-severity events** in the live Overview before the fifth submission. The console reports newly recorded high-severity events on its next refresh.

## What the system records

| Field | Meaning |
| --- | --- |
| Timestamp, HTTP method, response status | UTC time and basic request outcome |
| Source and session | Keyed pseudonym for the immediate peer and a session identifier. A gap longer than 30 minutes starts a new session. |
| Resource and client | Allowlisted route label and a coarse user-agent family. Unknown paths appear as `/(other)`. A keyed route fingerprint supports counting distinct paths. |
| Category, severity, reason | The primary rule and its evidence, including status for ordinary visits |

Credentials, authorization headers, cookies, query strings, and request bodies are excluded from persistent event records. The HTML form omits field names so browsers can submit an empty POST even when someone typed into it. The classifier examines the path and selected query, JSON, or form fields in memory. It ignores login-body fields and discards matched text after classification. This follows the practice of excluding authentication passwords and access tokens from application logs. [OWASP logging guidance](https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html#data-to-exclude)

## How it works

```mermaid
flowchart TD
    A["Visitor request"] --> B["Flask decoy on port 8080"]
    B --> C["Fixed decoy response"]
    B --> D["Request metadata and passive rules"]
    D --> E["SQLite events and session history"]
    E --> F["Authenticated console on port 8081"]
    F --> G["Charts, timelines and filtered CSV"]
```

| Module | Source |
| --- | --- |
| Decoy routes, fixed responses, console sign-in and API | [server.py](rooktrace/server.py) |
| Input normalization, signatures, severity and behavioral thresholds | [detection.py](rooktrace/detection.py) |
| SQLite schema, transactions, session grouping and reports | [storage.py](rooktrace/storage.py) |
| Independent Waitress HTTP listeners | [__main__.py](rooktrace/__main__.py) |
| HTML, CSS, JavaScript, locally bundled Chart.js | [templates](rooktrace/templates/) and [static assets](rooktrace/static/) |
| Reproducible synthetic data and evaluation | [capture generator](tools/build_sample.py) and [evaluation notes](docs/evaluation.md) |

## Optional Docker run

With Docker and the Compose plugin installed, run the following from the project folder.

```bash
docker compose up --build -d
docker compose exec lab python -m rooktrace key
```

Open the same two local URLs. The container runs as a non-root user, its root filesystem is read-only, and a named volume holds SQLite. The host publishes both ports on loopback. If you move an existing Compose lab into a newly named folder, pass its previous project name with `docker compose -p <previous-name>` to reuse its events volume. Use `docker compose down` to stop it and retain the volume. The Python launch path was exercised end to end. The Compose YAML was validated separately.

## Reproduce the evaluation

Using your virtual-environment interpreter from the project root, run the following.

```bash
python -m unittest discover -s tests -v
python tools/measure_capture.py
python tools/build_sample.py
```

The first command tests the request lifecycle, access controls, rules, session boundaries, concurrent captures, filtering, export, and the actual HTTP listeners. The second measures local capture latency with a temporary database. The third rebuilds the synthetic dataset from local in-process requests. The detector makes no outbound requests. The runbook includes thresholds, observed results, scope, and interpretation limits. [Evaluation notes](docs/evaluation.md)


## Project structure

```text
rooktrace/
├── .github/workflows/   # Automated checks
├── docs/                # Evaluation notes and traffic dial illustration
├── rooktrace/           # Main application package
│   ├── detection.py     # Passive classification rules
│   ├── server.py        # Decoy and analyst console
│   ├── storage.py       # Event persistence and reporting
│   ├── __main__.py      # Runtime entry point
│   ├── static/          # Dashboard assets and sample data
│   └── templates/       # HTML views
├── tests/               # Python and JavaScript tests
├── tools/               # Sample generation and timing tools
├── Dockerfile
├── compose.yaml
├── requirements.txt
└── README.md
```

## Evaluation summary

The bundled [evaluation notes](docs/evaluation.md) report 19 passing Python tests and describe five JavaScript tests. The sample dataset is synthetic and does not establish real-world detection accuracy. The reported latency measurements are local, in-process measurements rather than network benchmarks.

## Future scope

Potential extensions include additional passive detection rules, controlled multi-sensor aggregation, and evaluation against independently labeled datasets. These are proposed improvements, not implemented features.

## Ethical use and limitations

Use Rooktrace only in authorized, isolated research or educational environments. Both listeners bind to loopback by default. Do not expose the analyst console publicly or commit operator keys, live databases or captured event exports. The system does not execute captured payloads, identify individual attackers, or guarantee detection of all attacks.

## Author

**Parth Dhamale**

## License

No project-wide license is included in the supplied repository. Bundled third-party assets retain their respective licenses.

---

<div align="center">

**ROOKTRACE — Observe. Detect. Analyze.**

</div>
