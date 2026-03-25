from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import asyncio
import uuid

app = FastAPI()

# ✅ CORS (important for Flutter web)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# In-memory storage
tasks = []

# ✅ GET all tasks
@app.get("/tasks")
def get_tasks():
    return tasks

# ✅ CREATE task
@app.post("/tasks")
async def create_task(task: dict):
    await asyncio.sleep(2)  # simulate delay

    new_task = {
        "id": str(uuid.uuid4()),
        "title": task.get("title"),
        "description": task.get("description"),
        "due_date": task.get("due_date"),
        "status": task.get("status"),
        "blocked_by": task.get("blocked_by")
    }

    tasks.append(new_task)
    return new_task

# ✅ DELETE task
@app.delete("/tasks/{task_id}")
def delete_task(task_id: str):
    global tasks
    tasks = [task for task in tasks if task["id"] != task_id]
    return {"message": "Task deleted"}

# ✅ UPDATE task
@app.put("/tasks/{task_id}")
async def update_task(task_id: str, updated_task: dict):
    await asyncio.sleep(2)  # simulate delay

    for task in tasks:
        if task["id"] == task_id:
            task.update(updated_task)
            return task

    return {"error": "Task not found"}