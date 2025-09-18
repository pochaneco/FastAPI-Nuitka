from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
from typing import Optional
import logging

logger = logging.getLogger(__name__)
logging.basicConfig(
    level=logging.INFO, format="[%(asctime)s] %(levelname)s in %(name)s: %(message)s"
)

app = FastAPI(title="FastAPI Nuitka Sample", version="0.1.0")


class Item(BaseModel):
    id: int
    name: str
    description: Optional[str] = None


_DB: dict[int, Item] = {}


@app.get("/", tags=["root"])
async def root():
    return {"message": "Hello FastAPI + Nuitka"}


@app.get("/healthz", tags=["health"])
async def healthz():
    return {"status": "ok"}


@app.post("/items", response_model=Item, tags=["items"], status_code=201)
async def create_item(item: Item):
    if item.id in _DB:
        raise HTTPException(status_code=409, detail="Item already exists")
    _DB[item.id] = item
    logger.info("Created item %s", item.id)
    return item


@app.get("/items/{item_id}", response_model=Item, tags=["items"])
async def read_item(item_id: int):
    item = _DB.get(item_id)
    if not item:
        raise HTTPException(status_code=404, detail="Item not found")
    return item
