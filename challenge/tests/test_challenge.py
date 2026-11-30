import hashlib
import json
import re
from decimal import Decimal
from pathlib import Path

import duckdb
import pytest

ROOT = Path(__file__).resolve().parents[1]
EXPECTED = json.loads((ROOT / "tests" / "expected.json").read_text())


def _strip_comments(sql):
    return re.sub(r"--[^\n]*|/\*.*?\*/", " ", sql, flags=re.S)


def _normalise(value):
    if isinstance(value, (int, float, Decimal)):
        return f"{float(value):.2f}"
    return None if value is None else str(value)


def fingerprint(rows):
    payload = json.dumps([[_normalise(v) for v in row] for row in rows])
    return hashlib.sha256(payload.encode()).hexdigest()


@pytest.fixture(scope="session")
def connection():
    path = ROOT / "greenweez.duckdb"
    assert path.is_file(), f"greenweez.duckdb is missing from {ROOT}"
    with duckdb.connect(str(path), read_only=True) as con:
        yield con


@pytest.mark.parametrize("name", list(EXPECTED))
def test_question(connection, name):
    sql = (ROOT / f"{name}.sql").read_text(encoding="utf-8")
    code = _strip_comments(sql).strip()
    assert code, f"{name}.sql has no query yet"

    if name.startswith("q8"):
        assert not re.search(r"\bover\b|\bqualify\b", code, re.I), "No window functions here!"

    result = connection.execute(sql)
    columns = [column[0] for column in result.description]
    rows = result.fetchall()
    expected = EXPECTED[name]

    assert columns == expected["columns"], f"Columns: got {columns}, expected {expected['columns']}"
    assert len(rows) == expected["nb_rows"], f"Rows: got {len(rows)}, expected {expected['nb_rows']}"
    assert fingerprint(rows) == expected["fingerprint"], "Right shape, but some values or the order are wrong"
