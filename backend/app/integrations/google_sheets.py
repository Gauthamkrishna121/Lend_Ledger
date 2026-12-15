from typing import List, Dict, Any
from google.oauth2.credentials import Credentials
from googleapiclient.discovery import build

SCOPES = [
    "https://www.googleapis.com/auth/drive.file",
    "openid",
    "email",
    "profile",
]

WORKSHEETS: Dict[str, List[str]] = {
    "Borrowers": [
        "borrower_id",
        "full_name",
        "phone_number",
        "address",
        "email",
        "notes",
        "status",
        "created_at",
    ],
    "Loans": [
        "loan_id",
        "borrower_id",
        "principal_amount",
        "interest_rate",
        "interest_period",
        "start_date",
        "due_date",
        "status",
        "created_at",
    ],
    "Transactions": [
        "transaction_id",
        "loan_id",
        "borrower_id",
        "transaction_type",
        "amount",
        "principal_component",
        "interest_component",
        "payment_method",
        "transaction_date",
    ],
    "Interest Ledger": [
        "interest_entry_id",
        "loan_id",
        "calculation_period",
        "opening_principal",
        "interest_rate",
        "accrued_interest",
        "created_at",
    ],
    "Adjustments": [
        "adjustment_id",
        "loan_id",
        "adjustment_type",
        "amount",
        "reason",
        "created_at",
    ],
    "Settings": ["key", "value", "updated_at"],
    "Audit Log": [
        "audit_id",
        "entity_type",
        "entity_id",
        "action",
        "previous_value",
        "new_value",
        "timestamp",
    ],
}


def create_lendledger_spreadsheet(credentials: Credentials) -> str:
    """Creates a dedicated LendLedger spreadsheet with all 7 worksheets."""
    service = build("sheets", "v4", credentials=credentials)
    body: Dict[str, Any] = {
        "properties": {"title": "LendLedger - Financial Records"},
        "sheets": [{"properties": {"title": name}} for name in WORKSHEETS],
    }
    spreadsheet = service.spreadsheets().create(body=body, fields="spreadsheetId").execute()
    spreadsheet_id = spreadsheet["spreadsheetId"]

    data = [
        {"range": f"'{name}'!A1", "values": [headers]}
        for name, headers in WORKSHEETS.items()
    ]
    service.spreadsheets().values().batchUpdate(
        spreadsheetId=spreadsheet_id,
        body={"valueInputOption": "RAW", "data": data},
    ).execute()
    return spreadsheet_id


def append_rows(
    credentials: Credentials,
    spreadsheet_id: str,
    sheet_name: str,
    rows: List[List[Any]],
) -> None:
    if not rows:
        return
    service = build("sheets", "v4", credentials=credentials)
    service.spreadsheets().values().append(
        spreadsheetId=spreadsheet_id,
        range=f"'{sheet_name}'!A1",
        valueInputOption="USER_ENTERED",
        insertDataOption="INSERT_ROWS",
        body={"values": rows},
    ).execute()
