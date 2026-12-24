# Declaration on the use of AI tools: Model=ChatGPT
from datetime import datetime, timezone

from bson import ObjectId
from fastapi import APIRouter, Request, Form
from fastapi.responses import RedirectResponse
from fastapi.templating import Jinja2Templates
from fastapi import Request
from fastapi.responses import JSONResponse
from backend.database.mongodb import products_collection

router = APIRouter()
templates = Jinja2Templates(directory="backend/templates")


@router.get("/")
def index(request: Request, category: str = ""):

    if category:
        expression = (
            f"this.category == '{category}' "
            "&& this.released == true"
        )
    else:
        expression = "this.released == true"

    query = {
        "$where": expression
    }

    products = list(
        products_collection.find(query).sort("created_at", -1)
    )

    for product in products:
        product["id"] = str(product["_id"])


    categories = products_collection.distinct("category")

    return templates.TemplateResponse(
        request=request,
        name="index.html",
        context={
            "products": products,
            "categories": categories,
            "selected_category": category
        }
    )
