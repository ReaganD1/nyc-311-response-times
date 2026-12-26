# How fast does New York City answer Queens?

An analysis of about 878,000 requests that Queens residents made to 311 in 2025: which agencies and complaints are slow,
and whether Elmhurst waits longer than the rest of the borough.

**Data:** [NYC Open Data, 311 Service Requests](https://data.cityofnewyork.us/d/erm2-nwe9)
**Tools:** Python (pandas), PostgreSQL, Excel, Power BI

## Findings

Run the last code cell of `02_analysis.ipynb` and paste its lines here.

## How it works

| Step | File | What it does |
|---|---|---|
| 1 | `01_download.py` | Downloads the data and checks the row count against the city's own |
| 2 | `02_analysis.ipynb` | Cleans, analyzes and charts it, then saves the Excel and dashboard files |
| 3 | `sql/` | Answers the same questions in PostgreSQL |
| 4 | `output/queens_311_dashboard.csv` | Goes into Power BI |

## Run it

**Python** (Anaconda Prompt, in this folder)

```
python 01_download.py
jupyter notebook 02_analysis.ipynb
```

**PostgreSQL** (pgAdmin)

1. Create a database named `nyc_311` and run `sql/01_create_table.sql` in it.
2. In the left panel, open Schemas > public > Tables. Right-click `requests` and choose **Import/Export Data**.
3. Choose **Import**, pick `data/queens_311_2025.csv`, and set Format to `csv`.
4. On the **Options** tab, turn **Header** on. Click OK.
5. Run the other files in `sql/` in order.

## Choices I made

- **Median, not average,** because a few requests take most of a year.
- **Share closed within 7 and 30 days,** counting requests that are still open, so unfinished work is not hidden.
- **Elmhurst is compared one complaint at a time,** so the mix of complaints does not decide the answer.

## Limits

Closed does not mean fixed. Agencies do different kinds of work. 311 counts complaints, not problems.
