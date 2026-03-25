from pydantic import BaseModel
from datetime import datetime
from typing import Optional

class TaskCreate(BaseModel):
    title: str
    description: str
    due_date: datetime
    status: str
    blocked_by: Optional[str] = None

class Task(TaskCreate):
    id: str