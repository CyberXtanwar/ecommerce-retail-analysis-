End-to-end data analysis pipeline: data cleaning and SQL analytics connected to an interactive Microsoft Power BI dashboard.

Overview
This repository contains a data analysis workflow focused on turning raw, multi-table datasets into verified SQL outputs and decision-ready visuals in Power BI. Raw files are standardized and deduplicated before modeling, queried with SQL (joins, window functions, and CTEs) to compute core metrics, and surfaced through a local MySQL-backed Power BI report with drill-throughs and filters.

Key Components
Data Cleaning & Prep: Schema checks, null/duplicate handling, date/type normalization, and relational key alignment across source tables.

SQL Analysis: Reusable scripts for cohort/segment rollups, rankings, period-over-period comparisons, and KPI views.

Power BI Presentation: Star-schema relationships, DAX measures, executive summary page, and interactive slicers fed from the SQL layer.
