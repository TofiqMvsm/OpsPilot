from fastapi import FastAPI
import os 


app = FastAPI()


@app.get('/health')
async def health():
    return {"status" : "healthy", "environment" :  os.getenv("ENVIRONMENT","local")}
