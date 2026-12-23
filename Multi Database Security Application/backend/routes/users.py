
from fastapi import APIRouter, Request
from fastapi.templating import Jinja2Templates
from backend.database.neo4j import driver

router = APIRouter()
templates = Jinja2Templates(directory="backend/templates")


@router.get("/users/search-vulnerable")
def search_users_page(request: Request):
    return templates.TemplateResponse(
        request=request,
        name="search_users_vulnerable.html",
        context={
            "users": [],
            "searched": False,
            "error": None
        }
    )


@router.get("/users/search-vulnerable/results")
def search_users_vulnerable(request: Request, username: str = ""):
    users = []
    error = None

    try:
        with driver.session() as session:
            # INTENTIONAT VULNERABIL:
            # Inputul este concatenat direct in query.
            query = f"""
                MATCH (u:User)
                WHERE u.username = '{username}'
                RETURN u.username AS username,
                       u.role AS role
            """

            result = session.run(query)
            users = [record.data() for record in result]

    except Exception as e:
        error = str(e)

    return templates.TemplateResponse(
        request=request,
        name="search_users_vulnerable.html",
        context={
            "users": users,
            "searched": True,
            "username": username,
            "error": error
        }
    )
