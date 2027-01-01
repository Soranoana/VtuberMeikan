#!/usr/bin/env python3
"""Integration checks in a disposable DB/app/image volume; never write to the development DB."""
import subprocess, json, time, uuid, urllib.request, urllib.error, urllib.parse, base64, concurrent.futures, os
from pathlib import Path
repo=Path(__file__).resolve().parents[1]
base='http://localhost:3301'
compose=['docker','compose','-f',str(repo/'docker-compose.yml'),'-f',str(repo/'docker-compose.dev.yml')]
def run(args, **kw):
 result=subprocess.run(args,text=True,capture_output=True,**kw)
 if result.returncode: raise RuntimeError(result.stderr or result.stdout)
 return result.stdout
app=run(compose+['ps','-q','app']).strip();pg=run(compose+['ps','-q','postgres']).strip()
if not app or not pg: raise SystemExit('Start the local app and PostgreSQL first.')
info=json.loads(run(['docker','inspect',app]))[0]
network=next(iter(info['NetworkSettings']['Networks']))
uid=uuid.uuid4().hex[:12];db='vtuber_api_check_'+uid;name='vtuber-api-check-'+uid;volume=name+'-images';images_container=name+'-images'
resources=[]
def setup():
 run(['docker','exec',pg,'createdb','-U','postgres',db]);resources.append('db')
 run(['docker','exec',pg,'sh','-c',f'for file in /db/DDL/V*.sql; do psql -X -v ON_ERROR_STOP=1 -U postgres -d {db} -f "$file" || exit; done; psql -X -v ON_ERROR_STOP=1 -U postgres -d {db} -v system_bucket=local-system -f /db/seed/figma_sns_images.sql && psql -X -v ON_ERROR_STOP=1 -U postgres -d {db} -v contents_bucket=local-contents -f /db/seed/content_samples.sql'])
 run(['docker','volume','create',volume]);resources.append('volume')
 args=['docker','run','-d','--name',name,'--network',network,'--volumes-from',app,'--tmpfs','/app/.next','--mount',f'type=volume,source={volume},target=/tmp/api-check-images','-p','127.0.0.1:3301:3000']
 env=dict(DB_HOST='postgres',DB_NAME=db,DB_USER='postgres',DB_PASSWORD='password',NODE_ENV='development',ENABLE_LOCAL_TEST_USER='true',LOCAL_TEST_USER_ID='u0000019',IMAGE_STORAGE_DRIVER='local',IMAGE_LOCAL_ROOT='/tmp/api-check-images',IMAGE_CONTENTS_BASE_URL='http://localhost:3302',IMAGE_SYSTEM_BASE_URL='http://localhost:3302')
 for k,v in env.items():args+=['-e',k+'='+v]
 resources.append('app');run(args+[info['Config']['Image'],'npm','run','dev'])
 for folder in ['system','contents']:run(['docker','cp',str(repo/'DB/seed/assets'/folder),name+':/tmp/api-check-images/'+folder])
 resources.append('images')
 run(['docker','run','-d','--name',images_container,'-p','127.0.0.1:3302:80','--mount',f'type=volume,source={volume},target=/usr/share/nginx/html,readonly','--mount',f'type=bind,source={repo}/DB/docker/images.conf,target=/etc/nginx/conf.d/default.conf,readonly','nginx:alpine'])
 for _ in range(60):
  try:
   urllib.request.urlopen(base+'/api/profile-options',timeout=5).close();return
  except (urllib.error.URLError,TimeoutError,OSError):time.sleep(1)
 raise RuntimeError('Test app did not start')
def cleanup():
 for resource in reversed(resources):
  args={'app':['docker','rm','-f',name],'images':['docker','rm','-f',images_container],'volume':['docker','volume','rm',volume],'db':['docker','exec',pg,'dropdb','-U','postgres',db]}[resource]
  result=subprocess.run(args,capture_output=True,text=True)
  if result.returncode: print('Cleanup failed:',resource,result.stderr)
try:
 setup()
 def req(path='',method='GET',data=None,expected=200,headers=None):
  h={'Content-Type':'application/json','X-Vtuber-Request':'1'};h.update(headers or {})
  r=urllib.request.Request(base+'/api/profiles'+path,data=json.dumps(data).encode() if data is not None else None,headers=h,method=method)
  try:
   with urllib.request.urlopen(r,timeout=90) as response: code=response.status;raw=response.read()
  except urllib.error.HTTPError as e:code=e.code;raw=e.read()
  try:out=json.loads(raw)
  except:out=raw[:500].decode()
  assert code==expected,(method,path,code,out)
  return out
 rows=req();assert len(rows)==6
 p=req('/mirai001');assert p['birthday']=='2026年2月7日' and p['editHistory']
 # baseline no-op should not invent history
 same=req('/mirai001','PUT',p);assert same['revision']==p['revision']
 assert len(req('/mirai001')['editHistory'])==len(p['editHistory'])
 files=list((repo/'DB/seed/assets').rglob('*.png'))
 png='data:image/png;base64,'+base64.b64encode(files[0].read_bytes()).decode()
 p=req(method='POST',data={'name':'API検証','birthdayType':'date','birthdayDate':'2026-02-07','images':[{'dataUrl':png,'displayOrder':1},{'dataUrl':png,'displayOrder':2}],'snsLinks':[{'icon':'youtube','label':'動画','url':'https://example.com/video'}]},expected=201)
 id=p['id'];assert len(p['images'])==2 and p['birthday']=='2026年2月7日'
 p=req('/'+id);assert len(p['editHistory'])==1
 for im in p['images']:
  with urllib.request.urlopen(im['url']) as r:
   assert r.status==200 and r.headers['Content-Type']=='image/webp' and r.read(4)==b'RIFF'
 file_count=run(['docker','exec',name,'sh','-c','find /tmp/api-check-images -type f | wc -l']).strip()
 
 old=p['images'][0]['imageId'];images=[dict(i,displayOrder=2-j) for j,i in enumerate(p['images'])]
 p=req('/'+id,'PUT',{'revision':p['revision'],'images':images,'name':'並べ替え済み','birthdayType':'free_text','birthdayText':'星がきれいな日'})
 assert p['images'][1]['imageId']==old and p['imageUrl']==p['images'][0]['url'] and p['birthday']=='星がきれいな日'
 q=req('/'+id);assert len(q['editHistory'])==2
 req('/'+id,'PUT',dict(revision=p['revision'],images=[{'dataUrl':png,'displayOrder':1},{'dataUrl':'data:image/png;base64,YQ==','displayOrder':2}]),400)
 req('/'+id,'PUT',dict(revision=p['revision'],images=[{'dataUrl':png,'displayOrder':1}]*11),400)
 req('/'+id,'PUT',dict(revision=p['revision'],images=[{'imageId':1,'displayOrder':1}]),400)
 req('/'+id,'PUT',dict(revision=p['revision'],images=[dict(i,displayOrder=1) for i in p['images']]),400)
 req('/'+id,'PUT',dict(revision=p['revision'],birthdayType='date',birthdayDate='2026-02-30'),400)
 req('/'+id,'PUT',dict(revision=p['revision'],birthdayType='date',birthdayDate='0000-01-01'),400)
 q=req('/'+id);assert q['revision']==p['revision'] and len(q['editHistory'])==2
 assert run(['docker','exec',name,'sh','-c','find /tmp/api-check-images -type f | wc -l']).strip()==file_count
 
 # one concurrent edit wins; stale revision must reject second
 with concurrent.futures.ThreadPoolExecutor() as ex:
  futures=[ex.submit(req,'/'+id,'PUT',{'revision':p['revision'],'name':n}) for n in ['同時A','同時B']]
  results=[]
  for f in futures:
   try:results.append(f.result())
   except AssertionError as e:assert e.args[0][2]==409;results.append(None)
 assert sum(v is not None for v in results)==1
 p=req('/'+id)
 p=req('/'+id,'PUT',{'revision':p['revision'],'profileUrlId':'Api.Test-1_·','images':[],'snsLinks':[]})
 req('/'+id,expected=404)
 newpath='/'+urllib.parse.quote(p['id']);p=req(newpath);assert p['images']==[] and p['snsLinks']==[]
 req('/api.test-1_%C2%B7',expected=404)
 req(newpath,'PUT',{'revision':p['revision'],'name':'deny'},403,{'Origin':'https://example.com'})
 req(newpath,'PUT',{'revision':p['revision'],'name':'deny'},403,{'X-Vtuber-Request':''})
 req(newpath,'DELETE',expected=405)
 
 # Social interactions use the same fixed actor without changing profile edit history.
 endpoint=newpath
 original=req(endpoint)
 state=req(endpoint+'/likes');assert state['profile']=={'count':0,'liked':False}
 assert req(endpoint+'/likes','PUT',{'liked':False})=={'count':0,'liked':False}
 with concurrent.futures.ThreadPoolExecutor() as ex:
  same=list(ex.map(lambda _:req(endpoint+'/likes','PUT',{'liked':True}),range(4)))
 assert all(x=={'count':1,'liked':True} for x in same)
 def sql(statement):
  return run(['docker','exec','-i',pg,'psql','-X','-v','ON_ERROR_STOP=1','-U','postgres','-d',db,'-At'],input=statement).strip()
 like_record=sql("SELECT likes_sequence_id || ':' || likes_datetime FROM likes WHERE likes_target_profile=(SELECT vtuber_profiles_sequence_id FROM vtuber_profiles WHERE vtuber_profiles_id='Api.Test-1_·');")
 req(endpoint+'/likes','PUT',{'liked':True})
 assert sql("SELECT likes_sequence_id || ':' || likes_datetime FROM likes WHERE likes_target_profile=(SELECT vtuber_profiles_sequence_id FROM vtuber_profiles WHERE vtuber_profiles_id='Api.Test-1_·');")==like_record
 assert req(endpoint+'/likes','PUT',{'liked':False})=={'count':0,'liked':False}
 assert req(endpoint+'/likes','PUT',{'liked':True})=={'count':1,'liked':True}
 assert sql("SELECT count(*) FROM likes WHERE likes_target_profile=(SELECT vtuber_profiles_sequence_id FROM vtuber_profiles WHERE vtuber_profiles_id='Api.Test-1_·');")=='1'
 edit_id=original['editHistory'][0]['id']
 assert req(endpoint+'/likes','PUT',{'liked':True,'editId':edit_id})=={'count':1,'liked':True}
 assert req(endpoint+'/likes','PUT',{'liked':True,'editId':edit_id})=={'count':1,'liked':True}
 assert req(endpoint+'/likes','PUT',{'liked':False,'editId':edit_id})=={'count':0,'liked':False}
 other_edit=req('/mirai001')['editHistory'][0]['id']
 req(endpoint+'/likes','PUT',{'liked':True,'editId':other_edit},404)
 req(endpoint+'/likes','PUT',{'liked':'true'},400)
 req(endpoint+'/likes','PUT',{'liked':True,'editId':[int(edit_id)]},400)
 req(endpoint+'/likes','PUT',{'liked':True,'editId':-1},400)
 assert any(e['id']==edit_id and e['count']==0 and not e['liked'] for e in req(endpoint+'/likes')['edits'])
 with urllib.request.urlopen(base+'/api/profile-options') as response: assert original['id'] in json.load(response)['likedProfileIds']
 message="保存検証 <script>alert('x')</script>\n日本語の本文"
 posted=req(endpoint+'/comments','POST',{'message':message,'userName':'偽名','user_id':1},201)
 assert posted['message']==message and posted['userName']!='偽名'
 assert req(endpoint+'/comments')['comments'][0]['id']==posted['id']
 for invalid in ['', '   ', None, {}, 'a\0b']:
  req(endpoint+'/comments','POST',{'message':invalid},400)
 assert len(req(endpoint+'/comments')['comments'])==1
 assert sql(f"SELECT user_id=(SELECT users_sequence_id FROM users WHERE user_id='u0000019') FROM bbs_res WHERE bbs_res_sequence_id={int(posted['id'])};")=='t'
 with urllib.request.urlopen(base+'/api/my-comments') as response:
  assert any(c['id']==posted['id'] and c['profileId']==original['id'] for c in json.load(response)['comments'])
 sql("UPDATE users SET user_name_hidden_flag=TRUE WHERE user_id='u0000019';")
 assert req(endpoint+'/comments')['comments'][0]['userName']=='匿名'
 sql("UPDATE users SET user_name_hidden_flag=FALSE,soft_delete_flag=TRUE WHERE user_id='u0000019';")
 assert req(endpoint+'/comments')['comments'][0]['userName']=='匿名'
 req(endpoint+'/comments','POST',{'message':'拒否'},403)
 req(endpoint+'/likes','PUT',{'liked':True},403)
 sql("UPDATE users SET soft_delete_flag=FALSE WHERE user_id='u0000019';")
 sql("INSERT INTO bbs_res(vtuber_profiles_id,user_id,res_text,res_datetime) SELECT p.vtuber_profiles_sequence_id,u.users_sequence_id,'ページ確認 ' || n,CURRENT_TIMESTAMP FROM vtuber_profiles p CROSS JOIN users u CROSS JOIN generate_series(1,55) n WHERE p.vtuber_profiles_id='Api.Test-1_·' AND u.user_id='u0000019';")
 first=req(endpoint+'/comments');second=req(endpoint+'/comments?before='+first['nextCursor'])
 assert len(first['comments'])==50 and len(second['comments'])==6 and second['nextCursor'] is None
 assert len({c['id'] for c in first['comments']+second['comments']})==56
 req(endpoint+'/comments?before=0',expected=400)
 req(endpoint+'/comments?before=1&before=2',expected=400)
 sql(f"UPDATE bbs_res SET soft_delete_flag=TRUE WHERE bbs_res_sequence_id={int(posted['id'])};")
 assert posted['id'] not in {c['id'] for c in req(endpoint+'/comments?before='+first['nextCursor'])['comments']}
 # Both user actions leave profile revision and its edit history unchanged.
 current=req(endpoint);assert current['revision']==original['revision'] and len(current['editHistory'])==len(original['editHistory'])
 for resource,method,body in [('/likes','PUT',{'liked':True}),('/comments','POST',{'message':'禁止'})]:
  req(endpoint+resource,method,body,403,{'Origin':'http://example.com'})
  req(endpoint+resource,method,body,403,{'X-Vtuber-Request':''})
 sql(f"UPDATE page_author SET soft_delete_flag=TRUE WHERE page_author_sequence_id={int(edit_id)};")
 req(endpoint+'/likes','PUT',{'liked':True,'editId':edit_id},404)
 assert not any(e['id']==edit_id for e in req(endpoint+'/likes')['edits'])
 sql(f"UPDATE page_author SET soft_delete_flag=FALSE WHERE page_author_sequence_id={int(edit_id)};")
 sql("UPDATE vtuber_profiles SET soft_delete_flag=TRUE WHERE vtuber_profiles_id='Api.Test-1_·';")
 req(endpoint+'/comments',expected=404);req(endpoint+'/likes',expected=404)
 req(endpoint+'/comments','POST',{'message':'禁止'},404);req(endpoint+'/likes','PUT',{'liked':True},404)
 with urllib.request.urlopen(base+'/api/my-comments') as response: assert not any(c['profileId']==original['id'] for c in json.load(response)['comments'])
 sql("UPDATE vtuber_profiles SET soft_delete_flag=FALSE WHERE vtuber_profiles_id='Api.Test-1_·';")
 print('PASS: likes idempotence/concurrency/removal, edit targets, comments/author/privacy/pagination, deletion and write restrictions')
 print('PASS: DB reads, no-op, creation, birthday modes, 2 images/reorder/removal, history, rollback, limits, foreign images, concurrency, ID rename/case, local write restrictions')
 # Reporting and deletion requests use existing tables; they never delete the profile.
 before_request=req(endpoint)
 for kind in ['reports','delete-requests']:
  resource=endpoint+'/'+kind
  reasons=req(resource)['reasons'];assert reasons and all(r['label'] for r in reasons)
  payload={'reasonId':reasons[0]['id'],'detail':'  補足説明  ','user_id':1,'status':'approved','reviewed_by':1}
  req(resource,'POST',{**payload,'detail':'　 \n'},400)
  req(resource,'POST',{**payload,'reasonId':2147483647},400)
  req(resource,'POST',{**payload,'editId':{}},400)
  req(resource,'POST',payload,403,{'Origin':'http://example.com'})
  req(resource,'POST',payload,403,{'X-Vtuber-Request':''})
  table='report_reason' if kind=='reports' else 'delete_request_reason'
  sql(f"UPDATE {table} SET soft_delete_flag=TRUE WHERE {table}_sequence_id={int(reasons[0]['id'])};")
  req(resource,'POST',payload,400)
  assert reasons[0]['id'] not in {r['id'] for r in req(resource)['reasons']}
  sql(f"UPDATE {table} SET soft_delete_flag=FALSE WHERE {table}_sequence_id={int(reasons[0]['id'])};")
  result=req(resource,'POST',payload,201)
  if kind=='reports':
   assert sql(f"SELECT report_detail || ':' || u.user_id FROM profile_report r JOIN users u ON u.users_sequence_id=r.user_id WHERE profile_report_sequence_id={int(result['id'])};").strip()=='補足説明:u0000019'
  else:
   assert result['status']=='pending'
   request_id=int(result['id'])
   assert sql(f"SELECT request_detail || ':' || u.user_id || ':' || status FROM profile_delete_requests r JOIN users u ON u.users_sequence_id=r.user_id WHERE profile_delete_requests_sequence_id={request_id} AND reviewed_by IS NULL AND reviewed_at IS NULL;").strip()=='補足説明:u0000019:pending'
   req(resource,'POST',payload,409)
   sql(f"UPDATE profile_delete_requests SET soft_delete_flag=TRUE WHERE profile_delete_requests_sequence_id={request_id};")
   req(resource,'POST',payload,409)
   sql(f"UPDATE profile_delete_requests SET status='rejected',reviewed_by=user_id,reviewed_at=CURRENT_TIMESTAMP WHERE profile_delete_requests_sequence_id={request_id};")
   with concurrent.futures.ThreadPoolExecutor() as ex:
    def send_request(_):
     try:
      req(resource,'POST',payload,201);return 201
     except AssertionError as error:
      assert '409' in str(error);return 409
    assert sorted(ex.map(send_request,range(2)))==[201,409]
  sql("UPDATE vtuber_profiles SET soft_delete_flag=TRUE WHERE vtuber_profiles_id='Api.Test-1_·';")
  req(resource,'POST',payload,404)
  sql("UPDATE vtuber_profiles SET soft_delete_flag=FALSE WHERE vtuber_profiles_id='Api.Test-1_·';")
 # Soft-delete test fixtures change revision; reporting itself must not add edit history.
 assert len(req(endpoint)['editHistory'])==len(before_request['editHistory'])
 print('PASS: reports/deletion requests, reasons, required detail, actor/status spoofing, pending uniqueness/concurrency, write restrictions')
 # Edit-history reports have their own records and atomic active counters.
 edit=int(edit_id);reason=req(endpoint+'/reports')['reasons'][0]['id']
 report_body={'reasonId':reason,'detail':'編集履歴への通報','editId':edit_id,'user_id':1}
 count=lambda:int(sql(f"SELECT report_count FROM page_author WHERE page_author_sequence_id={edit};"))
 old_count=count();old_profile_reports=sql('SELECT count(*) FROM profile_report;')
 revision=req(endpoint)['revision']
 report=req(endpoint+'/reports','POST',report_body,201);rid=int(report['id'])
 assert count()==old_count+1
 assert sql(f"SELECT u.user_id || ':' || r.report_detail FROM page_author_reports r JOIN users u ON u.users_sequence_id=r.user_id WHERE page_author_reports_sequence_id={rid};")=='u0000019:編集履歴への通報'
 assert sql('SELECT count(*) FROM profile_report;')==old_profile_reports
 assert req(endpoint)['revision']==revision
 req('/mirai001/reports','POST',report_body,404)
 req(endpoint+'/reports','POST',{**report_body,'editId':2147483647},404)
 req(endpoint+'/reports','POST',{**report_body,'editId':0},400)
 req(endpoint+'/delete-requests','POST',report_body,400)
 sql(f"UPDATE page_author SET soft_delete_flag=TRUE WHERE page_author_sequence_id={edit};")
 req(endpoint+'/reports','POST',report_body,404)
 sql(f"UPDATE page_author SET soft_delete_flag=FALSE WHERE page_author_sequence_id={edit};")
 assert count()==old_count+1
 sql(f"UPDATE page_author_reports SET soft_delete_flag=TRUE WHERE page_author_reports_sequence_id={rid};")
 assert count()==old_count
 sql(f"UPDATE page_author_reports SET soft_delete_flag=FALSE WHERE page_author_reports_sequence_id={rid};")
 assert count()==old_count+1
 sql(f"BEGIN; DELETE FROM page_author_reports WHERE page_author_reports_sequence_id={rid}; ROLLBACK;")
 assert count()==old_count+1
 sql(f"DELETE FROM page_author_reports WHERE page_author_reports_sequence_id={rid};")
 assert count()==old_count
 with concurrent.futures.ThreadPoolExecutor() as ex:
  list(ex.map(lambda _:req(endpoint+'/reports','POST',report_body,201),range(4)))
 assert count()==old_count+4
 assert int(sql(f"SELECT count(*) FROM page_author_reports WHERE page_author_id={edit} AND NOT soft_delete_flag;"))==4
 print('PASS: edit report target isolation, actor, active counts, soft deletion/restoration, rollback and concurrent writes')
 # Personal like totals: only the owner of the edited profile qualifies as its VTuber.
 def like_summary(expected=200,headers=None):
  request=urllib.request.Request(base+'/api/my-like-summary',headers=headers if headers is not None else {'X-Vtuber-Request':'1'})
  try:
   with urllib.request.urlopen(request) as response:code=response.status;data=json.load(response)
  except urllib.error.HTTPError as error:code=error.code;data=json.load(error)
  assert code==expected,(code,data)
  return data
 like_summary(403,{})
 like_summary(403,{'X-Vtuber-Request':'1','Origin':'http://example.com'})
 baseline=like_summary()
 actor_id=int(sql("SELECT users_sequence_id FROM users WHERE user_id='u0000019';"))
 others=[int(v) for v in sql(f"SELECT users_sequence_id FROM users WHERE users_sequence_id<>{actor_id} AND NOT soft_delete_flag ORDER BY users_sequence_id LIMIT 2;").splitlines()]
 owner,other=others
 owned=req(method='POST',data={'name':'本人いいね集計テスト'},expected=201)
 owned=req('/'+owned['id'],'PUT',{'revision':owned['revision'],'name':'本人いいね集計テスト更新'})
 foreign=req(method='POST',data={'name':'別のVTuber集計テスト'},expected=201)
 own_pid=int(sql(f"SELECT vtuber_profiles_sequence_id FROM vtuber_profiles WHERE vtuber_profiles_id='{owned['id']}';"))
 own_edits=[int(h['id']) for h in req('/'+owned['id'])['editHistory']]
 sql(f"UPDATE vtuber_profiles SET user_id={owner} WHERE vtuber_profiles_sequence_id={own_pid}; UPDATE vtuber_profiles SET user_id={other} WHERE vtuber_profiles_id='{foreign['id']}';")
 for target in own_edits:
  sql(f"INSERT INTO likes(likes_do_user,likes_target_edit,likes_type,likes_datetime) VALUES ({owner},{target},'edit',CURRENT_TIMESTAMP),({other},{target},'edit',CURRENT_TIMESTAMP),({actor_id},{target},'edit',CURRENT_TIMESTAMP);")
 req('/'+owned['id']+'/likes','PUT',{'liked':True})
 current=like_summary()
 assert current['totalReceived']==baseline['totalReceived']+4,current
 assert current['ownerReceived']==baseline['ownerReceived']+2,current
 assert current['sentEdits']==baseline['sentEdits']+2,current
 assert current['ownerProfileIds'].count(owned['id'])==1 and foreign['id'] not in current['ownerProfileIds']
 assert owned['id'] in current['likedProfileIds']
 # Revocation and restoration are reflected without changing stored aggregates.
 sql(f"UPDATE likes SET soft_delete_flag=TRUE WHERE likes_do_user={owner} AND likes_target_edit={own_edits[0]};")
 assert like_summary()['ownerReceived']==baseline['ownerReceived']+1
 sql(f"UPDATE likes SET soft_delete_flag=FALSE WHERE likes_do_user={owner} AND likes_target_edit={own_edits[0]};")
 assert like_summary()==current
 sql(f"UPDATE page_author SET soft_delete_flag=TRUE WHERE page_author_sequence_id={own_edits[0]};")
 assert like_summary()['totalReceived']==baseline['totalReceived']+2
 assert like_summary()['sentEdits']==baseline['sentEdits']+1
 sql(f"UPDATE page_author SET soft_delete_flag=FALSE WHERE page_author_sequence_id={own_edits[0]};")
 sql(f"UPDATE vtuber_profiles SET user_id=NULL WHERE vtuber_profiles_sequence_id={own_pid};")
 assert like_summary()['ownerReceived']==baseline['ownerReceived']
 assert like_summary()['totalReceived']==current['totalReceived']
 sql(f"UPDATE vtuber_profiles SET user_id={owner},soft_delete_flag=TRUE WHERE vtuber_profiles_sequence_id={own_pid};")
 assert like_summary()==baseline
 sql(f"UPDATE vtuber_profiles SET soft_delete_flag=FALSE WHERE vtuber_profiles_sequence_id={own_pid};")
 assert like_summary()==current
 print('PASS: personal like counts, target owner versus other VTuber, self-like exclusion, distinct owner list, revocation/restoration and deleted targets')
 # Recent edits survive reload, use only this actor and retain latest-first order.
 def recent_edits(expected=200,headers=None):
  request=urllib.request.Request(base+'/api/my-recent-edits',headers=headers if headers is not None else {'X-Vtuber-Request':'1'})
  try:
   with urllib.request.urlopen(request) as response:code=response.status;data=json.load(response)
  except urllib.error.HTTPError as error:code=error.code;data=json.load(error)
  assert code==expected,(code,data)
  return data.get('profileIds')
 recent_edits(403,{})
 recent_edits(403,{'X-Vtuber-Request':'1','Origin':'http://example.com'})
 fixtures=[req(method='POST',data={'name':f'最近の編集テスト{i}'},expected=201) for i in range(12)]
 ids=[p['id'] for p in fixtures]
 quoted=','.join("'"+id+"'" for id in ids)
 sql(f"UPDATE page_author SET fix_datetime='2090-01-01' WHERE vtuber_profiles_id IN (SELECT vtuber_profiles_sequence_id FROM vtuber_profiles WHERE vtuber_profiles_id IN ({quoted}));")
 assert recent_edits()==list(reversed(ids))[:10]
 first=req('/'+ids[0])
 req('/'+ids[0],'PUT',{'revision':first['revision'],'name':'最近の編集テスト更新'})
 history=sql(f"SELECT max(page_author_sequence_id) FROM page_author WHERE vtuber_profiles_id=(SELECT vtuber_profiles_sequence_id FROM vtuber_profiles WHERE vtuber_profiles_id='{ids[0]}');")
 sql(f"UPDATE page_author SET fix_datetime='2090-01-02' WHERE page_author_sequence_id={int(history)};")
 expected=[ids[0]]+list(reversed(ids))[:9]
 assert recent_edits()==expected
 # Unchanged saves do not produce additional history or reorder the list.
 unchanged=req('/'+ids[0]);req('/'+ids[0],'PUT',unchanged)
 assert recent_edits()==expected
 sql(f"UPDATE page_author SET soft_delete_flag=TRUE WHERE page_author_sequence_id={int(history)};")
 assert recent_edits()==list(reversed(ids))[:10]
 sql(f"UPDATE page_author SET soft_delete_flag=FALSE WHERE page_author_sequence_id={int(history)};")
 sql(f"UPDATE vtuber_profiles SET soft_delete_flag=TRUE WHERE vtuber_profiles_id='{ids[0]}';")
 assert recent_edits()==list(reversed(ids))[:10]
 sql(f"UPDATE vtuber_profiles SET soft_delete_flag=FALSE WHERE vtuber_profiles_id='{ids[0]}';")
 sql(f"UPDATE page_author SET user_id={other} WHERE page_author_sequence_id={int(history)};")
 assert recent_edits()==list(reversed(ids))[:10]
 sql(f"UPDATE page_author SET user_id={actor_id} WHERE page_author_sequence_id={int(history)};")
 renamed=req('/'+ids[0]);req('/'+ids[0],'PUT',{'revision':renamed['revision'],'profileUrlId':'Recent.Edits-Test'})
 assert recent_edits()==['Recent.Edits-Test']+expected[1:]
 print('PASS: recent edits actor isolation, latest 10, duplicate profiles, timestamp ties, unchanged save, deleted history/profile, current public ID')
 # Theme preferences use the master IDs, independently of name/privacy settings.
 def theme_req(method='GET',data=None,expected=200,headers=None):
  request=urllib.request.Request(base+'/api/my-theme',method=method,data=json.dumps(data).encode() if method=='PUT' else None,headers=headers if headers is not None else {'Content-Type':'application/json','X-Vtuber-Request':'1'})
  try:
   with urllib.request.urlopen(request) as response:code=response.status;result=json.load(response)
  except urllib.error.HTTPError as error:code=error.code;result=json.load(error)
  assert code==expected,(code,result)
  return result
 theme_req(expected=403,headers={})
 initial=theme_req();assert len(initial['options'])==4
 other_users=sql(f"SELECT row_to_json(u) FROM users u WHERE users_sequence_id<>{actor_id} ORDER BY users_sequence_id;")
 actor_fields=sql(f"SELECT user_name,user_name_hidden_flag,register_date,user_role_physical_name,language FROM users WHERE users_sequence_id={actor_id};")
 for value in [None,{}, {'themeId':0},{'themeId':99999999},{'themeId':True},{'themeId':[]}]:theme_req('PUT',value,400)
 assert theme_req()==initial
 for option in initial['options']:
  assert theme_req('PUT',{'themeId':option['id'],'userId':other})['themeId']==option['id']
  before=sql(f"SELECT update_datetime FROM users WHERE users_sequence_id={actor_id};")
  theme_req('PUT',{'themeId':option['id']})
  assert sql(f"SELECT update_datetime FROM users WHERE users_sequence_id={actor_id};")==before
 target=int(initial['options'][0]['id'])
 sql(f"UPDATE theme SET soft_delete_flag=TRUE WHERE theme_sequence_id={target};")
 theme_req('PUT',{'themeId':target},400)
 assert str(target) not in [t['id'] for t in theme_req()['options']]
 sql(f"UPDATE theme SET soft_delete_flag=FALSE WHERE theme_sequence_id={target};")
 assert sql(f"SELECT row_to_json(u) FROM users u WHERE users_sequence_id<>{actor_id} ORDER BY users_sequence_id;")==other_users
 assert sql(f"SELECT user_name,user_name_hidden_flag,register_date,user_role_physical_name,language FROM users WHERE users_sequence_id={actor_id};")==actor_fields
 theme_req('PUT',{'themeId':initial['themeId']})
 print('PASS: theme master choices, validation, soft deletion, fixed actor, unchanged name/privacy and idempotent save')
 # Contact submissions are stored locally and never accept administrative fields.
 def contact_req(data,expected=201,headers=None,method='POST'):
  request=urllib.request.Request(base+'/api/contact',method=method,data=json.dumps(data).encode() if method=='POST' else None,headers=headers if headers is not None else {'Content-Type':'application/json','X-Vtuber-Request':'1'})
  try:
   with urllib.request.urlopen(request) as response:code=response.status;raw=response.read()
  except urllib.error.HTTPError as error:code=error.code;raw=error.read()
  assert code==expected,(code,raw)
  return json.loads(raw) if raw else None
 body={'email':' test@example.com ','subject':' 件名テスト ','message':' 本文テスト\n2行目 ','priority_physical_name':1,'response_status_physical_name':1}
 count_before=sql('SELECT count(*) FROM contact;')
 contact_req(None,405,method='GET')
 contact_req(body,403,headers={'Content-Type':'application/json'})
 contact_req(body,403,headers={'Content-Type':'application/json','X-Vtuber-Request':'1','Origin':'http://example.com'})
 for invalid in [None,{},dict(body,email='bad'),dict(body,email='a@example.com,b@example.com'),dict(body,email='a'*256+'@b'),dict(body,subject='x'*256),dict(body,message='  '),dict(body,message='a\0b')]:contact_req(invalid,400)
 assert sql('SELECT count(*) FROM contact;')==count_before
 saved=contact_req(body);cid=int(saved['id'])
 assert json.loads(sql(f"SELECT json_build_array(mail_address,subject,contact_detail,priority_physical_name,response_status_physical_name,soft_delete_flag) FROM contact WHERE contact_sequence_id={cid};"))==['test@example.com','件名テスト','本文テスト\n2行目',None,None,False]
 contact_req(dict(body,subject='😀'*255))
 print('PASS: contact persistence, required fields, lengths, invalid email, administrative fields ignored and local request guards')
 # Optional browser test command supplied by the developer, using localhost:3301.
 if os.environ.get('PROFILE_UI_CHECK'):
  import shlex
  subprocess.run(shlex.split(os.environ['PROFILE_UI_CHECK']),check=True)
finally:
 cleanup()
