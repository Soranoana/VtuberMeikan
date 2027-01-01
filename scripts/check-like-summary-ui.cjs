// Use PROFILE_UI_CHECK with check_profile_api.py's disposable environment.
const assert=require('node:assert/strict');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
 const browser=await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
 try {
  const page=await browser.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
  const base='http://localhost:3301';
  const summary=await (await page.request.get(base+'/api/my-like-summary',{headers:{'X-Vtuber-Request':'1'}})).json();
  await page.route('**/api/my-like-summary',route=>route.fulfill({status:500,contentType:'application/json',body:JSON.stringify({message:'集計取得テストエラー'})}));
  await page.goto(base+'/user');
  await page.getByRole('button',{name:'いいねを再読み込み'}).waitFor();
  assert.equal(await page.getByText('まだあなたの編集をいいねしたVtuberはありません',{exact:true}).count(),0);
  await page.unroute('**/api/my-like-summary');
  await page.getByRole('button',{name:'いいねを再読み込み'}).click();
  const verify=async()=>{
   for(const [label,value] of [['ほかのユーザーからの獲得いいね数',summary.totalReceived],['VTuber本人からのいいね数',summary.ownerReceived],['あなたが編集履歴にいいねした数',summary.sentEdits],['あなたがいいねしたVtuber数',summary.likedProfileIds.length]]) {
    const cell=page.getByRole('row').filter({has:page.getByText(label,{exact:true})}).locator('td').last();
    await page.waitForFunction(({label,value})=>[...document.querySelectorAll('tr')].some(r=>r.cells[0]?.textContent===label && r.cells[1]?.textContent===String(value)),{label,value});
    assert.equal(await cell.textContent(),String(value));
   }
   const section=page.getByRole('heading',{name:'あなたの編集をいいねしたVtuber',exact:true}).locator('..');
   await section.getByText('本人いいね集計テスト更新',{exact:true}).waitFor();
   assert.equal(await section.getByText('本人いいね集計テスト更新',{exact:true}).count(),1);
   assert.equal(await section.getByText('別のVTuber集計テスト',{exact:true}).count(),0);
  };
  await verify();await page.reload();await verify();
  assert.deepEqual(errors,[]);
  console.log('PASS UI: personal like totals, owner profile list, retry without false empty result, reload');
 } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
