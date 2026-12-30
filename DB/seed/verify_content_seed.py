#!/usr/bin/env python3
"""SQLのINSERT部分をSQLiteで検証。PostgreSQLの構文・トリガー検証の代用ではない。"""
from pathlib import Path
import argparse, collections, datetime, json, re, sqlite3
from build_content_seed import build, extract


def verify(repo, sql_path):
    generated, report, expected, defs = build(repo)
    sql = sql_path.read_text()
    assert sql == generated, 'SQLを再生成してください'
    content = set(report['output_counts'])
    pk = {t: next(c for c, d in fs.items() if d['pk']) for t, fs in defs.items()}
    con = sqlite3.connect(':memory:')
    con.execute('PRAGMA foreign_keys=ON')
    # ID開始位置をテーブルごとにずらし、Excelの見本IDへの依存を検出する。
    for n, (t, fields) in enumerate(defs.items(), 1):
        cols = []
        for c, d in fields.items():
            if d['pk']:
                col = c + ' INTEGER PRIMARY KEY' + (' AUTOINCREMENT' if d['type'] == 'serial' else '')
            else:
                col = c + (' INTEGER' if d['type'] in ('integer', 'bigint', 'boolean') else ' TEXT')
                if d['required']:
                    col += ' NOT NULL'
                if d['unique'] and d['unique'] != '△':
                    col += ' UNIQUE'
                if d['default'] is not None:
                    v = d['default']
                    if v in ('CURRENT_TIMESTAMP', 'CURRENT_USER'):
                        col += " DEFAULT 'verification'"
                    elif isinstance(v, (int, bool)):
                        col += ' DEFAULT ' + str(int(v))
                    else:
                        col += " DEFAULT 'verification'"
            if d['fk']:
                target, field = d['fk'].split('.')
                col += f' REFERENCES {target}({field})'
            cols.append(col)
        con.execute('CREATE TABLE ' + t + '(' + ','.join(cols) + ')')
        if fields[pk[t]]['type'] == 'serial':
            con.execute('INSERT INTO sqlite_sequence VALUES (?,?)', (t, n * 1000))
    # 既存DDLの複合UNIQUEと部分UNIQUEもSQLiteで有効にする。
    ddl = (repo / 'DB/DDL/V004__init_content_tables.sql').read_text()
    for t, block in re.findall(r'CREATE TABLE (\w+) \((.*?)\n\);', ddl, re.S):
        for name, cols in re.findall(r'CONSTRAINT (\w+) UNIQUE \(([^)]+)\)', block):
            con.execute(f'CREATE UNIQUE INDEX {name} ON {t} ({cols})')
    indexes = (repo / 'DB/DDL/V005__init_indexes.sql').read_text()
    for statement in re.findall(r'CREATE UNIQUE INDEX\b.*?;', indexes, re.S):
        con.execute(statement)
    mappings = {}
    master_rows = {t: rows for t, rows in expected.items() if t not in content and t not in ('screen_word', 'images_system')}
    for i, row in enumerate(expected['sns_support'], 1):
        con.execute('INSERT INTO images_system (images_system_sequence_id,gcs_bucket,gcs_object_name) VALUES (?,?,?)',
                    (90000 + i, 'verification', f'icon-{i}'))
    for t, rows in master_rows.items():
        for i, row in enumerate(rows, 1):
            fields = [c for c in row if c != pk[t]]
            vals = [90000 + i if t == 'sns_support' and c == 'image_id' else row[c] for c in fields]
            cur = con.execute('INSERT INTO ' + t + '(' + ','.join(fields) + ') VALUES (' + ','.join('?' for _ in fields) + ')', vals)
            mappings[t, row[pk[t]]] = cur.lastrowid
    con.execute('CREATE TABLE seed_id_map (table_name TEXT,sample_id INTEGER,actual_id INTEGER NOT NULL,PRIMARY KEY(table_name,sample_id))')
    for statement in re.findall(r'INSERT INTO pg_temp.seed_id_map VALUES .*?;', sql):
        con.execute(statement.replace('pg_temp.', ''))
    def resolve(t, number):
        result = con.execute('SELECT actual_id FROM seed_id_map WHERE table_name=? AND sample_id=?', (t, number)).fetchone()
        assert result is not None, (t, number)
        return result[0]
    con.create_function('seed_id', 2, resolve)
    pattern = r'WITH inserted AS \(\n    (INSERT INTO (\w+) \(.*?\)\n    VALUES \(.*?\))\n    RETURNING (\w+)\n\)\nINSERT INTO pg_temp.seed_id_map SELECT \'(\w+)\', (\d+), (\w+) FROM inserted;'
    inserted = collections.Counter()
    for statement, t, returned, map_table, source_id, map_field in re.findall(pattern, sql, re.S):
        assert t == map_table and returned == map_field == pk[t]
        adapted = statement.replace('pg_temp.seed_id', 'seed_id').replace('::text', '').replace('jsonb_build_array', 'json_array').replace('jsonb_build_object', 'json_object').replace(":'contents_bucket'", "'verification-contents'")
        cur = con.execute(adapted)
        actual = cur.lastrowid
        con.execute('INSERT INTO seed_id_map VALUES (?,?,?)', (t, int(source_id), actual))
        mappings[t, int(source_id)] = actual
        inserted[t] += 1
    assert dict(inserted) == {t: n for t, n in report['output_counts'].items() if n}, inserted
    assert not con.execute('PRAGMA foreign_key_check').fetchall()
    source_elements = {r['screen_element_sequence_id']: r['message_id'] for r in expected['screen_element']}
    scalar = {'profile_user_id': 'users', 'join_group': 'join_group', 'activity_status': 'activity_status'}
    arrays = {'tag_id': 'tag', 'sns_link_id': 'sns_link', 'sns_icon': 'sns_support', 'movie_link_id': 'movie_link', 'image_id': 'images_contents'}
    def rewrite(value):
        if isinstance(value, list):
            return [rewrite(v) for v in value]
        if isinstance(value, dict):
            return {k: mappings[arrays[k], v] if k in arrays and v is not None else v for k, v in value.items()}
        return value
    for t in content:
        for row in expected[t]:
            fields = list(row)
            actual = con.execute('SELECT ' + ','.join(fields) + ' FROM ' + t + ' WHERE ' + pk[t] + '=?', (mappings[t, row[pk[t]]],)).fetchone()
            for c, got in zip(fields, actual):
                wanted = row[c]
                if c == pk[t]:
                    wanted = mappings[t, wanted]
                elif defs[t][c]['fk'] and wanted is not None:
                    wanted = mappings[defs[t][c]['fk'].split('.')[0], wanted]
                elif t == 'images_contents' and c == 'gcs_bucket':
                    wanted = 'verification-contents'
                elif t == 'page_author_details' and c in ('fix_before', 'fix_after') and wanted is not None:
                    element = source_elements[row['fix_item']]
                    if element in scalar:
                        wanted = str(mappings[scalar[element], int(wanted)])
                    elif element in ('tag', 'sns_links', 'movie_links', 'profile_images'):
                        wanted, got = rewrite(json.loads(wanted)), json.loads(got)
                elif isinstance(wanted, datetime.datetime):
                    wanted = (wanted.date() if defs[t][c]['type'] == 'date' else wanted).isoformat()
                assert wanted == got, (t, c, wanted, got)
    # 新しい画像が履歴のJSONにも正しい実ID・順序で記録されていること。
    image_item = mappings['screen_element', next(k for k, v in source_elements.items() if v == 'profile_images')]
    for profile_id, snapshot in con.execute('SELECT p.vtuber_profiles_id,d.fix_after FROM page_author p JOIN page_author_details d ON d.page_author_id=p.page_author_sequence_id WHERE d.fix_item=?', (image_item,)):
        assert json.loads(snapshot) == [dict(image_id=i, display_order=o) for i, o in con.execute('SELECT image_id,display_order FROM profile_images WHERE vtuber_profiles_id=? ORDER BY display_order', (profile_id,))]
    assert "SET LOCAL TIME ZONE 'Asia/Tokyo'" in sql
    assert 'setval(\'users_id_seq\', GREATEST' in sql
    print(f'PASS: {sum(inserted.values())}行。全値・FK・複合一意制約・履歴内ID・画像と履歴の一致を、テーブルごとに採番をずらしたSQLiteモデルで確認。')
    print('PostgreSQL固有の構文・トリガー・ロールバック・採番継続は未検証。')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--sql', type=Path)
    args = parser.parse_args()
    verify(args.repo, args.sql or args.repo / 'DB/seed/content_samples.sql')
