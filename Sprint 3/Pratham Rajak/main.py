from fastapi import FastAPI, Request, Form
from fastapi.responses import HTMLResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles
from fastapi.templating import Jinja2Templates
from pymongo import MongoClient
from datetime import datetime

app = FastAPI()
app.mount("/static", StaticFiles(directory="static"), name="static")
templates = Jinja2Templates(directory="templates")

client = MongoClient("mongodb://localhost:27017/")
db = client["inotes"]
notes_collection = db["notes"]

@app.get("/", response_class=HTMLResponse)
def home(request: Request):
    notes = list(notes_collection.find().sort("created_at", -1))
    return templates.TemplateResponse("index.html", {"request": request, "notes": notes})

@app.post("/add")
def add_note(title: str = Form(...), content: str = Form(...)):
    notes_collection.insert_one({
        "title": title,
        "content": content,
        "created_at": datetime.utcnow()
    })
    return RedirectResponse(url="/", status_code=303)
