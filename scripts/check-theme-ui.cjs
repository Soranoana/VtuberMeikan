const assert=require('node:assert/strict');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
 const browser=await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
 try {
  const page=await browser.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
  await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
  const base='http://localhost:3301';
  const initial=await (await page.request.get(base+'/api/my-theme',{headers:{'X-Vtuber-Request':'1'}})).json();
  await page.goto(base+'/user');
  const select=page.getByLabel('テーマ選択');
  await select.selectOption(initial.options[2].id);
  assert.deepEqual(await select.locator('option').allTextContents(),initial.options.map(t=>t.label));
  assert.equal(await page.getByText('テーマカラー',{exact:true}).count(),0);
  assert.equal(await page.getByText('表示モード',{exact:true}).count(),0);
  await page.route('**/api/my-theme',route=>route.request().method()==='PUT' ? route.fulfill({status:500,contentType:'application/json',body:JSON.stringify({message:'保存失敗テスト'})}) : route.continue());
  await page.getByRole('button',{name:'テーマを保存',exact:true}).click();
  await page.getByText('保存失敗テスト',{exact:true}).waitFor();
  assert.equal(await select.inputValue(),initial.options[2].id);
  await page.unroute('**/api/my-theme');
  let saves=0;
  await page.route('**/api/my-theme',route=>{if(route.request().method()==='PUT') saves++;return route.continue();});
  await page.getByRole('button',{name:'テーマを保存',exact:true}).evaluate(b=>{b.click();b.click();});
  await page.getByText('テーマの設定を保存しました。',{exact:true}).waitFor();
  assert.equal(saves,1);
  await page.reload();
  await page.waitForFunction(id=>document.querySelector('#account-theme')?.value===id,initial.options[2].id);
  assert.deepEqual(errors,[]);
  console.log('PASS UI: unified master choices, failed save retains choice, double-click prevention, persisted selection');
 } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
