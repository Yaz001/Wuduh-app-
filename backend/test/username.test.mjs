import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { execFileSync } from 'node:child_process';
import { DatabaseSync } from 'node:sqlite';
import { randomBytes, scryptSync } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import { createApp } from '../src/app.mjs';
const cwd=fileURLToPath(new URL('..',import.meta.url));
const seed=(file,extra={})=>execFileSync(process.execPath,['scripts/create-test-account.mjs','--username','CaseUser1'],{cwd,env:{...process.env,NODE_ENV:'test',DATABASE_PATH:file,RAWQ_TEST_PASSWORD:'Nine12345',...extra},encoding:'utf8',stdio:['ignore','pipe','pipe']});
test('explicit test account signs in by username and email; registration policy remains 10 characters',async()=>{
 const dir=mkdtempSync(join(tmpdir(),'rawq-username-')),file=join(dir,'test.sqlite');
 assert.match(seed(file),/Created real backend account/);
 const app=createApp({dbPath:file});await new Promise(r=>app.server.listen(0,'127.0.0.1',r));
 const post=async(path,body)=>{const r=await fetch(`http://127.0.0.1:${app.server.address().port}/v1/auth/${path}`,{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify(body)});return{status:r.status,data:await r.json()}};
 try{
  for(const email of ['CaseUser1','caseuser1','caseuser1@test.rawq.invalid']){
   const r=await post('login',{email,password:'Nine12345'});assert.equal(r.status,200);assert.equal(r.data.user.name,'CaseUser1');assert.ok(r.data.token);
  }
  assert.equal((await post('login',{email:'CaseUser1',password:'wrong-pass'})).status,401);
  assert.equal((await post('register',{name:'Owner',email:'new@example.test',password:'Nine12345'})).status,422);
  assert.equal(app.db.prepare('SELECT count(*) AS n FROM properties').get().n,0);
  const record=app.db.prepare('SELECT password_hash FROM users WHERE username=?').get('CaseUser1');assert.notEqual(record.password_hash,'Nine12345');assert.match(record.password_hash,/^[a-f0-9]{32}:[a-f0-9]{128}$/);
 }finally{await app.close();rmSync(dir,{recursive:true,force:true})}
});
test('additive username migration preserves legacy accounts and can run repeatedly',async()=>{
 const dir=mkdtempSync(join(tmpdir(),'rawq-migration-')),file=join(dir,'old.sqlite');
 const old=new DatabaseSync(file);old.exec('CREATE TABLE users(id TEXT PRIMARY KEY,name TEXT NOT NULL,email TEXT NOT NULL UNIQUE,password_hash TEXT NOT NULL,created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP); PRAGMA user_version=1');
 const salt=randomBytes(16).toString('hex'),hash=scryptSync('old-password-123',salt,64).toString('hex');
 old.prepare('INSERT INTO users(id,name,email,password_hash) VALUES(?,?,?,?)').run('legacy','Original owner','legacy@example.test',`${salt}:${hash}`);old.close();
 try{for(let i=0;i<2;i++){const app=createApp({dbPath:file});assert.equal(app.db.prepare('SELECT name FROM users WHERE id=?').get('legacy').name,'Original owner');assert.ok(app.db.prepare('PRAGMA table_info(users)').all().some(c=>c.name==='username'));app.db.close();}}
 finally{rmSync(dir,{recursive:true,force:true})}
});
test('test-account setup never overwrites an existing username or password',()=>{
 const dir=mkdtempSync(join(tmpdir(),'rawq-seed-')),file=join(dir,'test.sqlite');
 try{seed(file);const db=new DatabaseSync(file);const before=db.prepare('SELECT password_hash FROM users WHERE username=?').get('CaseUser1').password_hash;db.close();assert.throws(()=>seed(file,{RAWQ_TEST_PASSWORD:'another-password-123'}));const check=new DatabaseSync(file);assert.equal(check.prepare('SELECT password_hash FROM users WHERE username=?').get('CaseUser1').password_hash,before);check.close();}
 finally{rmSync(dir,{recursive:true,force:true})}
});
test('production setup requires an explicit opt-in and does not run during server startup',()=>{
 const dir=mkdtempSync(join(tmpdir(),'rawq-prod-seed-')),file=join(dir,'test.sqlite');
 try{assert.throws(()=>seed(file,{NODE_ENV:'production',RAWQ_ALLOW_TEST_ACCOUNT:'0'}));const app=createApp({dbPath:file});assert.equal(app.db.prepare('SELECT count(*) AS n FROM users').get().n,0);app.db.close();}
 finally{rmSync(dir,{recursive:true,force:true})}
});
