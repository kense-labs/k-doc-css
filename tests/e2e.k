import std;
import doc_css from "..";
fn main() {
    let src = "<feed><entry id='a'><link class='red hot' href='a&amp;b'/></entry><link class='hot'/></feed>";
    var out: doc_css::Match[>..] = []; var off = 0;
    assert(doc_css::match_nodes(src, "#a > link.red[href='a&b'], feed .hot, [href]", 3, out, off) == 0 && out.len == 2 && out[0].id == 2 && out[1].id == 3 && src[out[1].start..out[1].stop] == "<link class='hot'/>");
    assert(doc_css::css_diagnostic(doc_css::match_nodes("<x a='1' a='2'/>", "*", 2, out, off)) == "duplicate attribute" && off == 9);
    assert(doc_css::match_nodes("<x></y>", "*", 2, out, off) == 2 && off == 3);
    assert(doc_css::match_nodes("", "*", 2, out, off) == 1);
    for q in ["", "a,", "a >", "a..x", "[q=x]", "a + b", "a:hover"] { assert(doc_css::match_nodes(src, q, 3, out, off) == 6 && out.len == 2); }
    var other: doc_css::Match[>..] = []; assert(doc_css::match_nodes(src, "feed > .hot", 3, other, off) == 0 && other.len == 1 && other[0].start == out[1].start);
    var m2:    doc_css::Match[>..] = [];
    assert(doc_css::match_nodes("<?xml version='1.0'?><!--c--><r>&#x41;&#65;<![CDATA[é中😀]]></r>", "r", 3, m2, off) == 0 && m2.len == 1);
    assert(doc_css::match_nodes("<r>&bad;</r>", "r", 3, m2, off) == 4);
    assert(doc_css::match_nodes("<r>\xff</r>", "r", 3, m2, off) != 0);
    assert(doc_css::valid_selector("feed > .hot, [href='a']") && !doc_css::valid_selector("a + b"));
    assert(doc_css::count_matches(src, "feed .hot", 3) == 2 && doc_css::count_matches(src, "a + b", 3) == -1);
    var fm = doc_css::Match { id: -1, start: 0, stop: 0 };
    assert(doc_css::first_match(src, "feed > .hot", 3, fm) && fm.id == 3);
    print("E2E OK");
}
