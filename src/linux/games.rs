//! Look for a game only while replay is armed. Do not spawn utilities,
//! poll window titles or collect command lines for unrelated processes.
use std::{fs, io::Read, os::unix::fs::MetadataExt, path::Path};

#[derive(Clone, Debug, PartialEq, Eq)]
pub(super) struct Game {
    pid: u32,
    pub name: String,
}

fn matches(path: &str, extra: &str) -> Option<String> {
    let path = path.replace('\\', "/");
    let name = path.rsplit('/').next()?;
    let lower = name.to_ascii_lowercase();
    if name.is_empty() || lower.starts_with('.') {
        return None;
    }
    // Explicit executable names also support games outside Steam.
    if extra
        .split(',')
        .any(|e| name.eq_ignore_ascii_case(e.trim()))
    {
        return Some(name.into());
    }
    let full = path.to_ascii_lowercase();
    let (_, rest) = full.split_once("/steamapps/common/")?;
    let (folder, _) = rest.split_once('/')?;
    if folder.is_empty()
        || folder.starts_with("proton")
        || folder.starts_with("steamlinuxruntime")
        || matches!(folder, "steamworks shared" | "wallpaper_engine" | "steamvr")
        || [
            "launcher",
            "helper",
            "crash",
            "anti-cheat",
            "anticheat",
            "redist",
            "setup",
            "unins",
            "server",
            "overlay",
        ]
        .iter()
        .any(|word| lower.contains(word))
        || matches!(
            lower.as_str(),
            "steam.exe" | "steam" | "wine" | "wine64" | "services.exe" | "explorer.exe"
        )
    {
        return None;
    }
    Some(name.into())
}

fn inspect(dir: &Path, extra: &str) -> Option<Game> {
    let pid = dir.file_name()?.to_str()?.parse().ok()?;
    // SAFETY: geteuid has no preconditions.
    if fs::metadata(dir).ok()?.uid() != unsafe { libc::geteuid() } {
        return None;
    }
    let exe = fs::read_link(dir.join("exe")).ok()?;
    let path = exe.to_str()?;
    let name = if matches!(
        exe.file_name()?.to_str()?,
        "wine" | "wine64" | "wine-preloader" | "wine64-preloader" | "wine64.bin"
    ) {
        // Wine exposes the Windows executable as argv[0]. Ignore launcher arguments.
        let mut buf = [0; 4096];
        let n = fs::File::open(dir.join("cmdline"))
            .ok()?
            .read(&mut buf)
            .ok()?;
        let end = buf[..n].iter().position(|b| *b == 0)?;
        let arg = std::str::from_utf8(&buf[..end]).ok()?.trim_matches('"');
        if !arg.to_ascii_lowercase().ends_with(".exe") {
            return None;
        }
        matches(arg, extra)?
    } else {
        matches(path, extra)?
    };
    Some(Game { pid, name })
}

pub(super) fn running(current: Option<&Game>, extra: &str) -> Option<Game> {
    if let Some(game) = current
        && let Some(active) = inspect(&Path::new("/proc").join(game.pid.to_string()), extra)
    {
        return Some(active);
    }
    fs::read_dir("/proc")
        .ok()?
        .flatten()
        .find_map(|entry| inspect(&entry.path(), extra))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn native_proton_and_custom_games() {
        assert_eq!(
            matches("/games/steamapps/common/Example/bin/game", "").as_deref(),
            Some("game")
        );
        assert_eq!(
            matches(
                r"Z:\games\steamapps\common\Overwatch\_retail_\Overwatch.exe",
                ""
            )
            .as_deref(),
            Some("Overwatch.exe")
        );
        assert_eq!(
            matches("/opt/My Game/play", " Other.exe, PLAY ").as_deref(),
            Some("play")
        );
        for path in [
            "/usr/bin/steam",
            "/opt/game",
            "/steamapps/common/Proton 10/files/bin/wine64",
            "/steamapps/common/SteamLinuxRuntime_sniper/pressure-vessel",
            "/steamapps/common/G/bin/CrashHandler.exe",
            "/steamapps/common/G/launcher.exe",
            "/steamapps/common/wallpaper_engine/wallpaper64.exe",
        ] {
            assert_eq!(matches(path, ""), None, "{path}");
        }
    }

    #[test]
    fn wine_uses_only_the_executable() {
        let temp = tempfile::tempdir().unwrap();
        let dir = temp.path().join("42");
        fs::create_dir(&dir).unwrap();
        std::os::unix::fs::symlink("/usr/bin/wine64-preloader", dir.join("exe")).unwrap();
        fs::write(
            dir.join("cmdline"),
            b"launcher.exe\0/game/steamapps/common/G/foo.exe\0",
        )
        .unwrap();
        assert_eq!(inspect(&dir, ""), None);
        fs::write(
            dir.join("cmdline"),
            b"/game/steamapps/common/G/foo.exe\0args\0",
        )
        .unwrap();
        assert_eq!(inspect(&dir, "").unwrap().name, "foo.exe");
    }
}
