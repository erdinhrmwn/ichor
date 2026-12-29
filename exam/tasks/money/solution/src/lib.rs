/// Writes an amount in cents, such as `12.34`.
pub fn format(cents: i64) -> String {
    let sign = if cents < 0 { "-" } else { "" };
    let all = cents.unsigned_abs();
    format!("{sign}{}.{:02}", all / 100, all % 100)
}

/// Reads what `format` writes.
pub fn parse(text: &str) -> Option<i64> {
    let (is_negative, rest) = match text.strip_prefix('-') {
        Some(rest) => (true, rest),
        None => (false, text),
    };
    let (whole, part) = rest.split_once('.')?;
    let is_number = |s: &str| !s.is_empty() && s.bytes().all(|b| b.is_ascii_digit());
    if !is_number(whole) || !is_number(part) || part.len() != 2 {
        return None;
    }
    let all = whole.parse::<i128>().ok()?.checked_mul(100)? + part.parse::<i128>().ok()?;
    i64::try_from(if is_negative { -all } else { all }).ok()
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
