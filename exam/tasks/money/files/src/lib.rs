/// Writes an amount in cents, such as `12.34`.
pub fn format(cents: i64) -> String {
    format!("{}.{:02}", cents / 100, cents % 100)
}

/// Reads what `format` writes.
pub fn parse(text: &str) -> Option<i64> {
    let (whole, part) = text.split_once('.')?;
    let whole: i64 = whole.parse().ok()?;
    let part: i64 = part.parse().ok()?;
    Some(whole * 100 + part)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn plain_amounts() {
        assert_eq!(format(1234), "12.34");
        assert_eq!(parse("12.34"), Some(1234));
    }
}
