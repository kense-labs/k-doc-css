import std;
import doc_css from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for gap in 4 { for limit in 6 { for direct in [true, false] { for cls in ["red", "redder", "a red", "blue"] {
        var src = str("<r>"); for j in gap { src.append("<x>"); } let start = src.len; src.append("<a class='"); src.append(cls); src.append("'/>"); let stop = src.len;
        for j in gap { src.append("</x>"); } src.append("</r>");
        let q = if direct { "r > a.red" } else { "r a.red" };
        var out: doc_css::Match[>..] = []; var off = 0; let rc = doc_css::match_nodes(src, q, limit, out, off);
        let valid = limit >= gap + 2; let hit = valid && (!direct || gap == 0) && (cls == "red" || cls == "a red");
        let ok = if hit { out.len == 1 && out[0].id == gap + 1 && out[0].start == start && out[0].stop == stop } else { out.len == 0 && (valid || (rc == 5 && off == 3 * limit)) };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }
    var fm = doc_css::Match { id: -1, start: 0, stop: 0 };
    let fok = doc_css::first_match("<r><a class='red'/></r>", "r > a.red", 4, fm);
    law(k, true, fok, fm.id == 1 && doc_css::count_matches("<r><a class='red'/></r>", "r a.red", 4) == 1 && doc_css::valid_selector("r > a.red") && !doc_css::valid_selector("a + b"));
}
