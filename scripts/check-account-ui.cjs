// Run through PROFILE_UI_CHECK in check_profile_api.py; uses only its temporary DB.
const assert = require('node:assert/strict');
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
  const browser=await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
  try {
    const page=await browser.newPage({viewport:{width:1280,height:1000}});
    const errors=[];page.on('pageerror',e=>errors.push(e.message));
    await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
    const base='http://localhost:3301', url=base+'/api/my-account', headers={'X-Vtuber-Request':'1'};
    const get=()=>page.request.get(url,{headers});
    const put=data=>page.request.put(url,{headers,data});
    assert.equal((await page.request.get(url)).status(),403);
    assert.equal((await page.request.put(url,{headers:{...headers,Origin:'http://example.com'},data:{userName:'拒否',nameHidden:false}})).status(),403);
    assert.equal((await page.request.post(url,{headers})).status(),405);
    const original=await (await get()).json();
    for(const data of [null,{}, {userName:4,nameHidden:false},{userName:'a',nameHidden:'false'},{userName:'a'.repeat(65),nameHidden:false},{userName:'a\0b',nameHidden:false}]) assert.equal((await put(data)).status(),400);
    assert.deepEqual(await (await get()).json(),original);
    const unicode='😀'.repeat(64);
    assert.equal((await put({userName:unicode,nameHidden:false,user_id:1,user_role_physical_name:1})).status(),200);
    assert.equal((await (await get()).json()).userName,unicode);
    assert.equal((await put({userName:'  ',nameHidden:false})).status(),200);
    assert.equal((await (await get()).json()).userName,'');
    await page.goto(base+'/user');
    const change=page.getByRole('button',{name:'変更',exact:true});
    await change.click();
    const dialog=page.getByRole('dialog',{name:'ユーザー名の変更'});
    await dialog.getByLabel('新しいユーザー名').fill('保存後のユーザー');
    await dialog.getByLabel('ユーザー名を表示しない').check();
    let submissions=0;
    await page.route('**/api/my-account',async route=>{
      if(route.request().method()!=='PUT') return route.continue();
      submissions++;
      await route.fulfill({status:500,contentType:'application/json',body:JSON.stringify({message:'テスト用の保存失敗'})});
    });
    await dialog.getByRole('button',{name:'変更を確定'}).click();
    await dialog.getByRole('alert').waitFor();
    assert.equal(await dialog.getByLabel('新しいユーザー名').inputValue(),'保存後のユーザー');
    assert.equal(await dialog.getByLabel('ユーザー名を表示しない').isChecked(),true);
    await page.unroute('**/api/my-account');
    await page.route('**/api/my-account',async route=>{
      if(route.request().method()==='PUT') submissions++;
      await route.continue();
    });
    await dialog.getByRole('button',{name:'変更を確定'}).evaluate(b=>{b.click();b.click();});
    await dialog.waitFor({state:'hidden'});
    assert.equal(submissions,2);
    await page.reload();
    await page.getByText('（匿名ユーザー）',{exact:true}).waitFor();
    assert.equal((await (await get()).json()).userName,'保存後のユーザー');
    const profile=await (await page.request.post(base+'/api/profiles',{headers,data:{name:'匿名設定検証'}})).json();
    const comments=base+'/api/profiles/'+profile.id+'/comments';
    const comment=await page.request.post(comments,{headers,data:{message:'設定反映検証'}});
    assert.equal(comment.status(),201);assert.equal((await comment.json()).userName,'匿名');
    await change.click();
    await dialog.getByLabel('ユーザー名を表示しない').uncheck();
    await dialog.getByRole('button',{name:'変更を確定'}).click();
    await dialog.waitFor({state:'hidden'});
    const listed=await (await page.request.get(comments)).json();
    assert.equal(listed.comments[0].userName,'保存後のユーザー');
    assert.equal((await (await get()).json()).registeredAt,original.registeredAt);
    assert.deepEqual(errors,[]);
    console.log('PASS: account validation, local request guards, Unicode/blank name, failed-save retention, double click, reload, comment anonymity, registration date');
  } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
