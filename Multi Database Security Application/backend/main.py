# Declaration on the use of AI tools: Model=ChatGPT
from fastapi import FastAPI
from fastapi.staticfiles import StaticFiles
from starlette.middleware.sessions import SessionMiddleware
import os
from dotenv import load_dotenv

from backend.routes import products, auth
from backend.database.mongodb import products_collection
from backend.routes.users import router as users_router

load_dotenv()

app = FastAPI(title="Multi Database Security Application")

app.add_middleware(
    SessionMiddleware,
    secret_key=os.getenv("SESSION_SECRET", "local-development-secret"),
    session_cookie="multidb_session",
    same_site="lax",
    https_only=False
)

app.mount(
    "/static",
    StaticFiles(directory="backend/static"),
    name="static"
)

app.include_router(products.router)
app.include_router(auth.router)
app.include_router(users_router)

