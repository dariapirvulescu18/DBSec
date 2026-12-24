# Declaration on the use of AI tools: Model=ChatGPT
from fastapi import APIRouter, Request
from fastapi.responses import RedirectResponse
from fastapi.templating import Jinja2Templates

from backend.database.mongodb import users_collection
from backend.database.neo4j import driver
from backend.database.mongodb import users_collection

router = APIRouter()
templates = Jinja2Templates(directory="backend/templates")


# Vulerable login
@router.get("/login/vulnerable")
def vulnerable_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="login_vulnerable.html"
    )


# Secure Login
@router.get("/login/secure")
def secure_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="login_secure.html"
    )


@router.post("/login/vulnerable")
async def vulnerable_login(request: Request):
    data = await request.json()

    username = data.get("username")
    password = data.get("password")

    user = users_collection.find_one({
        "username": username,
        "password": password
    })

    if user:
        request.session.clear()
        request.session["username"] = user["username"]

        return {
            "success": True,
            "message": "Login successful"
        }

    return {
        "success": False,
        "message": "Incorrect username or password."
    }


@router.post("/login/secure")
async def secure_login(request: Request):
    data = await request.json()

    username = data.get("username")
    password = data.get("password")

    if not isinstance(username, str) or not isinstance(password, str):
        return {
            "success": False,
            "message": "Incorect authentication data"
        }

    if not username or not password:
        return {
            "success": False,
            "message": "Complete both fields"
        }

    user = users_collection.find_one({
        "username": username,
        "password": password
    })

    if user:
        request.session.clear()
        request.session["username"] = user["username"]

        return {
            "success": True,
            "message": "Login successful"
        }

    return {
        "success": False,
        "message": "Incorrect username or password."
    }



@router.get("/my-profile")
def my_profile(request: Request):
    username = request.session.get("username")

    if not username:
        return RedirectResponse("/login/secure", status_code=303)

    user = users_collection.find_one(
        {"username": username},
        {"_id": 0, "password": 1}
    )

    if not user:
        return RedirectResponse("/login/secure", status_code=303)

    return templates.TemplateResponse(
        request=request,
        name="my_profile.html",
        context={
            "username": username,
            "password": user["password"]
        }
    )


@router.get("/my-profile")
def my_profile(request: Request):

    username = request.session.get("username")

    if not username:
        return RedirectResponse(
            "/login/secure",
            status_code=303
        )

    user = users_collection.find_one({
        "username": username
    })

    with driver.session() as session:
        result = session.run(
            """
            MATCH (u:User {username: $username})
                    -[:PURCHASED]->
                    (p:Product)
            RETURN
                p.name AS name,
                p.category AS category
            """,
            username=username
        )

        purchased_products = [
            record.data() for record in result
        ]

    return templates.TemplateResponse(
        request=request,
        name="my_profile.html",
        context={
            "username": username,
            "purchased_products": purchased_products
        }
    )
    
@router.post("/logout")
def logout(request: Request):
    request.session.clear()

    return RedirectResponse(
        "/login/secure",
        status_code=303
    )
