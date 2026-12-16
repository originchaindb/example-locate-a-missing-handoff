# Locate a missing handoff

**Publishing workflows** · [Watch the animated Workbench lesson](https://originchaindb.com/university/#3405) · [Market Store](https://originchaindb.com/university/animated/market-store/index.html#locate-a-missing-handoff)

**Which handoff has no receiving team?** A production board promises that every job goes somewhere. A misspelled team can leave a task waiting in a queue nobody owns.

Imagine passing a folder to the next desk. An empty destination marks the end. A named desk that doesn't exist is a broken link.

## Get the project

Use Python 3.12. The included sample is fictional. You can start with the offline preview without credentials.

```sh
git clone https://github.com/originchaindb/example-locate-a-missing-handoff.git
cd example-locate-a-missing-handoff
python3 -m venv .venv
source .venv/bin/activate
python run.py --check
```

On Windows activate the environment with `.venv\Scripts\Activate.ps1`. The preview uses SQLite in memory. For the actual OriginChainDB exercise, continue below.

## Sample data

The editable input is [sample.json](sample.json). Each row has a unique `id`.

| id | parent |
| --- | --- |
| Write | Edit |
| Edit | Art |
| Print | NULL |
| Bind | Print |

## Connect OriginChainDB

1. Create or choose a **development** database in [OriginChainDB](https://originchaindb.com/). Open **Connect** and copy its complete HTTPS database URL. Use a database access token that can create, insert into and read the sample table. Leave production data out of the exercise.
2. In a Bash or Zsh terminal, install the [Python SDK](https://github.com/originchaindb/originchaindb-python) and set the connection for this session. Paste the token at the hidden prompt. Keep it out of files and source control.

```sh
python -m pip install -r requirements.txt
export OC_URL='https://replace-with-the-database-address-from-Connect'
printf 'Database token > '
read -rs OC_TOKEN
echo
export OC_TOKEN
python run.py --live --load --check
```

3. The first load creates `unishop.handoffs` and inserts the sample. Rerun with `python run.py --live --check` to read it without loading again. If a load fails partway, inspect that table first and start the exercise in a fresh sandbox. The script never drops an existing table.
4. To follow along in Workbench instead, open SQL and run [workbench.sql](workbench.sql) one statement at a time. Skip CREATE and INSERT if the sample already exists.

## Read the results

### 1. Inspect the data

```sql
SELECT id, parent
FROM unishop.handoffs
WHERE parent IS NOT NULL
ORDER BY id;
```

Read each named destination. Edit wants to pass work to Art. Check whether an Art desk appears in the list.

### 2. Answer the question

```sql
SELECT a.id, a.parent
FROM unishop.handoffs a LEFT
JOIN unishop.handoffs b ON a.parent = b.id
WHERE b.id IS NULL
AND a.parent IS NOT NULL;
```

Keep the senders whose named destination has no matching card. Edit is waiting on the missing Art team.

```json
[
  {
    "a.id": "Edit",
    "a.parent": "Art"
  }
]
```

[expected.json](expected.json) contains both results captured on OriginChainDB. The check compares row values and counts without requiring a particular display order.

## Take it further

Define a node for every card in [graph.toml](graph.toml). A `hands_to` edge goes from the card to its `parent`. The SDK registers `unishop.handoffs_graph` once, writes the nodes and reads native graph neighbours from OriginChainDB. The walk keeps a visited path so a loop cannot run forever. Compare the output to the SQL result. The graph is a separate snapshot of sample.json. Use a new database if you change that file.

After the connected sample run, leave the environment variables set and run `python explore.py`.

## Try a change

Add the Art team and give it a valid next stop. Verify that the broken link disappears.

Edit a local copy of `sample.json` and run `python run.py`. Leave off `--check` when you change the input. For a new connected run, use a fresh development database. Clear the terminal variables when you finish with `unset OC_TOKEN OC_URL`.
