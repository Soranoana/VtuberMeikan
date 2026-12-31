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
 
 print('PASS: DB reads, no-op, creation, birthday modes, 2 images/reorder/removal, history, rollback, limits, foreign images, concurrency, ID rename/case, local write restrictions')
 # Optional browser test command supplied by the developer, using localhost:3301.
 if os.environ.get('PROFILE_UI_CHECK'):
  import shlex
  subprocess.run(shlex.split(os.environ['PROFILE_UI_CHECK']),check=True)
finally:
 cleanup()
