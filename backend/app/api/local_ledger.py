from datetime import datetime
from typing import Optional
from uuid import uuid4
from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from app.core.database import get_connection
from app.core.excel_sync import export_to_excel

router = APIRouter()


class BorrowerCreate(BaseModel):
    full_name: str
    phone_number: str
    address: Optional[str] = None
    email: Optional[str] = None
    notes: Optional[str] = None


class LoanCreate(BaseModel):
    borrower_id: str
    principal_amount: float
    upfront_profit: float = 0.0
    interest_rate: float
    interest_period: str = "Per Annum"
    start_date: str
    due_date: str


class PaymentCreate(BaseModel):
    loan_id: str
    amount: float
    payment_method: str = "Bank Transfer"
    reference_no: Optional[str] = None
    transaction_date: Optional[str] = None


@router.get("/dashboard")
def get_dashboard():
    with get_connection() as conn:
        total_outstanding = conn.execute(
            "SELECT COALESCE(SUM(outstanding_principal), 0) FROM loans WHERE status != 'closed'"
        ).fetchone()[0]
        total_disbursed = conn.execute(
            "SELECT COALESCE(SUM(CASE WHEN net_disbursed > 0 THEN net_disbursed ELSE principal_amount END), 0) FROM loans"
        ).fetchone()[0]
        total_profit = conn.execute(
            "SELECT COALESCE(SUM(upfront_profit), 0) FROM loans"
        ).fetchone()[0]
        total_collected = conn.execute(
            "SELECT COALESCE(SUM(amount), 0) FROM transactions WHERE transaction_type = 'repayment'"
        ).fetchone()[0]
        active_loans = conn.execute(
            "SELECT COUNT(*) FROM loans WHERE status = 'active'"
        ).fetchone()[0]
        recent = [
            dict(row)
            for row in conn.execute(
                "SELECT * FROM transactions ORDER BY transaction_date DESC LIMIT 10"
            ).fetchall()
        ]
    return {
        "total_outstanding": total_outstanding,
        "total_disbursed": total_disbursed,
        "total_profit": total_profit,
        "total_collected": total_collected,
        "active_loans": active_loans,
        "recent_transactions": recent,
    }


@router.get("/borrowers")
def list_borrowers():
    with get_connection() as conn:
        rows = conn.execute(
            "SELECT * FROM borrowers ORDER BY created_at DESC"
        ).fetchall()
    return [dict(r) for r in rows]


@router.post("/borrowers")
def create_borrower(payload: BorrowerCreate):
    borrower_id = f"BRW-{uuid4().hex[:6].upper()}"
    now = datetime.utcnow().isoformat()
    with get_connection() as conn:
        conn.execute(
            """
            INSERT INTO borrowers (borrower_id, full_name, phone_number, address, email, notes, status, created_at)
            VALUES (?, ?, ?, ?, ?, ?, 'active', ?)
            """,
            (
                borrower_id,
                payload.full_name,
                payload.phone_number,
                payload.address,
                payload.email,
                payload.notes,
                now,
            ),
        )
    export_to_excel()
    return {"borrower_id": borrower_id, "status": "created"}


@router.get("/loans")
def list_loans():
    with get_connection() as conn:
        rows = conn.execute("SELECT * FROM loans ORDER BY start_date DESC").fetchall()
    return [dict(r) for r in rows]


@router.post("/loans")
def create_loan(payload: LoanCreate):
    loan_id = f"LN-{uuid4().hex[:6].upper()}"
    with get_connection() as conn:
        borrower = conn.execute(
            "SELECT borrower_id FROM borrowers WHERE borrower_id = ?",
            (payload.borrower_id,),
        ).fetchone()
        if not borrower:
            raise HTTPException(status_code=404, detail="Borrower not found")
        net_disbursed = max(0.0, payload.principal_amount - payload.upfront_profit)
        conn.execute(
            """
            INSERT INTO loans (loan_id, borrower_id, principal_amount, upfront_profit, net_disbursed, outstanding_principal, interest_rate, interest_period, start_date, due_date, status)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'active')
            """,
            (
                loan_id,
                payload.borrower_id,
                payload.principal_amount,
                payload.upfront_profit,
                net_disbursed,
                payload.principal_amount,
                payload.interest_rate,
                payload.interest_period,
                payload.start_date,
                payload.due_date,
            ),
        )
    export_to_excel()
    return {"loan_id": loan_id, "status": "created"}


@router.post("/payments")
def record_payment(payload: PaymentCreate):
    txn_id = f"TXN-{uuid4().hex[:6].upper()}"
    txn_date = payload.transaction_date or datetime.utcnow().isoformat()
    with get_connection() as conn:
        loan = conn.execute(
            "SELECT * FROM loans WHERE loan_id = ?", (payload.loan_id,)
        ).fetchone()
        if not loan:
            raise HTTPException(status_code=404, detail="Loan not found")
        new_outstanding = max(0.0, loan["outstanding_principal"] - payload.amount)
        new_status = "closed" if new_outstanding == 0 else loan["status"]
        conn.execute(
            "UPDATE loans SET outstanding_principal = ?, status = ? WHERE loan_id = ?",
            (new_outstanding, new_status, payload.loan_id),
        )
        conn.execute(
            """
            INSERT INTO transactions (transaction_id, loan_id, borrower_id, transaction_type, amount, payment_method, reference_no, transaction_date)
            VALUES (?, ?, ?, 'repayment', ?, ?, ?, ?)
            """,
            (
                txn_id,
                payload.loan_id,
                loan["borrower_id"],
                payload.amount,
                payload.payment_method,
                payload.reference_no,
                txn_date,
            ),
        )
    export_to_excel()
    return {
        "transaction_id": txn_id,
        "new_outstanding": new_outstanding,
        "loan_status": new_status,
    }
