const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const ts = require('typescript');
const path = require('node:path');
const source = fs.readFileSync(path.join(__dirname,'../src/server/http.ts'),'utf8');
const js = ts.transpileModule(source,{compilerOptions:{module:ts.ModuleKind.CommonJS}}).outputText;
const sandbox = {exports:{},process:{env:{}},URL,console};
vm.runInNewContext(js,sandbox);
const api=sandbox.exports, env=sandbox.process.env;
const request={headers:{host:'localhost:3000',origin:'http://localhost:3000','x-vtuber-request':'1'}};
for(const mode of ['production','test',undefined]) {
 env.NODE_ENV=mode;env.ENABLE_LOCAL_TEST_USER='true';
 assert.equal(api.developmentWrites(),false);
 assert.throws(()=>api.requireLocalWrite(request),e=>e.status===403);
}
env.NODE_ENV='development';env.ENABLE_LOCAL_TEST_USER='false';
assert.throws(()=>api.requireLocalWrite(request),e=>e.status===403);
env.ENABLE_LOCAL_TEST_USER='true';api.requireLocalWrite(request);
for(const headers of [{host:'example.com'},{origin:'http://example.com'},{origin:'invalid'},{host:'invalid host'},{'x-vtuber-request':''}])
 assert.throws(()=>api.requireLocalWrite({headers:{...request.headers,...headers}}),e=>e.status===403);
console.log('PASS: local opt-in, production disabled, Host/Origin/header validation');
