import asyncio
import selectors

from app.main import app
from uvicorn import Config, Server


def run():
    loop = asyncio.SelectorEventLoop(selectors.SelectSelector())
    asyncio.set_event_loop(loop)

    print("Event Loop:", type(loop).__name__)

    config = Config(
        app=app,
        host="0.0.0.0",
        port=8000,
        loop="none",
        reload=False,
    )

    server = Server(config)

    loop.run_until_complete(server.serve())


if __name__ == "__main__":
    run()