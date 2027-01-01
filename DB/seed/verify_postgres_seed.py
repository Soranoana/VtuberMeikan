#!/usr/bin/env python3
"""PostgreSQL 15の隔離コンテナでseedを検証する。Docker起動済み・openpyxlが必要。
公開ポート・既存ボリュームは使わず、終了時にこの処理が作ったコンテナのみ削除する。
"""
from pathlib import Path
import argparse,datetime,importlib.util,json,os,subprocess,time,uuid
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--repo',type=Path,default=Path(__file__).resolve().parents[2])
parser.add_argument('--report',type=Path)
args=parser.parse_args()
repo=args.repo.resolve()
name='vtuber-seed-check-'+uuid.uuid4().hex[:10]
env=dict(os.environ,PYTHONDONTWRITEBYTECODE='1')
def docker(*args,check=True):
 r=subprocess.run(['docker',*args],text=True,capture_output=True,timeout=60,env=env)
 if check and r.returncode: raise RuntimeError(r.stderr[-4000:])
 return r

def psql(db,sql=None,file=None,variables=(),check=True):
 args=['exec',name,'psql','-X','-q','-U','postgres','-d',db,'-v','ON_ERROR_STOP=1','-At']
 for k,v in variables:args+=['-v',k+'='+v]
 args+=['-f',file] if file else ['-c',sql]
 return docker(*args,check=check)

spec=importlib.util.spec_from_file_location('builder',repo/'DB/seed/build_content_seed.py')
b=importlib.util.module_from_spec(spec);spec.loader.exec_module(b)
_,report,expected,defs=b.build(repo)
pk={t:next(c for c,d in fs.items() if d['pk']) for t,fs in defs.items()}
content=list(report['output_counts'])
created=False;results=[]
def check_data(db):
 query="SET TIME ZONE 'Asia/Tokyo'; SELECT jsonb_build_object("+','.join(b.quote(t)+",(SELECT coalesce(jsonb_agg(to_jsonb(x) ORDER BY "+pk[t]+"),'[]'::jsonb) FROM "+t+" x)" for t in defs)+');'
 data=json.loads(psql(db,sql=query).stdout)
 mapping={}
 for t,rows in expected.items():
  if t in content:
   assert len(data[t])==len(rows),(t,len(data[t]),len(rows))
   for row,actual in zip(rows,data[t]):mapping[t,row[pk[t]]]=actual[pk[t]]
  elif t not in ('screen_word','images_system'):
   field=next(c for c,d in defs[t].items() if d['unique'] and d['unique']!='△' and not d['pk'])
   lookup={r[field]:r[pk[t]] for r in data[t]}
   for row in rows:mapping[t,row[pk[t]]]=lookup[row[field]]
 elements={r['screen_element_sequence_id']:r['message_id'] for r in expected['screen_element']}
 scalar={'profile_user_id':'users','join_group':'join_group','activity_status':'activity_status'}
 arrays={'tag_id':'tag','sns_link_id':'sns_link','sns_icon':'sns_support','movie_link_id':'movie_link','image_id':'images_contents'}
 def rewrite(value):
  if isinstance(value,list):return [rewrite(v) for v in value]
  if isinstance(value,dict):return {k:mapping[arrays[k],v] if k in arrays and v is not None else v for k,v in value.items()}
  return value
 for t in content:
  for row,actual in zip(expected[t],data[t]):
   for c,wanted in row.items():
    got=actual[c]
    if c==pk[t]:wanted=mapping[t,wanted]
    elif defs[t][c]['fk'] and wanted is not None:wanted=mapping[defs[t][c]['fk'].split('.')[0],wanted]
    elif t=='images_contents' and c=='gcs_bucket':wanted='test-contents'
    elif t=='page_author_details' and c in ('fix_before','fix_after') and wanted is not None:
     element=elements[row['fix_item']]
     if element in scalar:wanted=str(mapping[scalar[element],int(wanted)])
     elif element in ('tag','sns_links','movie_links','profile_images'):wanted,got=rewrite(json.loads(wanted)),json.loads(got)
    elif defs[t][c]['type']=='timestamptz' and wanted is not None:
     wanted=datetime.datetime.fromisoformat(str(wanted))
     if wanted.tzinfo is None:wanted=wanted.replace(tzinfo=datetime.timezone(datetime.timedelta(hours=9)))
     got=datetime.datetime.fromisoformat(got)
    elif defs[t][c]['type']=='date' and wanted is not None:
     wanted=str(wanted)[:10]
    assert wanted==got,(db,t,c,wanted,got)
 assert len(data['images_system'])==12 and len(data['sns_support'])==12 and len(data['screen_word'])==158
 assert len(data['page_author_details'])==40
 assert all(r['file_size']>0 for r in data['images_contents'])
 return data

try:
 docker('run','-d','--rm','--name',name,'--network','none','--tmpfs','/var/lib/postgresql/data','-e','POSTGRES_PASSWORD=temporary-test-only','-v',str(repo/'DB')+':/fixtures:ro','postgres:15')
 created=True
 for _ in range(40):
  if docker('exec',name,'pg_isready','-h','127.0.0.1','-U','postgres',check=False).returncode==0:break
  time.sleep(.5)
 else:raise RuntimeError('PostgreSQL startup timed out')
 for shifted in (False,True):
  db='shifted' if shifted else 'normal';psql('postgres',sql='CREATE DATABASE '+db)
  for path in sorted((repo/'DB/DDL').glob('V*.sql')):
   if shifted and path.name.startswith('V007'):
    psql(db,sql="DO $$ DECLARE r record; n integer:=1000; BEGIN FOR r IN SELECT sequencename FROM pg_sequences WHERE schemaname='public' ORDER BY sequencename LOOP EXECUTE format('ALTER SEQUENCE %I RESTART WITH %s',r.sequencename,n);n:=n+1000;END LOOP;END $$;")
   psql(db,file='/fixtures/DDL/'+path.name)
  psql(db,file='/fixtures/seed/figma_sns_images.sql',variables=[('system_bucket','test-system')])
  if shifted:
   failed=psql(db,file='/fixtures/seed/content_samples.sql',variables=[('contents_bucket','x'*101)],check=False)
   assert failed.returncode!=0 and 'character varying(100)' in failed.stderr,failed.stderr
   total=psql(db,sql='SELECT '+ '+'.join('(SELECT count(*) FROM '+t+')' for t in content)).stdout.strip()
   assert total=='0',total
   results.append('途中の画像投入エラーでコンテンツ全体がロールバックされることを確認')
  psql(db,file='/fixtures/seed/content_samples.sql',variables=[('contents_bucket','test-contents')])
  before=check_data(db)
  if not shifted:
   # 一時表にFKを張れないため、実在しない画像IDを投入前チェックが拒否することを確認。
   invalid_map='CREATE TEMP TABLE sns_icon_mapping(sns_name_physical_name varchar(32) PRIMARY KEY,image_id integer NOT NULL); INSERT INTO sns_icon_mapping VALUES '+','.join('('+b.quote(r['sns_name_physical_name'])+','+str(-1 if i==0 else r['image_id'])+')' for i,r in enumerate(before['sns_support']))+';'
   bad=docker('exec',name,'psql','-X','-q','-U','postgres','-d',db,'-v','ON_ERROR_STOP=1','-c',invalid_map,'-f','/fixtures/seed/sns_support_after_images.sql',check=False)
   assert bad.returncode and '有効な画像参照が揃っていません' in bad.stderr,bad.stderr
   assert before==check_data(db)
   results.append('一時対応表の存在しない画像IDを投入前に拒否し、既存行が変わらないことを確認')
  again=psql(db,file='/fixtures/seed/content_samples.sql',variables=[('contents_bucket','test-contents')],check=False)
  assert again.returncode and '空ではありません' in again.stderr,again.stderr
  assert before==check_data(db)
  # ユーザー公開IDの次回採番、既定値関数、画像順位の制約を検証。追加行はロールバック。
  value=psql(db,sql="BEGIN; INSERT INTO users(user_name) VALUES ('verification-next-user') RETURNING user_id; ROLLBACK;").stdout.strip()
  assert value.startswith('u') and len(value)==8 and value not in {r['user_id'] for r in before['users']},value
  dup=psql(db,sql='BEGIN; INSERT INTO profile_images(vtuber_profiles_id,image_id,display_order) SELECT vtuber_profiles_id,image_id,display_order FROM profile_images LIMIT 1; ROLLBACK;',check=False)
  assert dup.returncode and 'duplicate key' in dup.stderr,dup.stderr
  invalid=psql(db,sql="BEGIN; UPDATE vtuber_profiles SET activity_status=(SELECT activity_status_sequence_id FROM activity_status WHERE target='join_group' LIMIT 1); ROLLBACK;",check=False)
  assert invalid.returncode and 'must target vtuber' in invalid.stderr,invalid.stderr
  results.append(db+': DDL'+str(len(list((repo/'DB/DDL').glob('V*.sql'))))+'本・SNS12件・文言158件・コンテンツ146行の実投入、全値/履歴ID一致、再実行拒否、次回公開ID採番、画像重複/活動対象の拒否を確認')
 print('\n'.join(results),flush=True)
 version=psql('postgres',sql='SHOW server_version').stdout.strip()
 print('PostgreSQL: '+version,flush=True)
 if args.report:args.report.write_text(json.dumps(dict(postgres=version,checks=results),ensure_ascii=False,indent=2)+'\n')
finally:
 if created:docker('rm','-f',name)
