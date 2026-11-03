import { createApp } from './app.mjs';
const port=Number(process.env.PORT||8080);
const app=createApp({dbPath:process.env.DATABASE_PATH||'data/rawq.sqlite',allowedOrigins:(process.env.ALLOWED_ORIGINS||'').split(',').filter(Boolean)});
app.server.listen(port,process.env.HOST||'0.0.0.0',()=>console.log(`Rawq API listening on port ${port}`));
for(const signal of ['SIGTERM','SIGINT'])process.on(signal,async()=>{await app.close();process.exit(0)});
