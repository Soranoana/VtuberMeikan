const assert=require('node:assert/strict');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
 const browser=await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
 try {
  const page=await browser.newPage();const errors=[];page.on('pageerror',e=>errors.push(e.message));
  const logs=[];page.on('console',msg=>logs.push(msg.text()));
  await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
  await page.goto('http://localhost:3301/contact');
  await page.getByLabel('メールアドレス').fill('private-ui-test@example.com');
  await page.getByLabel('件名',{exact:false}).fill('保存失敗の入力保持');
  await page.getByLabel('問い合わせ内容').fill('UIテスト専用の本文');
  await page.route('**/api/contact',route=>route.fulfill({status:500,contentType:'application/json',body:JSON.stringify({message:'保存失敗テスト'})}));
  await page.getByRole('button',{name:'送信する',exact:true}).click();
  await page.getByRole('alert').filter({hasText:'保存失敗テスト'}).waitFor();
  assert.equal(await page.getByLabel('問い合わせ内容').inputValue(),'UIテスト専用の本文');
  assert.equal(await page.getByText('お問い合わせを開発用DBに保存しました',{exact:true}).count(),0);
  await page.unroute('**/api/contact');
  let sent=0;await page.route('**/api/contact',route=>{sent++;return route.continue();});
  const response=page.waitForResponse(r=>r.url().endsWith('/api/contact') && r.request().method()==='POST');
  await page.getByRole('button',{name:'送信する',exact:true}).evaluate(b=>{b.click();b.click();});
  assert.equal((await response).status(),201);
  await page.getByText('お問い合わせを開発用DBに保存しました',{exact:true}).waitFor();
  assert.equal(sent,1);
  assert.equal(logs.some(x=>x.includes('private-ui-test@example.com') || x.includes('UIテスト専用の本文')),false);
  assert.deepEqual(errors,[]);
  console.log('PASS UI: contact save, failed save retention, double click, no false success or personal data console logging');
 } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
