use std::collections::HashSet;
pub fn clean_lines(s: &str, m: &str) -> String {
    let mut lines = s
        .lines()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .collect::<Vec<_>>();
    match m {
        "Unique" | "UniqueSort" => {
            let mut seen = HashSet::new();
            lines.retain(|v| seen.insert(*v));
            if m == "UniqueSort" {
                lines.sort_unstable();
            }
        }
        "Duplicates" => {
            let mut seen = HashSet::new();
            let mut repeated = HashSet::new();
            for &line in &lines {
                if !seen.insert(line) {
                    repeated.insert(line);
                }
            }
            lines.retain(|line| repeated.remove(line));
        }
        "Sort" => lines.sort_unstable(),
        "Descending" => lines.sort_unstable_by(|a, b| b.cmp(a)),
        "Reverse" => lines.reverse(),
        _ => {}
    }
    lines.join("\n")
}
/// Changes only the whitespace of valid JSON, so key order and long numbers stay as written.
pub fn format_json(s: &str, pretty: bool) -> String {
    let mut out = String::with_capacity(s.len());
    let mut depth = 0usize;
    let (mut text, mut escaped) = (false, false);
    let line = |out: &mut String, depth: usize| {
        if pretty {
            out.push('\n');
            out.extend(std::iter::repeat_n("  ", depth));
        }
    };
    for c in s.chars() {
        if text {
            out.push(c);
            text = escaped || c != '"';
            escaped = !escaped && c == '\\';
            continue;
        }
        if c.is_ascii_whitespace() {
            continue;
        }
        if matches!(c, '}' | ']') {
            depth = depth.saturating_sub(1);
            if !out.ends_with(['{', '[']) {
                line(&mut out, depth);
            }
        } else if out.ends_with(['{', '[']) {
            line(&mut out, depth);
        }
        out.push(c);
        match c {
            '"' => text = true,
            '{' | '[' => depth += 1,
            ',' => line(&mut out, depth),
            ':' if pretty => out.push(' '),
            _ => {}
        }
    }
    out
}
