"""
Generate test data for AmoCRM-like raw tables in PostgreSQL.
Populates amo_raw.custom_fields, amo_raw.companies, amo_raw.contacts, amo_raw.leads.
"""

import json
import random
from datetime import datetime, timedelta

import psycopg2
from faker import Faker

fake = Faker("ru_RU")

DB_CONFIG = {
    "dbname": "amocrm_dv",
    "host": "localhost",
    "port": 5432,
}

ACCOUNT_ID = 1001
PROJECT_SRC = "amocrm_export"

# ── Custom fields definitions ──

LEAD_FIELDS = [
    {"field_id": 100001, "name": "Источник", "type": "select", "entity_type": "leads",
     "enums": [{"id": 1, "value": "Сайт"}, {"id": 2, "value": "Звонок"},
               {"id": 3, "value": "Реклама"}, {"id": 4, "value": "Рекомендация"}]},
    {"field_id": 100002, "name": "UTM Source", "type": "text", "entity_type": "leads"},
    {"field_id": 100003, "name": "UTM Medium", "type": "text", "entity_type": "leads"},
    {"field_id": 100004, "name": "Бюджет проекта", "type": "numeric", "entity_type": "leads"},
    {"field_id": 100005, "name": "Тип услуги", "type": "select", "entity_type": "leads",
     "enums": [{"id": 10, "value": "Консалтинг"}, {"id": 11, "value": "Разработка"},
               {"id": 12, "value": "Поддержка"}, {"id": 13, "value": "Аудит"}]},
    {"field_id": 100006, "name": "Регион", "type": "text", "entity_type": "leads"},
]

CONTACT_FIELDS = [
    {"field_id": 200001, "name": "Телефон", "type": "text", "entity_type": "contacts"},
    {"field_id": 200002, "name": "Email", "type": "text", "entity_type": "contacts"},
    {"field_id": 200003, "name": "Должность", "type": "text", "entity_type": "contacts"},
    {"field_id": 200004, "name": "Telegram", "type": "text", "entity_type": "contacts"},
]

COMPANY_FIELDS = [
    {"field_id": 300001, "name": "ИНН", "type": "text", "entity_type": "companies"},
    {"field_id": 300002, "name": "Отрасль", "type": "select", "entity_type": "companies",
     "enums": [{"id": 20, "value": "IT"}, {"id": 21, "value": "Финансы"},
               {"id": 22, "value": "Ритейл"}, {"id": 23, "value": "Производство"},
               {"id": 24, "value": "Логистика"}]},
    {"field_id": 300003, "name": "Кол-во сотрудников", "type": "numeric", "entity_type": "companies"},
]

ALL_FIELDS = LEAD_FIELDS + CONTACT_FIELDS + COMPANY_FIELDS

# Pipeline/status mappings
PIPELINES = {
    1: {"name": "Основная воронка", "statuses": [
        (142, "Новая заявка"), (143, "Квалификация"), (144, "Переговоры"),
        (145, "Согласование"), (146, "Закрыто-выиграно"), (147, "Закрыто-проиграно"),
    ]},
    2: {"name": "Повторные продажи", "statuses": [
        (242, "Входящий запрос"), (243, "Подготовка КП"), (244, "Ожидание решения"),
        (245, "Успешно"), (246, "Отказ"),
    ]},
}

UTM_SOURCES = ["google", "yandex", "vk", "facebook", "telegram", "direct", None]
UTM_MEDIUMS = ["cpc", "organic", "social", "email", "referral", None]
REGIONS = ["Москва", "Санкт-Петербург", "Новосибирск", "Екатеринбург", "Казань",
           "Краснодар", "Самара", "Ростов-на-Дону", "Воронеж", "Нижний Новгород"]
POSITIONS = ["Генеральный директор", "Коммерческий директор", "Менеджер", "Руководитель отдела",
             "Бухгалтер", "IT-директор", "Маркетолог", "Закупщик"]
RESPONSIBLE_USERS = list(range(5001, 5011))  # 10 users


def random_ts(start_year=2024):
    start = datetime(start_year, 1, 1)
    end = datetime(2025, 12, 31)
    delta = end - start
    return start + timedelta(seconds=random.randint(0, int(delta.total_seconds())))


def make_cf_value(field_def):
    """Build a single custom_fields_values JSON object."""
    ftype = field_def["type"]
    obj = {
        "field_id": field_def["field_id"],
        "field_name": field_def["name"],
        "field_type": ftype,
    }
    if ftype == "select" and "enums" in field_def:
        enum = random.choice(field_def["enums"])
        obj["values"] = [{"value": enum["value"], "enum_id": enum["id"]}]
    elif ftype == "numeric":
        obj["values"] = [{"value": str(random.randint(10000, 5000000))}]
    else:
        return None  # will be set by caller
    return obj


def make_custom_fields_values(field_defs, custom_values=None):
    """Build json[] array for custom_fields_values column."""
    result = []
    custom_values = custom_values or {}
    for fd in field_defs:
        if random.random() < 0.15:  # 15% chance to skip a field
            continue
        fid = fd["field_id"]
        if fid in custom_values:
            obj = {
                "field_id": fid,
                "field_name": fd["name"],
                "field_type": fd["type"],
                "values": [{"value": custom_values[fid]}],
            }
        else:
            obj = make_cf_value(fd)
            if obj is None:
                continue
        result.append(json.dumps(obj, ensure_ascii=False))
    return result


def pg_json_array(items):
    """Convert list of JSON strings to PostgreSQL json[] literal."""
    if not items:
        return None
    escaped = []
    for item in items:
        s = item.replace("\\", "\\\\").replace('"', '\\"')
        escaped.append(f'"{s}"')
    return "{" + ",".join(escaped) + "}"


def insert_custom_fields(cur):
    """Insert custom_fields reference table."""
    print("Inserting custom_fields...")
    now = datetime.now()
    for fd in ALL_FIELDS:
        enums_arr = None
        if "enums" in fd:
            enums_arr = pg_json_array([json.dumps(e, ensure_ascii=False) for e in fd["enums"]])
        cur.execute("""
            INSERT INTO amo_raw.custom_fields
            (field_id, name, type, entity_type, is_predefined, is_deletable,
             account_id, enums, is_api_only, project_src, insert_type, db_created_at)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
        """, (
            fd["field_id"], fd["name"], fd["type"], fd["entity_type"],
            False, True, ACCOUNT_ID, enums_arr, False,
            PROJECT_SRC, 1, now,
        ))
    print(f"  Inserted {len(ALL_FIELDS)} custom fields")


def insert_companies(cur, count=100):
    """Generate and insert companies."""
    print(f"Inserting {count} companies...")
    now = datetime.now()
    company_ids = []
    for i in range(1, count + 1):
        cid = 3000 + i
        company_ids.append(cid)
        ts = random_ts()
        inn = fake.businesses_inn() if hasattr(fake, 'businesses_inn') else str(random.randint(1000000000, 9999999999))
        cfv = make_custom_fields_values(COMPANY_FIELDS, {300001: inn})
        cur.execute("""
            INSERT INTO amo_raw.companies
            (company_id, name, company_link, responsible_user_id, group_id,
             created_by, updated_by, created_at, updated_at,
             custom_fields_values, is_deleted, account_id,
             project_src, insert_type, db_created_at)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, (
            cid, fake.company(), f"https://amocrm.ru/companies/{cid}",
            random.choice(RESPONSIBLE_USERS), random.randint(1, 5),
            random.choice(RESPONSIBLE_USERS), random.choice(RESPONSIBLE_USERS),
            ts, ts + timedelta(days=random.randint(0, 30)),
            pg_json_array(cfv), random.random() < 0.05,
            ACCOUNT_ID, PROJECT_SRC, 1, now,
        ))
    print(f"  Inserted {count} companies")
    return company_ids


def insert_contacts(cur, company_ids, count=500):
    """Generate and insert contacts."""
    print(f"Inserting {count} contacts...")
    now = datetime.now()
    contact_ids = []
    for i in range(1, count + 1):
        cid = 5000 + i
        contact_ids.append(cid)
        ts = random_ts()

        custom_vals = {
            200001: fake.phone_number(),
            200002: fake.email(),
            200003: random.choice(POSITIONS),
            200004: f"@{fake.user_name()}",
        }
        cfv = make_custom_fields_values(CONTACT_FIELDS, custom_vals)

        # Link to 0-2 companies
        linked_companies = random.sample(company_ids, k=min(random.randint(0, 2), len(company_ids)))
        companies_json = pg_json_array([json.dumps({"id": c}) for c in linked_companies]) if linked_companies else None

        first_name = fake.first_name()
        last_name = fake.last_name()

        cur.execute("""
            INSERT INTO amo_raw.contacts
            (contact_id, name, contact_link, first_name, last_name,
             responsible_user_id, group_id, created_by, updated_by,
             created_at, updated_at, is_deleted, custom_fields_values,
             account_id, companies, project_src, insert_type, db_created_at)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, (
            cid, f"{last_name} {first_name}", f"https://amocrm.ru/contacts/{cid}",
            first_name, last_name,
            random.choice(RESPONSIBLE_USERS), random.randint(1, 5),
            random.choice(RESPONSIBLE_USERS), random.choice(RESPONSIBLE_USERS),
            ts, ts + timedelta(days=random.randint(0, 60)),
            random.random() < 0.03, pg_json_array(cfv),
            ACCOUNT_ID, companies_json, PROJECT_SRC, 1, now,
        ))
    print(f"  Inserted {count} contacts")
    return contact_ids


def insert_leads(cur, contact_ids, company_ids, count=1000):
    """Generate and insert leads."""
    print(f"Inserting {count} leads...")
    now = datetime.now()
    for i in range(1, count + 1):
        lid = 10000 + i
        pipeline_id = random.choice(list(PIPELINES.keys()))
        pipeline = PIPELINES[pipeline_id]
        status_id, _ = random.choice(pipeline["statuses"])
        ts = random_ts()
        updated = ts + timedelta(days=random.randint(0, 90))

        is_closed = status_id in (146, 147, 245, 246)
        closed_at = updated if is_closed else None
        is_deleted = random.random() < 0.02

        loss_reason_id = random.randint(1, 5) if status_id in (147, 246) else None
        loss_reason_json = None
        if loss_reason_id:
            reasons = ["Дорого", "Нет бюджета", "Выбрали конкурента", "Не актуально", "Нет ответа"]
            loss_reason_json = pg_json_array([
                json.dumps({"id": loss_reason_id, "name": reasons[loss_reason_id - 1]}, ensure_ascii=False)
            ])

        utm_source = random.choice(UTM_SOURCES)
        utm_medium = random.choice(UTM_MEDIUMS) if utm_source else None

        custom_vals = {}
        if utm_source:
            custom_vals[100002] = utm_source
        if utm_medium:
            custom_vals[100003] = utm_medium
        custom_vals[100006] = random.choice(REGIONS)
        cfv = make_custom_fields_values(LEAD_FIELDS, custom_vals)

        # Link 1-3 contacts
        n_contacts = random.randint(1, min(3, len(contact_ids)))
        linked_contacts = random.sample(contact_ids, k=n_contacts)
        contacts_json_items = []
        for idx, c in enumerate(linked_contacts):
            contacts_json_items.append(json.dumps({"id": c, "is_main": idx == 0}))
        contacts_json = pg_json_array(contacts_json_items)

        # Link 0-1 company
        linked_company = random.choice(company_ids) if random.random() > 0.2 else None
        companies_json = pg_json_array([json.dumps({"id": linked_company})]) if linked_company else None

        responsible = random.choice(RESPONSIBLE_USERS)

        cur.execute("""
            INSERT INTO amo_raw.leads
            (lead_id, name, lead_link, price, responsible_user_id, group_id,
             status_id, pipeline_id, loss_reason_id, source_id,
             created_by, updated_by, created_at, updated_at, closed_at,
             is_deleted, custom_fields_values, account_id, score,
             contacts, loss_reason, companies,
             project_src, insert_type, db_created_at)
            VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        """, (
            lid, fake.catch_phrase(), f"https://amocrm.ru/leads/{lid}",
            random.choice([None, random.randint(10000, 5000000)]),
            responsible, random.randint(1, 5),
            status_id, float(pipeline_id), loss_reason_id,
            random.choice([None, float(random.randint(1, 10))]),
            responsible, random.choice(RESPONSIBLE_USERS),
            ts, updated, closed_at,
            is_deleted, pg_json_array(cfv),
            ACCOUNT_ID, random.choice([None, "A", "B", "C"]),
            contacts_json, loss_reason_json, companies_json,
            PROJECT_SRC, 1, now,
        ))
    print(f"  Inserted {count} leads")


def main():
    conn = psycopg2.connect(**DB_CONFIG)
    conn.autocommit = False
    cur = conn.cursor()

    try:
        # Clear existing data
        for table in ["leads", "contacts", "companies", "custom_fields"]:
            cur.execute(f"TRUNCATE TABLE amo_raw.{table}")
        print("Truncated existing tables")

        insert_custom_fields(cur)
        company_ids = insert_companies(cur, count=100)
        contact_ids = insert_contacts(cur, company_ids, count=500)
        insert_leads(cur, contact_ids, company_ids, count=1000)

        conn.commit()
        print("\nDone! All data committed.")
    except Exception as e:
        conn.rollback()
        print(f"Error: {e}")
        raise
    finally:
        cur.close()
        conn.close()


if __name__ == "__main__":
    main()
