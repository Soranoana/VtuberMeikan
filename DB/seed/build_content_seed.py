#!/usr/bin/env python3
"""Excelを読み取り、開発用コンテンツSQLを再生成する。Excel自体は変更しない。
依存: openpyxl。実行: python3 DB/seed/build_content_seed.py --output /tmp/content.sql
"""
from pathlib import Path
import argparse, collections, datetime, hashlib, json, re
import openpyxl


def extract(repo):
    path = repo / '.design/DB/DB設計.xlsx'
    book = openpyxl.load_workbook(path, data_only=True)
    definitions = {}
    for row in list(book.worksheets[1].values)[1:]:
        if row[3] and row[5]:
            definitions.setdefault(row[3], {})[row[5]] = dict(
                type=row[7], pk=bool(row[9]), fk=row[11] if row[10] else None,
                unique=row[14], required=bool(row[13]), default=row[15])
    samples, locations = {}, {}
    for sheet in (book.worksheets[4], book.worksheets[5]):
        groups = collections.defaultdict(list)
        for col in range(3, sheet.max_column + 1):
            table, field = sheet.cell(1, col).value, sheet.cell(3, col).value
            if table in definitions and field in definitions[table]:
                groups[table].append((col, field))
        for table, columns in groups.items():
            samples[table] = []
            for row in range(12, sheet.max_row + 1):
                record = {}
                for col, field in columns:
                    value = sheet.cell(row, col).value
                    if isinstance(value, str) and re.fullmatch(r'\{自動生成\}\d+', value):
                        value = int(value.split('}')[1])
                    elif value is None or value in ('', 'NULL', 'null'):
                        value = None
                    record[field] = value
                if any(value is not None for value in record.values()):
                    samples[table].append(record)
                    locations[table, len(samples[table]) - 1] = f'{sheet.title}:行{row}'
    book.close()
    return definitions, samples, locations, hashlib.sha256(path.read_bytes()).hexdigest()


def quote(value):
    if value is None:
        return 'NULL'
    if isinstance(value, bool):
        return 'TRUE' if value else 'FALSE'
    if isinstance(value, (int, float)):
        return str(value)
    if isinstance(value, (datetime.date, datetime.datetime)):
        value = value.isoformat()
    return "'" + str(value).replace("'", "''") + "'"


def build(repo):
    definitions, samples, locations, digest = extract(repo)
    ddl = (repo / 'DB/DDL/V004__init_content_tables.sql').read_text()
    ddl += '\n' + (repo / 'DB/DDL/V009__add_page_author_reports.sql').read_text()
    content = re.findall(r'CREATE TABLE (\w+) \(', ddl)
    keys = {t: next(c for c, d in fields.items() if d['pk']) for t, fields in definitions.items()}
    original_counts = {t: len(samples[t]) for t in content}
    source_elements = {r['screen_element_sequence_id']: r['message_id'] for r in samples['screen_element']}
    element_ids = {v: k for k, v in source_elements.items()}
    assets = json.loads((repo / 'DB/seed/assets/manifest.json').read_text())
    profiles = {r['vtuber_profiles_id']: r for r in samples['vtuber_profiles']}
    # Figma側の番号をDBの番号とみなさず、確認済みのURL用IDで対応づける。
    image_profiles = {'figma-profile-1': 'mirai001', 'figma-profile-6': 'yuki0001'}
    history_id = max(r[keys['page_author']] for r in samples['page_author'])
    detail_id = max(r[keys['page_author_details']] for r in samples['page_author_details'])
    for index, asset in enumerate((a for a in assets if a['kind'] == 'profile'), 1):
        profile = profiles[image_profiles[asset['key']]]
        data = (repo / 'DB/seed/assets' / asset['path']).read_bytes()
        assert hashlib.sha256(data).hexdigest() == asset['sha256']
        assert len(data) == asset['file_size']
        samples['images_contents'].append(dict(images_contents_sequence_id=index,
            user_id=profile['user_id'], gcs_bucket='__contents_bucket__',
            gcs_object_name=asset['path'], cdn_url=None, content_type=asset['content_type'],
            width=asset['width'], height=asset['height'], file_size=asset['file_size']))
        samples['profile_images'].append(dict(profile_images_sequence_id=index,
            vtuber_profiles_id=profile[keys['vtuber_profiles']], image_id=index, display_order=1))
        history_id += 1
        detail_id += 1
        samples['page_author'].append(dict(page_author_sequence_id=history_id,
            user_id=profile['user_id'], vtuber_profiles_id=profile[keys['vtuber_profiles']],
            operation_type='update', fix_datetime='2026-12-30T00:00:00+09:00', report_count=0))
        samples['page_author_details'].append(dict(page_author_details_sequence_id=detail_id,
            page_author_id=history_id, fix_item=element_ids['profile_images'], language_id=None,
            fix_before=None, fix_after=json.dumps([dict(image_id=index, display_order=1)])))

    # FKの依存先を先に投入する。マスターは既存の物理名で実IDを解決する。
    ordered = []
    while len(ordered) < len(content):
        ready = [t for t in content if t not in ordered and all(
            not d['fk'] or d['fk'].split('.')[0] not in content or d['fk'].split('.')[0] in ordered
            for d in definitions[t].values())]
        if not ready:
            raise ValueError('コンテンツテーブルのFK依存が循環しています')
        ordered.extend(ready)

    sql = [
        '-- 自動生成: build_content_seed.py。開発用・初回投入専用。',
        '-- Excel SHA-256: ' + digest,
        '-- V001〜V009とfigma_sns_images.sql適用後に、-v contents_bucket=環境値 を指定する。',
        '\\set ON_ERROR_STOP on', '\\if :{?contents_bucket}', '\\else',
        "\\echo 'contents_bucket を指定してください。'", '\\quit 1', '\\endif',
        'BEGIN;', "SET LOCAL TIME ZONE 'Asia/Tokyo';", 'SET LOCAL standard_conforming_strings = on;',
        'LOCK TABLE ' + ', '.join(content) + ' IN ACCESS EXCLUSIVE MODE;',
        'DO $$ BEGIN',
        '    IF ' + ' OR '.join('EXISTS (SELECT 1 FROM ' + t + ')' for t in content) + ' THEN',
        "        RAISE EXCEPTION 'コンテンツテーブルが空ではありません。初回投入専用です';",
        '    END IF;', 'END $$;',
        'CREATE TEMP TABLE seed_id_map (table_name text NOT NULL, sample_id integer NOT NULL,',
        '    actual_id integer NOT NULL, PRIMARY KEY (table_name, sample_id)) ON COMMIT DROP;',
        'CREATE OR REPLACE FUNCTION pg_temp.seed_id(t text, n integer) RETURNS integer',
        'LANGUAGE plpgsql STABLE AS $$', 'DECLARE result integer;', 'BEGIN',
        '    SELECT actual_id INTO STRICT result FROM pg_temp.seed_id_map WHERE table_name = t AND sample_id = n;',
        '    RETURN result;', 'END $$;',
    ]
    def ref(table, value):
        if value is None:
            return 'NULL'
        assert any(r[keys[table]] == int(value) for r in samples[table]), (table, value)
        return f'pg_temp.seed_id({quote(table)}, {int(value)})'

    for table in definitions:
        if table in content or table in ('screen_word', 'images_system'):
            continue
        field = next(c for c, d in definitions[table].items() if d['unique'] and d['unique'] != '△' and not d['pk'])
        for record in samples[table]:
            sql.append('INSERT INTO pg_temp.seed_id_map VALUES (' + quote(table) + ', ' +
                quote(record[keys[table]]) + ', (SELECT ' + keys[table] + ' FROM ' + table +
                ' WHERE ' + field + ' = ' + quote(record[field]) + ' AND NOT soft_delete_flag));')

    scalar_refs = {'profile_user_id': 'users', 'join_group': 'join_group', 'activity_status': 'activity_status'}
    array_refs = {'tag_id': 'tag', 'sns_link_id': 'sns_link', 'sns_icon': 'sns_support',
                  'movie_link_id': 'movie_link', 'image_id': 'images_contents'}
    def json_expr(value):
        if isinstance(value, list):
            return 'jsonb_build_array(' + ', '.join(json_expr(v) for v in value) + ')'
        if isinstance(value, dict):
            return 'jsonb_build_object(' + ', '.join(
                quote(k) + ', ' + (ref(array_refs[k], v) if k in array_refs else quote(v))
                for k, v in value.items()) + ')'
        return quote(value)

    for table in ordered:
        for index, record in enumerate(samples[table]):
            fields = [c for c in record if c != keys[table] or definitions[table][c]['type'] != 'serial']
            values = []
            for col in fields:
                value = record[col]
                definition = definitions[table][col]
                if table == 'images_contents' and col == 'gcs_bucket':
                    expr = ":'contents_bucket'"
                elif definition['fk']:
                    expr = ref(definition['fk'].split('.')[0], value)
                elif table == 'page_author_details' and col in ('fix_before', 'fix_after') and value is not None:
                    element = source_elements[record['fix_item']]
                    if element in scalar_refs:
                        expr = ref(scalar_refs[element], value) + '::text'
                    elif element in ('tag', 'sns_links', 'movie_links', 'profile_images'):
                        expr = json_expr(json.loads(value)) + '::text'
                    else:
                        expr = quote(value)
                elif definition['type'] == 'date' and isinstance(value, datetime.datetime):
                    expr = quote(value.date())
                else:
                    expr = quote(value)
                values.append(expr)
            origin = locations.get((table, index), '開発用追加: Figma画像とその追加履歴')
            sql += ['-- ' + table + ' / ' + origin,
                    'WITH inserted AS (', '    INSERT INTO ' + table + ' (' + ', '.join(fields) + ')',
                    '    VALUES (' + ', '.join(values) + ')', '    RETURNING ' + keys[table], ')',
                    'INSERT INTO pg_temp.seed_id_map SELECT ' + quote(table) + ', ' +
                    quote(record[keys[table]]) + ', ' + keys[table] + ' FROM inserted;']

    sql += [
        '-- 明示投入した公開ユーザーIDと自動採番の衝突を防ぐ。シーケンスは巻き戻さない。',
        "SELECT setval('users_id_seq', GREATEST((SELECT last_value FROM users_id_seq),",
        "    (SELECT MAX(substring(user_id FROM 2)::bigint) FROM users WHERE user_id ~ '^u[0-9]{7}$')), true);",
        'COMMIT;', '',
    ]
    return '\n'.join(sql), {'excel_sha256': digest, 'excel_counts': original_counts,
                             'output_counts': {t: len(samples[t]) for t in content}}, samples, definitions


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--repo', type=Path, default=Path(__file__).resolve().parents[2])
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    sql, report, _, _ = build(args.repo)
    args.output.write_text(sql)
    print(json.dumps(report, ensure_ascii=False, indent=2))
