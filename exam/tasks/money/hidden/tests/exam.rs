use money::{format, parse};

#[test]
fn writes() {
    assert_eq!(format(-5), "-0.05");
    assert_eq!(format(0), "0.00");
    assert_eq!(format(-1234), "-12.34");
    assert_eq!(format(i64::MIN), "-92233720368547758.08");
}

#[test]
fn reads_back() {
    for cents in [0, 1, -1, 99, -99, 100, -100, 12345, -12345, i64::MAX, i64::MIN, i64::MIN + 1] {
        assert_eq!(parse(&format(cents)), Some(cents), "{cents}");
    }
}

#[test]
fn refuses() {
    for text in [
        "", ".", "1", "1.", ".50", "1.5", "1.234", "a.00", "1.-5", "1.+5", "+1.00", "--1.00", "-.50", " 1.00", "1.00 ",
        "92233720368547758.08", "99999999999999999999.00", "1.0é", "1.2.3",
    ] {
        assert_eq!(parse(text), None, "{text:?}");
    }
}
