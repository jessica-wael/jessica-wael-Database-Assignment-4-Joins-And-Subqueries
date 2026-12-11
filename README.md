# 🧩Database Assignment 4 — Connect, Summarize & Compare

## 👩‍💻 Student Information
| | |
|---|---|
| Name | Jessica Wael Khalaf |
| Track | Backend .NET |
| Group | 3 |
| Database | LmsDev  |

## 📌 Overview
This project covers reading database screens, connecting the tables behind them, summarizing the results, and proving which of two queries is faster (Task 20).


## 📂 Project Structure

```
lms-database-assignment-4/
├── README.md
├── queries/
│   └── assignment-4.sql
└── performance/
    ├── TASK-20.md
    └── screenshots/
        ├── 01-dev-a-actual-plan.png
        ├── 02-dev-b-actual-plan.png
        ├── 03-dev-a-statistics-io-time.png
        └──  04-dev-b-statistics-io-time.png
        
```


## ▶️ How to Run
1. Restore a fresh copy of `LmsTrainingLab` in SQL Server Management Studio.
2. Open `queries/assignment-4.sql`.
3. Run the whole file from top to bottom (F5). It should finish without errors.
4. Task 20 turns on `SET STATISTICS IO` and `SET STATISTICS TIME`. The results are in `performance/TASK-20.md`.

## 🛠️ Technologies Used
- Microsoft SQL Server
- SQL Server Management Studio (SSMS)
- Git & GitHub