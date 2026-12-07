import logging

from azure.core.exceptions import HttpResponseError
from fastapi import FastAPI, Request
from fastapi.responses import JSONResponse
from openai import APIError

from recall_rag.api.routes import chat, health
from recall_rag.lifespan import lifespan


logger = logging.getLogger(__name__)

def create_app() -> FastAPI:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s %(name)s: %(message)s",
    )
    app = FastAPI(title="RAG App", lifespan=lifespan)

    # 上流(Foundry IQ / Foundry)のエラーは502として返す
    app.exception_handler(HttpResponseError)
    async def azure_error_handler(request: Request, exception: HttpResponseError) -> JSONResponse:
        logger.error("Azure service error: %s %s", exception.status_code, exception.message)
        return JSONResponse(status_code=502, content={"detail": "Upstream Azure service error"})

    app.exception_handler(APIError)
    async def openai_error_handler(request: Request, exception: APIError) -> JSONResponse:
        logger.error("Foundry model error: %s", exception)
        return JSONResponse(status_code=502, content={"detail": "Upstream foundry model error"})

    app.include_router(health.router)
    app.include_router(chat.router, prefix="/api")

    return app

app = create_app()