namespace doc_css;
import std;
import .internal.markup;
struct Match { id: i64, start: i64, stop: i64 }
struct Test { op: u8, lo: i64, hi: i64, first: i64 = 0, last: i64 = 0 }
inline fn css_diagnostic(rc: i64) -> const u8[:] { if rc == 6 { return "invalid selector"; } return markup::message(rc); }
fn ident(q: const u8[:], p: i64&) -> bool {
    if p >= q.len || (!markup::initial(q[p]) && q[p] != 45) { return false; }
    while p < q.len && (markup::initial(q[p]) || q[p] == 45 || ascii::is_digit(q[p])) { p += 1; }
    return true;
}
fn compound(q: const u8[:], p: i64&, tests: Test[>..]&) -> bool {
    tests.clear(); if p >= q.len { return false; } let begin = p;
    if q[p] == 42 { p += 1; } else if ident(q, p) { tests.push(Test { op: 0, lo: begin, hi: p, .. }); }
    while p < q.len && (q[p] == 35 || q[p] == 46 || q[p] == 91) {
        let op = q[p]; p += 1; if op == 91 { markup::skip(q, p); }
        let lo = p; if !ident(q, p) { return false; } let hi = p;
        if op != 91 { tests.push(Test { op: op, lo: lo, hi: hi, .. }); continue; }
        markup::skip(q, p);
        if p < q.len && q[p] == 61 {
            p += 1; markup::skip(q, p); if p >= q.len || (q[p] != 34 && q[p] != 39) { return false; }
            let quote = q[p]; p += 1; let a = p; while p < q.len && q[p] != quote { p += 1; } if p >= q.len { return false; }
            tests.push(Test { op: 61, lo: lo, hi: hi, first: a, last: p }); p += 1; markup::skip(q, p);
        } else { tests.push(Test { op: 91, lo: lo, hi: hi, .. }); }
        if p >= q.len || q[p] != 93 { return false; } p += 1;
    }
    return p > begin;
}
fn token(s: const u8[:], key: const u8[:]) -> bool {
    var p = 0; while p < s.len { markup::skip(s, p); let a = p; while p < s.len && !markup::space(s[p]) && s[p] != 12 { p += 1; } if s[a..p] == key { return true; } if p < s.len { p += 1; } } return false;
}
fn matches(s: const u8[:], n: markup::Node, attrs: const markup::Attr[:], data: const u8[:], q: const u8[:], tests: const Test[:]) -> bool {
    for t in tests {
        let key = q[t.lo..t.hi];
        if t.op == 0 { if markup::name(s, n) != key { return false; } continue; }
        let name = if t.op == 35 { "id" } else if t.op == 46 { "class" } else { key };
        let i = markup::attr(s, n, attrs, name); if i < 0 { return false; } let a = attrs[i]; let value = data[a.value..a.stop];
        if t.op == 35 && value != key { return false; }
        if t.op == 46 && !token(value, key) { return false; }
        if t.op == 61 && value != q[t.first..t.last] { return false; }
    }
    return true;
}
fn match_nodes(s: const u8[:], q: const u8[:], limit: i64, out: Match[>..]&, offset: i64&) -> i64 {
    var nodes: markup::Node[>..] = []; var attrs: markup::Attr[>..] = []; var events: markup::Event[>..] = []; var data = str("");
    let rc = markup::parse(s, limit, nodes, attrs, events, data, offset); if rc != 0 { return rc; }
    var tests: Test[>..] = []; var prev: bool[>..] = []; var next: bool[>..] = []; var selected: bool[>..] = [];
    for n in nodes { selected.push(false); }
    offset = 0; markup::skip(q, offset); var direct = false;
    loop {
        if !compound(q, offset, tests) { return 6; }
        next.clear();
        for n in nodes {
            var eligible = prev.len == 0; var parent = n.parent;
            while !eligible && parent >= 0 { eligible = prev[parent]; if direct { break; } parent = nodes[parent].parent; }
            next.push(eligible && matches(s, n, attrs, data, q, tests));
        }
        let end = offset; markup::skip(q, offset);
        if offset == q.len || q[offset] == 44 {
            for i in nodes.len { if next[i] { selected[i] = true; } }
            if offset == q.len { break; } offset += 1; markup::skip(q, offset); prev.clear(); direct = false; continue;
        }
        direct = q[offset] == 62; if direct { offset += 1; markup::skip(q, offset); } else if end == offset { return 6; }
        prev.clear(); prev.append(next);
    }
    for n, i in nodes { if selected[i] { out.push(Match { id: i, start: n.start, stop: n.stop }); } }
    return 0;
}

fn valid_selector(q: const u8[:]) -> bool {
    var tests: Test[>..] = [];
    var offset: i64 = 0;
    markup::skip(q, offset);
    loop {
        if !compound(q, offset, tests) { return false; }
        let end = offset;
        markup::skip(q, offset);
        if offset == q.len { return true; }
        if q[offset] == 44 { offset += 1; markup::skip(q, offset); continue; }
        if q[offset] == 62 { offset += 1; markup::skip(q, offset); continue; }
        if end == offset { return false; }
    }
}

fn count_matches(s: const u8[:], q: const u8[:], limit: i64) -> i64 {
    var out: Match[>..] = [];
    var off: i64 = 0;
    if match_nodes(s, q, limit, out, off) != 0 { return -1; }
    return out.len;
}

fn first_match(s: const u8[:], q: const u8[:], limit: i64, out: Match&) -> bool {
    var all: Match[>..] = [];
    var off: i64 = 0;
    if match_nodes(s, q, limit, all, off) != 0 || all.len == 0 { return false; }
    out = all[0];
    return true;
}
