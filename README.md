# Intelligent Daily Schedule Optimizer

A web app that turns a list of tasks into a daily timetable using **priority + deadline** scheduling.
(It is a plain sorting algorithm. It does not use AI or machine learning.)

**Stack:** HTML + CSS + JavaScript (frontend) | Core Java with JDK `HttpServer` (backend) | `ArrayList` storage (JDBC + MySQL next evaluation).
No frameworks, no Stream API, no external libraries.

## How to run

You need a **JDK 11 or newer** (check with `javac -version`).

| System | Command (from this folder) |
|---|---|
| Windows | double-click `run.bat`  (or `run.bat demo` for sample tasks) |
| Linux / Mac | `./run.sh`  (or `./run.sh demo`) |

Then open **http://localhost:8080** in your browser.

To run only the logic tests (no server): `run-tests.bat` or `./run-tests.sh`.

Manual way:
```
cd backend/src
javac -d ../bin *.java
java -cp ../bin Main demo
```

## Folder structure

```
IntelligentDailyScheduleOptimizer/
├── frontend/
│   ├── index.html  tasks.html  schedule.html  reports.html
│   ├── css/  style.css  dashboard.css  responsive.css
│   └── js/   main.js  tasks.js  schedule.js  reports.js
├── backend/src/                 (all Java files, one folder, no packages = simple compile)
│   ├── Main.java                starts everything
│   ├── Task.java                one task (fields + helper methods)
│   ├── TaskManager.java         STORAGE: ArrayList + CRUD   <- replaced by JDBC next evaluation
│   ├── ScheduleOptimizer.java   the scheduling algorithm
│   ├── ConflictDetector.java    finds overlaps / deadline / hours problems
│   ├── DelayManager.java        "task took longer" -> recalculate
│   ├── ScheduleThread.java      Runnable that recalculates on a separate thread
│   ├── ProductivityReport.java  counts and totals
│   ├── JsonUtil.java            small JSON writer + reader
│   ├── ApiServer.java           creates HttpServer, helper methods
│   ├── TaskController.java  ScheduleController.java  ReportController.java
│   ├── StaticFileHandler.java   serves the frontend files
│   └── TestCases.java           logic tests without the server
├── docs/PROJECT_REPORT.md       abstract, objectives, test cases, viva Q&A ...
├── run.bat  run.sh  run-tests.bat  run-tests.sh
└── README.md
```

## Architecture

```
Browser (HTML/CSS/JS)  --fetch(JSON)-->  Java HttpServer (Controllers)  -->  Logic classes  -->  TaskManager (ArrayList)
        ^                                                                                              |
        └─────────────────────────────── JSON response ──────────────────────────────────────────────┘
```

1. User clicks a button, JavaScript collects the form data.
2. `fetch()` sends an HTTP request with JSON to Java.
3. A controller validates the data and calls the logic classes.
4. Java replies with JSON and a status code.
5. JavaScript updates the page.

## API

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/tasks` | All tasks |
| GET | `/api/tasks?id=1` | One task (404 if missing) |
| POST | `/api/tasks` | Add task (201) |
| PUT | `/api/tasks` | Update task (body has `id`) |
| DELETE | `/api/tasks?id=1` | Delete task |
| PUT | `/api/tasks/complete?id=1` | Mark completed |
| GET | `/api/tasks/pending` / `/api/tasks/completed` | Filtered lists |
| POST | `/api/schedule/generate` | Body `{"startTime":"09:00","endTime":"18:00"}` - fresh timetable |
| POST | `/api/schedule/recalculate` | Re-place pending tasks after completed ones |
| GET | `/api/schedule` | Current timetable, unscheduled tasks, conflicts |
| POST | `/api/schedule/delay` | Body `{"taskId":1,"actualMinutes":90}` |
| GET | `/api/reports` | Productivity report |

Status codes: `200` OK, `201` created, `400` bad input (missing field, wrong type, bad JSON), `404` not found, `405` wrong method, `500` server error.

Task JSON for POST/PUT:
```json
{"name":"Study Java","description":"Collections","estimatedMinutes":60,"deadline":"2026-11-25T18:00","priority":"HIGH"}
```

## Scheduling algorithm

1. Take all **pending** tasks.
2. Sort with a lambda `Comparator`: priority (HIGH, MEDIUM, LOW) -> earlier deadline -> smaller id (so the result is always the same).
3. Place tasks one after another from the start time.
4. Skip a task, with a reason, if it would pass the end of the working day, finish after its deadline, or its deadline is already over.

Example, working hours 09:00-12:00: B (HIGH, 60 min, due 10:00), C (HIGH, 90 min, due 18:00), D (MEDIUM, 120 min), A (LOW, 60 min).
Order: B, C, D, A. B = 09:00-10:00, C = 10:00-11:30, D would end 13:30 (skipped), A would end 12:30 (skipped).

## Multithreading

`ScheduleThread implements Runnable`. Its `run()` calculates the schedule. `ScheduleThread.runAndWait()` creates a `Thread`, calls `start()` (a new thread runs `run()`), then `join()` (wait until it finishes so the HTTP reply contains the final schedule).
`TaskManager` methods and the calculation block are `synchronized`, so two threads never change the task list at the same time.

## Notes on concepts outside your syllabus

- **HTTP / JSON / Fetch / CORS**: explained in Phase 1 of the chat; short versions are in comments inside `ApiServer.java` and `main.js`.
- **`java.time.LocalDateTime`**: used only for deadlines; it holds a date and time and can be compared with `compareTo`/`isBefore`.
- **JavaScript `async/await`**: lets `main.js` write "wait for the server, then continue" in normal top-to-bottom order.
- **Default package**: all Java files are in one folder without `package` lines, so `javac *.java` works.

## Next evaluation: JDBC + MySQL

Only `TaskManager.java` changes. Keep the same method names (`addTask`, `getAllTasks`, `getTaskById`, `updateTask`, `deleteTask`, `completeTask`, `getPendingTasks`, `getCompletedTasks`) but run SQL instead of using the `ArrayList`. `Task`, `ScheduleOptimizer`, `ConflictDetector`, `DelayManager`, `ProductivityReport`, controllers and frontend stay the same.
(Schedule slots are fields of `Task`; add `scheduled_start`, `scheduled_end`, `actual_minutes`, `schedule_note` columns, or keep them in memory.)

## Known limitations

- Data is lost when the server stops (until MySQL is added).
- The schedule is for **today** only; tasks are never split across days.
- One user, no login.
- The JSON reader supports flat objects only (enough for this project).
