import sqlite3
from pathlib import Path

DB_PATH = Path(__file__).resolve().parent.parent.parent / "lendledger_local.db"


def get_connection() -> sqlite3.Connection:
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    return conn


def init_db() -> None:
    with get_connection() as conn:
        conn.executescript(
            """
            CREATE TABLE IF NOT EXISTS borrowers (
                borrower_id TEXT PRIMARY KEY,
                full_name TEXT NOT NULL,
                phone_number TEXT NOT NULL,
                address TEXT,
                email TEXT,
                notes TEXT,
                status TEXT NOT NULL DEFAULT 'active',
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS loans (
                loan_id TEXT PRIMARY KEY,
                borrower_id TEXT NOT NULL,
                principal_amount REAL NOT NULL,
                upfront_profit REAL NOT NULL DEFAULT 0,
                net_disbursed REAL NOT NULL DEFAULT 0,
                outstanding_principal REAL NOT NULL,
                interest_rate REAL NOT NULL,
                interest_period TEXT NOT NULL,
                start_date TEXT NOT NULL,
                due_date TEXT NOT NULL,
                status TEXT NOT NULL DEFAULT 'active',
                FOREIGN KEY (borrower_id) REFERENCES borrowers(borrower_id)
            );

            CREATE TABLE IF NOT EXISTS transactions (
                transaction_id TEXT PRIMARY KEY,
                loan_id TEXT NOT NULL,
                borrower_id TEXT NOT NULL,
                transaction_type TEXT NOT NULL,
                amount REAL NOT NULL,
                payment_method TEXT NOT NULL,
                reference_no TEXT,
                transaction_date TEXT NOT NULL,
                FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
                FOREIGN KEY (borrower_id) REFERENCES borrowers(borrower_id)
            );
            """
        )
        cols = {
            row[1] for row in conn.execute("PRAGMA table_info(loans)").fetchall()
        }
        if "upfront_profit" not in cols:
            conn.execute(
                "ALTER TABLE loans ADD COLUMN upfront_profit REAL NOT NULL DEFAULT 0"
            )
        if "net_disbursed" not in cols:
            conn.execute(
                "ALTER TABLE loans ADD COLUMN net_disbursed REAL NOT NULL DEFAULT 0"
            )
