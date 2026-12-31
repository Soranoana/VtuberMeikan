// Run via PROFILE_UI_CHECK in check_profile_api.py, against its disposable server.
const assert = require('node:assert/strict');
const {chromium} = require(process.env.PLAYWRIGHT_MODULE || 'playwright');
(async()=>{
  const browser = await chromium.launch({headless:true,...(process.env.PLAYWRIGHT_EXECUTABLE ? {executablePath:process.env.PLAYWRIGHT_EXECUTABLE} : {})});
  try {
    const page = await browser.newPage({viewport:{width:1280,height:1000}});
    const failures=[];page.on('pageerror',error=>failures.push(error.message));
    await page.route('**/*',route=>/^https?:\/\/(localhost|127\.0\.0\.1)(:|\/)/.test(route.request().url()) ? route.continue() : route.abort());
    const base='http://localhost:3301';
    const created=await page.request.post(base+'/api/profiles',{headers:{'X-Vtuber-Request':'1'},data:{name:'いいね・コメント画面検証'}});
    assert.equal(created.status(),201);const profile=await created.json();
    const detail=base+'/vtuber/'+profile.id, api=base+'/api/profiles/'+profile.id;
    await page.goto(detail);
    const like=page.getByRole('button',{name:'プロフィールにいいね',exact:true});
    await like.waitFor();
    const savedLike=page.waitForResponse(r=>r.url()===api+'/likes' && r.request().method()==='PUT');
    await like.evaluate(button=>{button.click();button.click();});
    assert.equal((await savedLike).status(),200);
    await page.getByRole('button',{name:'プロフィールのいいねを取り消す',exact:true}).waitFor();
    await page.reload();
    await page.getByRole('button',{name:'プロフィールのいいねを取り消す',exact:true}).waitFor();
    assert.deepEqual((await (await page.request.get(api+'/likes')).json()).profile,{count:1,liked:true});

    const message="UIコメント <script>alert('実行しない')</script>\n2行目";
    await page.getByLabel('コメント本文').fill(message);
    const savedComment=page.waitForResponse(r=>r.url()===api+'/comments' && r.request().method()==='POST');
    await page.getByRole('button',{name:'投稿する',exact:true}).evaluate(button=>{button.click();button.click();});
    assert.equal((await savedComment).status(),201);
    const comments=await (await page.request.get(api+'/comments')).json();
    assert.equal(comments.comments.length,1);assert.equal(comments.comments[0].message,message);
    await page.reload();
    await page.locator('p').filter({hasText:message}).waitFor();
    assert.equal(await page.locator('script').filter({hasText:"alert('実行しない')"}).count(),0);
    await page.getByRole('button',{name:'編集履歴',exact:true}).first().click();
    const editLike=page.getByRole('button',{name:'この編集にいいね（0）',exact:true});
    const savedEditLike=page.waitForResponse(r=>r.url()===api+'/likes' && r.request().method()==='PUT');
    await editLike.click();assert.equal((await savedEditLike).status(),200);
    await page.getByRole('button',{name:'この編集にいいね（1）',exact:true}).waitFor();
    await page.reload();
    await page.getByRole('button',{name:'編集履歴',exact:true}).first().click();
    const editUnlike=page.getByRole('button',{name:'この編集にいいね（1）',exact:true});
    await editUnlike.waitFor();assert.equal(await editUnlike.getAttribute('aria-pressed'),'true');
    const removedEditLike=page.waitForResponse(r=>r.url()===api+'/likes' && r.request().method()==='PUT');
    await editUnlike.click();assert.equal((await removedEditLike).status(),200);
    await page.goto(base+'/user');
    await page.locator('p').filter({hasText:message}).waitFor();
    await page.goto(detail);
    const unlike=page.getByRole('button',{name:'プロフィールのいいねを取り消す',exact:true});
    const removedLike=page.waitForResponse(r=>r.url()===api+'/likes' && r.request().method()==='PUT');
    await unlike.click();assert.equal((await removedLike).status(),200);
    await page.getByRole('button',{name:'プロフィールにいいね',exact:true}).waitFor();
    await page.reload();await page.getByRole('button',{name:'プロフィールにいいね',exact:true}).waitFor();
    assert.deepEqual((await (await page.request.get(api+'/likes')).json()).profile,{count:0,liked:false});
    if(process.env.SOCIAL_UI_SCREENSHOT) await page.screenshot({path:process.env.SOCIAL_UI_SCREENSHOT,fullPage:false});
    assert.deepEqual(failures,[]);
    console.log('PASS UI: profile/edit likes, comments, double-click prevention, reload, personal history, safe text rendering');
  } finally {await browser.close();}
})().catch(error=>{console.error(error);process.exitCode=1;});
