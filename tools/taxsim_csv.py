"""TAXSIM's CSV request identities and output formats, shared by both checkers."""
import csv
import io
import math
import re
from decimal import Decimal, InvalidOperation

# src/out.for appends a column named after the build or release to either of
# these headers.
BASIC = "taxsimid year state fiitax siitax fica frate srate ficar tfica".split()
DETAIL = BASIC + [f"v{i}" for i in range(10, 42)] + (
    "staxbc srebate senergy sctc sptcr samt qbid niit addmed cares actc".split()
)
# SOI state codes follow FIPS order, omitting the gaps (src/staten.for).
FIPS = [i for i in range(57) if i not in (3, 7, 14, 43, 52)]
LAST = re.compile(r"cd20[0-9]{8}|taxsim(?:_(?:0|[1-9][0-9]*)){3}(?:_[0-9a-z]+)*")
DECIMAL = re.compile(r"[+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?")


def decimal_number(value):
    # Decimal alone also accepts Python numeric separators, NaN and infinity.
    text = str(value).strip()
    if not DECIMAL.fullmatch(text):
        raise ValueError(f"expected a decimal, got {value!r}")
    try:
        result = Decimal(text)
    except InvalidOperation:  # Exponent outside Decimal's range
        raise ValueError(f"expected a decimal, got {value!r}") from None
    # Retain the finite range check for TAXSIM's double precision fields.
    if not math.isfinite(float(result)):
        raise ValueError(f"expected a finite decimal, got {value!r}")
    return result


def number(value):
    return float(decimal_number(value))


def integer(value):
    # TAXSIM formats identifiers as e.g. "6846.". Don't truncate fractions.
    # An identity may have horizontal padding, but cannot span records.
    text = str(value).strip(" \t")
    if not re.fullmatch(r"[+-]?[0-9]+(?:\.0*)?", text):
        raise ValueError(f"expected integer, got {value!r}")
    return int(text.split(".")[0])


def identity(row):
    return tuple(integer(row[k]) for k in ("taxsimid", "year", "state"))


def resolved_state(row, year):
    state = integer(row.get("state") or "0")
    fips = integer(row.get("statefip") or "0")
    if not -1 <= state <= 51:
        raise ValueError(f"invalid state {state}")
    # src/check.for checks conflicting codes only within the mapping table.
    # Unassigned entries map to 0. Outside the table an explicit SOI wins.
    # Match check.for. The last option 79 sets the state-year offset,
    # while the CSV identity continues to use the federal year.
    state_year = year
    for option in ("opt1", "opt2"):
        if int(number(row.get(option) or "0")) == 79:
            state_year = year + int(number(row.get(option + "v") or "0"))
    if state_year < 1977 and (state or 1 <= fips <= 56):
        raise ValueError("state tax unavailable before 1977")
    if 1 <= fips <= 56:
        soi = FIPS.index(fips) if fips in FIPS else 0
        if state and state != soi:
            raise ValueError(f"state {state} disagrees with statefip {fips}")
        return soi
    if not state and not 0 <= fips <= 86:
        raise ValueError(f"invalid statefip {fips}")
    return state


def duplicate_columns(header):
    # The list-directed read in src/begin.for ignores surrounding spaces.
    # The subsequent comparisons against variable names are case-sensitive.
    return header is not None and len(header) != len({name.strip() for name in header})


def wrong_width(row):
    # DictReader collects extra fields under None and pads missing ones with None.
    return None in row or None in row.values()


def layout(text, *, default_id=None):
    """Map each (input position, emitted state) to its required CSV identity."""
    keys = {}
    columns = None
    # src/getline.for skips comment lines in the input cases.
    lines = (line for line in io.StringIO(text) if not line.startswith("#"))
    reader = csv.DictReader(lines, strict=True)
    if duplicate_columns(reader.fieldnames):
        raise ValueError(f"duplicate input columns: {reader.fieldnames}")
    if reader.fieldnames:
        reader.fieldnames = [name.strip() for name in reader.fieldnames]
    for pos, row in enumerate(reader, 1):
        for field, value in row.items():
            # Blank inputs (including ignored columns) are zero in TAXSIM.
            if value:
                try:
                    decimal_number(value)
                except ValueError:
                    raise ValueError(f"input row {pos}: invalid {field} {value!r}") from None
        detail = integer(row.get("idtl") or "0")
        fields = {0: BASIC, 2: DETAIL}.get(detail)
        if fields is None or (columns and fields != columns):
            raise ValueError(f"input row {pos}: unsupported or mixed idtl {detail}")
        columns = fields
        tid, year = integer(row.get("taxsimid", default_id)), integer(row["year"])
        state = resolved_state(row, year)
        states = range(1, 52) if state == -1 else (state,)
        for emitted in states:
            keys[pos, emitted] = (tid, year, emitted)
    if not keys:
        raise ValueError("no input rows")
    return columns, keys


def rows(text, columns=None):
    reader = csv.reader(io.StringIO(text), strict=True)
    header = next(reader, [])
    if duplicate_columns(header):
        raise ValueError(f"duplicate TAXSIM header columns: {header}")
    if (header[:-1] not in (BASIC, DETAIL)
            or not LAST.fullmatch(header[-1])
            or (columns and header[:-1] != columns)):
        raise ValueError(f"missing or unexpected TAXSIM header: {header}")
    # The header varies by build. The corresponding data field is a literal 0.
    header[-1] = "trailer"
    for n, values in enumerate(reader, 1):
        if len(values) != len(header):
            raise ValueError(f"output row {n}: expected {len(header)} columns, got {len(values)}")
        for field, value in zip(header, values):
            try:
                decimal_number(value)
            except ValueError:
                raise ValueError(f"output row {n}: invalid {field} {value!r}") from None
        if values[-1] != "0":
            raise ValueError(f"output row {n}: expected trailer 0, got {values[-1]!r}")
        yield dict(zip(header, values))
