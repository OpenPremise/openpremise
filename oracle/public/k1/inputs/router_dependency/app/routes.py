from fastapi import APIRouter, Depends, HTTPException, Request

items = APIRouter(prefix="/items")


def current_user(request: Request):
    user = request.headers.get("X-User")
    if not user:
        raise HTTPException(status_code=401)
    return user


@items.get("/{item_id}")
def read_item(item_id: int, user: str = Depends(current_user)):
    return {"id": item_id, "owner": user}


@items.post("/")
async def create_item(payload: dict, user: str = Depends(current_user)):
    return {"created": payload, "by": user}
