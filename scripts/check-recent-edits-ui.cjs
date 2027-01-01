// Run via PROFILE_UI_CHECK with the disposable API check environment.
const assert=require('node:assert/strict');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
 const browser=await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
 try {
  const page=await browser.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
  const base='http://localhost:3301';
  const ids=(await (await page.request.get(base+'/api/my-recent-edits',{headers:{'X-Vtuber-Request':'1'}})).json()).profileIds;
  const profiles=await (await page.request.get(base+'/api/profiles')).json();
  const names=ids.map(id=>profiles.find(p=>p.id===id).name);
  await page.route('**/api/my-recent-edits',route=>route.fulfill({status:500,contentType:'application/json',body:JSON.stringify({message:'履歴取得テストエラー'})}));
  await page.goto(base+'/user');
  await page.getByRole('button',{name:'編集履歴を再読み込み'}).waitFor();
  assert.equal(await page.getByText('まだ編集したVtuberはありません',{exact:true}).count(),0);
  await page.unroute('**/api/my-recent-edits');
  await page.getByRole('button',{name:'編集履歴を再読み込み'}).click();
  const section=page.getByRole('heading',{name:'最近あなたが編集したVtuber',exact:true}).locator('..');
  const verify=async()=>{
   await section.getByRole('heading',{level:3}).nth(names.length-1).waitFor();
   assert.deepEqual(await section.getByRole('heading',{level:3}).allTextContents(),names);
  };
  await verify();await page.reload();await verify();
  await section.getByRole('heading',{level:3}).first().click();
  await page.waitForURL(base+'/vtuber/'+ids[0]);
  await page.goto(base+'/');
  const topSection=page.getByRole('heading',{name:'最近あなたが編集したVTuber',exact:true}).locator('..');
  await topSection.getByRole('heading',{name:names[names.length-1],exact:true}).waitFor();
  assert.deepEqual((await topSection.getByRole('heading',{level:3}).allTextContents()).slice(1),names);
  await page.reload();
  await topSection.getByRole('heading',{name:names[names.length-1],exact:true}).waitFor();
  assert.deepEqual((await topSection.getByRole('heading',{level:3}).allTextContents()).slice(1),names);
  assert.deepEqual(errors,[]);
  console.log('PASS UI: recent edit order, retry, reload persistence and current profile link');
 } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
