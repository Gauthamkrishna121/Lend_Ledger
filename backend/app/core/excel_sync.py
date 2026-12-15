from pathlib import Path
from openpyxl import Workbook
from app.core.database import get_connection
from app.integrations.google_sheets import WORKSHEETS

EXCEL_PATH = Path(__file__).resolve().parent.parent.parent / "lendledger_local.xlsx"


def export_to_excel() -> None:
    """Exports local SQLite tables into an Excel workbook matching Google Sheets."""
    wb = Workbook()
    # Remove default sheet
    wb.remove(wb.active)

    with get_connection() as conn:
        borrowers = conn.execute(
            "SELECT borrower_id, full_name, phone_number, address, email, notes, status, created_at FROM borrowers"
        ).fetchall()
        loans = conn.execute(
            "SELECT loan_id, borrower_id, principal_amount, interest_rate, interest_period, start_date, due_date, status, start_date FROM loans"
        ).fetchall()
        txns = conn.execute(
            "SELECT transaction_id, loan_id, borrower_id, transaction_type, amount, amount, 0, payment_method, transaction_date FROM transactions"
        ).fetchall()

    rows_by_sheet = {
        "Borrowers": [list(r) for r in borrowers],
        "Loans": [list(r) for r in loans],
        "Transactions": [list(r) for r in txns],
    }

    for sheet_name, headers in WORKSHEETS.items():
        ws = wb.create_sheet(title=sheet_name)
        ws.append(headers)
        for row in rows_by_sheet.get(sheet_name, []):
            ws.append(row)

    wb.save(EXCEL_PATH)
