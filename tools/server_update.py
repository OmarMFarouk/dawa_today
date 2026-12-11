"""Nightly catalogue refresh for the barmajha cPanel cron (stdlib only, ~7 min).

  python3 server_update.py --db /home/USER/dawa/catalog.db --out /home/USER/public_html/projects/dawa-today/data

--db is the live catalogue (seed it once with assets/data/catalog_v1.db); it is updated in place:
prices/fields refreshed, new drugs appended. --out receives catalog.db.gz + version.json, which the app polls.
Aborts without publishing if the crawl looks incomplete.
"""
import argparse, gzip, hashlib, json, os, re, shutil, sqlite3, sys, time, urllib.parse, urllib.request
from pathlib import Path

BASE = "https://eg-drugs-api.mahmoudfalous.workers.dev/v1/search"
UA = {"User-Agent": "dawa-today-updater/1.0"}  # the API 403s the default urllib agent
last = 0.0


def get(q, page):
    global last
    url = f"{BASE}?{urllib.parse.urlencode({'q': q, 'page': page, 'limit': 100})}"
    for attempt in range(6):
        time.sleep(max(0, 1.15 - (time.time() - last)))  # 60 req/min limit
        last = time.time()
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=30) as r:
                return json.load(r)
        except Exception:
            time.sleep(5 * (attempt + 1))
    sys.exit(f"crawl failed at q={q!r} page={page}")


def crawl():
    rows, page = {}, 1
    while True:  # a lone space matches every name, so one pass covers the catalogue
        j = get(" ", page)
        for r in j["results"]:
            rows[r["id"]] = r
        if not j["pagination"]["has_next"]:
            return list(rows.values()), j["pagination"]["total_results"]
        page += 1


def norm(s):  # mirrors Catalog.norm in lib/data/local/catalog.dart
    s = re.sub("[ً-ْـ]", "", s.lower())
    s = re.sub("[آأإ]", "ا", s).replace("ى", "ي").replace("ة", "ه")
    return re.sub(r"\s+", " ", s).strip()


def num(v):
    try:
        return float(v)
    except (TypeError, ValueError):
        return None


def merge(db, api):
    c = sqlite3.connect(str(db))
    by_key, by_code = {}, {}
    for id_, name, code in c.execute("select id,name,code from catalog"):
        by_key[(name, code or "")] = id_
        if code:
            by_code.setdefault(code, []).append(id_)
    next_id = c.execute("select max(id) from catalog").fetchone()[0] + 1
    upd = new = 0
    for r in api:
        name, code = r["name"], r.get("barcode") or ""
        id_ = by_key.get((name, code))
        if id_ is None and code and len(by_code.get(code, [])) == 1:
            id_ = by_code[code][0]
        row = c.execute("select data from catalog where id=?", (id_,)).fetchone() if id_ else None
        d = json.loads(row[0]) if row else {"form": None, "dateModified": None, "image": None,
                                            "shortage": False, "desc": None}
        d.update({
            "name": name, "nameAr": r.get("arabic") or d.get("nameAr"), "code": code or d.get("code"),
            "category": r.get("description") or d.get("category"), "active": r.get("active") or d.get("active"),
            "uses": r.get("uses") or d.get("uses"), "company": r.get("company") or d.get("company"),
            "price": num(r.get("price")), "oldPrice": num(r.get("oldprice")),
        })
        s = norm(" ".join(filter(None, [name, d["nameAr"], d["active"], d["company"], d["code"]])))
        if row:
            d["id"] = id_
            if json.loads(row[0]) == d:
                continue  # unchanged: skip the write (keeps CPU and I/O low on shared hosting)
            c.execute("update catalog set s=?,name=?,active=?,cat=?,code=?,data=? where id=?",
                      (s, name, d["active"], d["category"], d["code"], json.dumps(d, ensure_ascii=False), id_))
            upd += 1
        else:
            d["id"] = next_id
            c.execute("insert into catalog values(?,?,?,?,?,?,?)", (next_id, s, name, d["active"],
                      d["category"], d["code"], json.dumps(d, ensure_ascii=False)))
            by_key[(name, code)] = next_id
            if code:
                by_code.setdefault(code, []).append(next_id)
            next_id += 1
            new += 1
    c.commit()
    if new:
        c.execute("vacuum")
    c.close()
    return upd, new


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--db", required=True)
    ap.add_argument("--out", required=True)
    a = ap.parse_args()
    db, out = Path(a.db), Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    api, total = crawl()
    old = sqlite3.connect(str(db)).execute("select count(*) from catalog").fetchone()[0]
    if len(api) < 0.9 * old or len(api) != total:
        sys.exit(f"incomplete crawl ({len(api)} rows, api says {total}, catalogue has {old}); not publishing")
    ver = out / "version.json"
    prev = json.loads(ver.read_text())["version"] if ver.exists() else 0
    work = db.with_suffix(".work")
    shutil.copy(db, work)
    upd, new = merge(work, api)
    if not (upd or new) and ver.exists():
        os.remove(work)
        print(time.strftime("%F %T"), "no changes; version stays", prev)
        return
    os.replace(work, db)
    gz = out / "catalog.db.gz.tmp"
    with open(db, "rb") as f, gzip.open(gz, "wb", 6) as g:
        shutil.copyfileobj(f, g)
    # version n displays as 1.0.n in the app; the bundled catalogue is 1.0.0 and only real changes bump it
    meta = {"version": prev + 1 if (upd or new) and ver.exists() else prev, "date": time.strftime("%Y-%m-%d"),
            "count": old + new, "changed": upd, "added": new, "size": gz.stat().st_size,
            "sha256": hashlib.sha256(gz.read_bytes()).hexdigest()}
    os.replace(gz, out / "catalog.db.gz")  # data first, then the pointer the app polls
    (out / "version.json.tmp").write_text(json.dumps(meta))
    os.replace(out / "version.json.tmp", ver)
    print(time.strftime("%F %T"), f"updated {upd}, added {new}, published {meta}")


if __name__ == "__main__":
    main()
