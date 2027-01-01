// Uses the disposable server started by check_profile_api.py.
const assert=require('node:assert/strict');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
 const browser=await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
 try {
  const page=await browser.newPage({viewport:{width:1280,height:1000}}), errors=[];
  page.on('pageerror',e=>errors.push(e.message));
  await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
  const base='http://localhost:3301';
  const created=await page.request.post(base+'/api/profiles',{headers:{'X-Vtuber-Request':'1'},data:{name:'通報・削除申請画面検証'}});
  assert.equal(created.status(),201);const profile=await created.json(), api=base+'/api/profiles/'+profile.id;
  await page.goto(base+'/vtuber/'+profile.id);
  await page.getByRole('button',{name:'通報する',exact:true}).first().click();
  let dialog=page.getByRole('dialog',{name:'通報する',exact:true});
  await dialog.getByRole('combobox').locator('option').nth(1).waitFor({state:'attached'});
  await dialog.getByRole('combobox').selectOption({index:1});
  assert(await dialog.getByRole('button',{name:'通報する',exact:true}).isDisabled());
  await dialog.getByRole('textbox').fill('画面で通報内容を入力');
  // Failed save keeps the entered detail, then a deliberate retry succeeds.
  await page.route('**/reports',route=>route.request().method()==='POST' ? route.fulfill({status:500,contentType:'application/json',body:JSON.stringify({message:'検証用エラー'})}) : route.continue());
  await dialog.getByRole('button',{name:'通報する',exact:true}).click();
  await dialog.getByRole('alert').waitFor();assert.equal(await dialog.getByRole('textbox').inputValue(),'画面で通報内容を入力');
  await page.unroute('**/reports');
  let sent=page.waitForResponse(r=>r.url()===api+'/reports' && r.request().method()==='POST');
  await dialog.getByRole('button',{name:'通報する',exact:true}).evaluate(b=>{b.click();b.click();});
  assert.equal((await sent).status(),201);await dialog.waitFor({state:'detached'});
  await page.getByRole('button',{name:'編集履歴',exact:true}).first().click();
  await page.getByRole('button',{name:'通報',exact:true}).first().click();
  dialog=page.getByRole('dialog',{name:'編集履歴を通報する',exact:true});
  await dialog.getByRole('combobox').locator('option').nth(1).waitFor({state:'attached'});
  await dialog.getByRole('combobox').selectOption({index:1});await dialog.getByRole('textbox').fill('編集履歴の通報詳細');
  sent=page.waitForResponse(r=>r.url()===api+'/reports' && r.request().method()==='POST');
  await dialog.getByRole('button',{name:'編集履歴を通報する',exact:true}).evaluate(b=>{b.click();b.click();});
  const editResponse=await sent;assert.equal(editResponse.status(),201);
  assert.equal(editResponse.request().postDataJSON().editId,(await (await page.request.get(api)).json()).editHistory[0].id);
  await dialog.waitFor({state:'detached'});
  await page.goto(base+'/edit/'+profile.id);
  await page.getByRole('button',{name:'削除を申請する',exact:true}).click();
  dialog=page.getByRole('dialog',{name:'削除を申請する',exact:true});
  await dialog.getByRole('combobox').locator('option').nth(1).waitFor({state:'attached'});
  await dialog.getByRole('combobox').selectOption({index:1});await dialog.getByRole('textbox').fill('削除申請の補足説明');
  sent=page.waitForResponse(r=>r.url()===api+'/delete-requests' && r.request().method()==='POST');
  await dialog.getByRole('button',{name:'削除を申請する',exact:true}).evaluate(b=>{b.click();b.click();});
  assert.equal((await sent).status(),201);await dialog.waitFor({state:'detached'});
  assert.equal((await page.request.get(api)).status(),200);
  await page.reload();await page.getByRole('button',{name:'削除を申請する',exact:true}).click();
  dialog=page.getByRole('dialog');await dialog.getByRole('combobox').locator('option').nth(1).waitFor({state:'attached'});
  await dialog.getByRole('combobox').selectOption({index:1});await dialog.getByRole('textbox').fill('重複申請');
  await dialog.getByRole('button',{name:'削除を申請する',exact:true}).click();
  await dialog.getByText('このプロフィールは削除申請中です。判断が完了するまでお待ちください。').waitFor();
  assert.equal(await dialog.getByRole('textbox').inputValue(),'重複申請');assert.deepEqual(errors,[]);
  console.log('PASS: report/delete request UI, required detail, error retention/retry, double clicks, public profile, pending conflict');
 } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
