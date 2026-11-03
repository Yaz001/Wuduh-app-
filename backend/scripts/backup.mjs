import {DatabaseSync,backup} from 'node:sqlite';
import {resolve} from 'node:path';
import {mkdirSync} from 'node:fs';
const folder=resolve(process.env.BACKUP_DIRECTORY||'backups');mkdirSync(folder,{recursive:true});
const db=new DatabaseSync(process.env.DATABASE_PATH||'data/rawq.sqlite',{readOnly:true});
const destination=resolve(folder,`rawq-${new Date().toISOString().replace(/[:.]/g,'-')}.sqlite`);
await backup(db,destination);db.close();console.log(destination);
