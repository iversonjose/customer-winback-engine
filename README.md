# Customer win-back engine

Finds customers who used to buy and have stopped, then drafts a personal email for each one and checks it before sending.

**Status:** work in progress.

## How it will work

1. SQL in BigQuery finds lapsed customers.
2. n8n runs the flow.
3. Claude writes an email based on what each customer bought.
4. A check approves or rejects each email.
5. Approved emails go only to my own test inbox.

## About the data

This project uses `bigquery-public-data.thelook_ecommerce`, a public sample dataset. There are no real customers or sales, and no email is sent to an address from the dataset.
