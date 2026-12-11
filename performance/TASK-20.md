# Task 20 — Developer A vs. Developer B

## 1. Same result?
Rows returned by A: 187,965                                                                                                                                         
Rows returned by B: 187,965                                                                                                                                                         
How I proved they are identical: I checked that the two results are the same using EXCEPT in both directions:
- A EXCEPT B returned 0 rows
- B EXCEPT A returned 0 rows
So, both queries return the same result.

## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators (every operator: what it does, why SQL Server chose it)
Index Scan:	it reads rows from an index. SQL Server used it to read the required data from StudentProfiles and Enrollments.
Stream Aggregate: Groups rows with the same value. SQL Server used it to group repeated StudentId values in Enrollments.
Repartition Streams: Distributes rows between parallel workers. SQL Server used it to process the data in parallel.
Bitmap: Helps filter rows and reduce the data passed to the next operator.
Hash Match (Left Semi Join): Checks which students have matching enrollments and returns each matching student only once.
Sort: Sorts the final result by StudentNumber and Id because of the ORDER BY.
Gather Streams:	Collects rows from parallel workers into one result stream.

## 4. Duplicate enrollments (where each plan removes them)
Both plans remove duplicates before the join.
the "Stream Aggregate" groups Enrollments by StudentId  so each student appears once on the Enrollments side. 
the Left Semi Join then returns each StudentProfiles row at most once so no duplicates reach the Sort.


## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
- StudentProfiles: Nonclustered Index Scan.
- Enrollments: Nonclustered Index Scan.
- Index Seek: not used.
- Sort: used in both plans.
- Stream Aggregate: used on Enrollments in both plans.

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)


## 7. Five runs after warm-up
| Run | Order | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1 | A → B | 1087 | 1110 |
| 2 | B → A | 1074 | 1113 |
| 3 | A → B | 1112 | 1067 |
| 4 | B → A | 1062 | 1211 |
| 5 | A → B | 1127 | 1087 |
| Avg |     | 1092.4 | 1117.6 |


## 8. Comparison
| Metric | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows | 187,965 | 187,965 |
| Logical reads | StudentProfiles: 777, Enrollments: 11116 | StudentProfiles: 777, Enrollments: 11116 |
| Physical reads | 0 | 0 |
| Average CPU time (ms) | 2681 | 2606|
| Average elapsed time (ms) | 1092.4 | 1117.6 |
| Main logical operators | Left Semi Join | Left Semi Join |
| Main physical operators | Hash Match | Hash Match |
| Estimated subtree cost | 15.857 | 15.8538 |
| Final conclusion | Practically tied | Practically tied |


## 9. Conclusion
Which one is faster, why, and could it flip if the data grows or the indexes change?

-A was slightly faster in the five runs with an average of 1092.4 ms compared to 1117.6 ms for B. The difference is small so both queries are almost the same in performance
The result could change if the data grows or the indexes change, because SQL Server may choose a different execution plan.
