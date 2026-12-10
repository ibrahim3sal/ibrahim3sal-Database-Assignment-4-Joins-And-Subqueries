# ibrahim3sal-Database-Assignment-4-Joins-And-Subqueries
Assignment repo for assignment/1-14 (Database-Assignment-4 - Joins And Subqueries)

# Database Assignment 4: Connect, Summarize and Compare

- **Student Name:** Ibrahim Ali Mohammed Ismail
- **Track:** Backend .NET Engineering (Simulation Academy)
- **Database:** `LmsTrainingLab` (SQL Server)


## How to Run the Script

### Using SQL Server Management Studio (SSMS)

1. Open **SSMS** and connect to your SQL Server instance (`(local)`).
2. Ensure the `LmsTrainingLab` database exists and is fresh before running the full script.
3. Open `queries/assignment-4.sql` (`File` -> `Open` -> `File...`).
4. Select `LmsTrainingLab` in the **Available Databases** dropdown (or ensure the database context is set to `LmsTrainingLab`).
5. Press **F5** (or click **Execute**) to run the script from top to bottom (`-- Task 01` through `-- Task 20`).

### Using `sqlcmd` (Command Line)

```bash
sqlcmd -S (local) -d LmsTrainingLab -E -i queries/assignment-4.sql