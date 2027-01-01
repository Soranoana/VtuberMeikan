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
  for (const option of initial.options) {
    await select.selectOption(option.id);
    await page.getByRole('button',{name:'テーマを保存',exact:true}).click();
    await page.waitForFunction(value=>document.documentElement.dataset.theme===value,option.value);
    await page.reload();
    await page.waitForFunction(value=>document.documentElement.dataset.theme===value,option.value);
    await page.getByRole('button',{name:'変更',exact:true}).waitFor();
    assert.equal(await page.getByRole('button',{name:'変更',exact:true}).evaluate(el=>el.getBoundingClientRect().right<=window.innerWidth),true);
    await page.screenshot({animations:'disabled',path:'/tmp/vtuber-theme-'+option.value+'.png'});
    // Text and surfaces must remain distinguishable in each palette.
    const colors=await page.locator('[data-slot="card"]').first().evaluate(el=>({text:getComputedStyle(el).color,bg:getComputedStyle(el).backgroundColor}));
    assert.notEqual(colors.text,colors.bg);
    await page.getByRole('button',{name:'変更',exact:true}).click();
    await page.getByRole('dialog',{name:'ユーザー名の変更'}).waitFor();
    await page.getByRole('button',{name:'キャンセル',exact:true}).click();
    await page.goto(base+'/vtuber/mirai001');
    await page.waitForFunction(value=>document.documentElement.dataset.theme===value,option.value);
    await page.setViewportSize({width:390,height:844});
    await page.screenshot({animations:'disabled',path:'/tmp/vtuber-theme-mobile-'+option.value+'.png'});
    assert.equal(await page.evaluate(()=>document.documentElement.scrollWidth<=window.innerWidth),true);
    await page.setViewportSize({width:1280,height:900});
    await page.goto(base+'/user');
  }
  await page.getByRole('button',{name:'ログアウト',exact:true}).last().click();
  await page.waitForFunction(()=>document.documentElement.dataset.theme==='default');
  assert.deepEqual(errors,[]);
  console.log('PASS UI: master choices, save failure/retry, four themes, reload/navigation, dialogs, mobile layout and logout reset');
 } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
