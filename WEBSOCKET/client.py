
import asyncio
from websockets.asyncio.client import connect

async def main():

    uri = "ws://localhost:8765"

    async with connect(uri) as websocket:

        print("Connected to server!")

        while True:

            message = input("You: ")

            if message.lower() == "exit":
                break

            await websocket.send(message)

            response = await websocket.recv()

            print("Server:", response)


asyncio.run(main())
