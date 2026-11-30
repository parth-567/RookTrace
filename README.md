<img src="rooktrace/static/mark.svg" alt="" width="62" height="50">

# Rooktrace

**Design and Development of a Web-Based Honeypot for Cyber Attack Detection and Attacker Behavior Analysis**

A BCA major-project implementation for JECRC University. A visitor sees a simulated archive sign-in or API. A separate, key-protected analyst console shows what was requested, which rule matched, and how the same source moved between resources. Use the local lab to collect events and the bundled sample to rehearse the demonstration.

![How to read the Rooktrace traffic dial, plotted from the bundled 24-hour sample.](docs/traffic-dial.svg)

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

## A two-minute viva demonstration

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

## Upload to GitHub

**Using the website.** Start from a freshly extracted copy. Create an empty repository named `rooktrace` or another name you prefer. On the empty repository page choose **uploading an existing file**. In an initialized repository choose **Add file → Upload files**. Drag in the extracted project contents, including the dot-prefixed files and the `.github` folder. Keep `README.md` at the repository root. Commit the upload. A private repository works for examiner-only access. [Create a repository](https://github.com/new) · [GitHub file-upload guide](https://docs.github.com/en/repositories/working-with-files/managing-files/adding-a-file-to-a-repository)

**Using Git and the GitHub CLI.** These commands create a new private repository in the signed-in account and push the source. Run them from the extracted project root. Git uses the author name and email from your local Git configuration.

```bash
git init -b main
git add .
git status --short
git commit -m "Add Rooktrace web honeypot and monitoring console"
gh auth login
gh repo create rooktrace --private --source=. --remote=origin --push
```

Use either upload method. The included GitHub Actions workflow runs the Python tests on pushes and pull requests. Keep the generated `instance/` directory, operator key, live CSV exports, and virtual environment local. The provided ignore rules cover the default paths. Run the live sensor on your machine or an isolated lab VM. GitHub Pages serves static web content. [GitHub CLI repository creation](https://cli.github.com/manual/gh_repo_create) · [GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/what-is-github-pages)

## Reproduce the evaluation

Using your virtual-environment interpreter from the project root, run the following.

```bash
python -m unittest discover -s tests -v
python tools/measure_capture.py
python tools/build_sample.py
```

The first command tests the request lifecycle, access controls, rules, session boundaries, concurrent captures, filtering, export, and the actual HTTP listeners. The second measures local capture latency with a temporary database. The third rebuilds the synthetic dataset from local in-process requests. The detector makes no outbound requests. The runbook includes thresholds, observed results, scope, and interpretation limits. [Evaluation and viva notes](docs/evaluation.md)
