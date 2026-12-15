from typing import List, Dict, Any
from fastapi import APIRouter
from pydantic import BaseModel

router = APIRouter()

# In-memory idempotency set for duplicate operation prevention
_processed_operation_ids: set[str] = set()


class SyncOperation(BaseModel):
    operation_id: str
    entity_type: str
    payload: Dict[str, Any]


class SyncPushRequest(BaseModel):
    spreadsheet_id: str
    operations: List[SyncOperation]


@router.post("/push")
def push_operations(request: SyncPushRequest):
    synced_ids: List[str] = []
    skipped_duplicates: List[str] = []

    for op in request.operations:
        if op.operation_id in _processed_operation_ids:
            skipped_duplicates.append(op.operation_id)
            continue
        _processed_operation_ids.add(op.operation_id)
        synced_ids.append(op.operation_id)

    return {
        "status": "ok",
        "synced_ids": synced_ids,
        "skipped_duplicates": skipped_duplicates,
    }
