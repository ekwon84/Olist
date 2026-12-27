# Prompt used for every run

Only the folder path changes.

> Your folder is FOLDER. Start by listing it and reading every .md file in it. Then do the task in TASK.md.
>
> The data is in olist.duckdb in that folder, with tables customers, geolocation, items, payments, reviews, orders, products, sellers and categories. Run a query file with `FOLDER/run_sql FILE.sql`, or a single query with `FOLDER/run_sql "SELECT ..."`. The database is read-only.
>
> Work only inside your folder. Your final message should say only that the files are written.
