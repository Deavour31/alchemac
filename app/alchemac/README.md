# Alchemac

[한국어](#한국어-안내) · [English](#english)

## 한국어 안내

Alchemac은 Apple silicon Mac에서 수정하지 않은 Windows 프로그램을 실행하는 앱입니다. Rosetta 2를 쓰지 않습니다. Hadron 런타임을 바탕으로 합니다. Windows 기능은 Wine이, x86/x64 코드 번역은 FEX가, Direct3D 11을 Metal로 바꾸는 일은 DXMT가 맡습니다. Alchemac을 열기만 해서는 Wine이 시작하지 않습니다. 프로그램은 직접 고를 때만 실행됩니다.

상태: 시험판(0.5). 프로그램마다 Wine에서 동작이 다릅니다. 특정 프로그램이 동작한다고 보장하지 않습니다.

### 필요한 것

- Apple silicon(M1 이상) Mac
- macOS 27 이상
- 앱용 디스크 공간 약 1.2 GB와 프로그램용 공간

### 설치

1. [최신 릴리스](https://github.com/Deavour31/alchemac/releases/latest)에서 `Alchemac-<버전>.dmg`를 받으세요.
2. DMG를 열고 Alchemac을 응용 프로그램 폴더로 끌어 놓으세요.
3. Apple 공증을 받지 않은 앱이라 첫 실행이 막힙니다. 한 번 연 뒤 **시스템 설정 ▸ 개인정보 보호 및 보안**에서 Alchemac 옆의 **그래도 열기**를 누르세요. 그다음부터는 바로 열립니다.

### 사용법

- **설치 파일 실행:** Windows 설치 파일(EXE)을 실행합니다. 설치가 끝나면 새로 설치된 프로그램을 등록할지 묻습니다.
- **프로그램 등록:** 설치가 필요 없는 EXE를 등록합니다. 프로그램 폴더를 보관함으로 복사합니다. 원본은 바꾸지 않습니다.
- **실행:** 목록에서 프로그램을 두 번 클릭하거나 ⌘R을 누르세요. 오른쪽 클릭 메뉴에서 다른 작업을 고를 수 있습니다.
- **Wine 환경:** 프로그램들은 기본으로 하나의 Wine 환경을 같이 씁니다. 프로그램에 전용 환경을 줄 수도 있습니다. 서로 다른 환경은 동시에 실행할 수 있습니다.
- **화면 설정:** Wine 환경마다 고릅니다. 같은 환경의 모든 프로그램에 적용됩니다. 선택지는 Mac 화면에 맞춰 만들어집니다.

| 선택지 | 특징 |
|---|---|
| 기본 | Retina를 쓰지 않습니다. |
| 선명한 화면(Retina 원본) | 화면의 원래 해상도로 그립니다. 가장 선명하고 가장 무겁습니다. |
| 고화질·균형 N배 | 게임을 더 작은 해상도로 그린 뒤 Apple MetalFX로 Retina 크기로 키웁니다. 배율이 작을수록 선명하고 무겁습니다. 글자와 UI 크기는 같습니다. |
| 성능 우선 2배 | 가장 가볍습니다. 글자가 가장 부드럽습니다. |

  MetalFX 업스케일은 Direct3D 11 게임에만 적용됩니다. 프로그램 하나만 너무 작게 보이면 오른쪽 클릭 메뉴의 **크기 보정**을 켜세요.
- **애드온:** 특정 프로그램에 필요한 설정을 담은 `.alchemacaddon` 폴더입니다. **애드온** 메뉴에서 설치한 뒤 프로그램을 등록하면 자동으로 적용됩니다. 애드온에는 코드가 들어 있지 않습니다.

### 업데이트

- Alchemac은 앱을 열면 GitHub에서 새 버전을 확인합니다. 확인은 하루에 한 번까지만 합니다. **Alchemac ▸ 업데이트 확인…**으로 바로 확인할 수 있습니다. 자동 확인은 설정 창(⌘,)에서 끕니다.
- 바뀐 파일만 받습니다. 모든 업데이트는 서명과 파일 목록을 확인한 뒤에만 설치합니다.
- 프로그램이 실행 중이면 업데이트하지 않습니다. 이전 앱은 휴지통으로 옮깁니다.

### 저장 위치

- 보관함(프로그램, Wine 환경): `~/Library/Application Support/Alchemac/`
- 로그: `~/Library/Logs/Alchemac/`. 로그에는 개인 정보가 있을 수 있습니다. 다른 사람에게 보내기 전에 확인하세요.
- 삭제한 파일은 휴지통으로 옮깁니다.
- Windows 프로그램은 `Z:` 드라이브로 Mac 파일을 읽고 쓸 수 있습니다. 믿을 수 있는 프로그램만 실행하세요.

### 라이선스

Alchemac 코드는 MIT 라이선스입니다. 앱에는 Hadron 런타임과 Wine, FEX, DXMT, Mesa, FFmpeg, Wine Mono가 들어 있고, 각각 자체 라이선스를 따릅니다. 모든 라이선스 문서는 앱의 **도움말 ▸ 오픈소스 라이선스**에 있습니다. Alchemac은 독립 프로젝트입니다. Hadron, Wine 프로젝트, CodeWeavers, Microsoft, Apple과 관계가 없습니다. Windows 프로그램과 게임은 포함하지 않습니다.

---

## English

Alchemac runs unmodified Windows applications on Apple Silicon Macs without
Rosetta 2. It is a front end for the Hadron runtime: Wine for the Windows API,
FEX for x86/x64 code and DXMT for Direct3D 11 on Metal. Opening Alchemac never
starts Wine; programs run only when you choose them.

Status: pre-release (0.5). Every program behaves differently under Wine;
nothing here guarantees that a given program works.

## Requirements

- A Mac with Apple silicon (M1 or later)
- macOS 27 or later
- About 1.2 GB of disk space for the app, plus your programs

## Install

1. Open `Alchemac-<version>.dmg` and drag Alchemac into Applications.
2. Alchemac is not notarized by Apple, so the first launch is blocked.
   Open it once, then go to **System Settings ▸ Privacy & Security** and click
   **Open Anyway** next to the Alchemac message. Later launches open normally.

## Use

- **설치 파일 실행 (Run installer)**: runs a Windows setup EXE. Programs it
  installs are offered for registration when it finishes.
- **프로그램 등록 (Register program)**: registers an EXE that needs no installer.
  The folder is copied into the library; the original is never modified.
- **Wine 환경 (Wine environment)**: programs share one environment unless you
  give a program its own. Different environments can run at the same time.
- **화면 설정 (Display)**: per environment, for every program in it. 선명한 화면 (Retina 원본)
  draws at the screen's native resolution. 고화질/균형 N배 draws at a smaller desktop of the same shape,
  lowers the DPI by the same ratio so sizes stay, and scales the frame back to the Retina size with
  Apple MetalFX; the scales offered are built from the Mac's screen. 성능 우선 2배 draws at point size
  and scales by 2. MetalFX upscaling applies to Direct3D 11 games only. "크기 보정" scales a single
  program that draws too small.
- **애드온 (Add-ons)**: `.alchemacaddon` folders that describe settings a specific
  program needs. Install one from the 애드온 menu, then register the program; the
  add-on is applied automatically. Add-ons contain no code (see below).

The interface is in Korean for now.

## Add-on format

An add-on is a folder named `<Name>.alchemacaddon` with an `addon.json` and an
optional `README.md` and `LICENSE`. Nothing else in the folder is installed.

```json
{
  "schema": 1,
  "id": "example",
  "name": "Example Game",
  "version": "1.0.0",
  "summary": "Optional one-line description.",
  "detect": { "executable": "Launcher.exe", "siblings": ["Game_Data"] },
  "import": { "exclude": ["account.txt", "logs", "*.log", ".*"] },
  "environment": { "mode": "private" },
  "launch": { "env": { "WINEDLLOVERRIDES": "d3dcompiler_47=n" }, "englishInput": true }
}
```

- `detect`: the EXE the user selects, and files or folders that must sit next to it.
- `import.exclude`: names left out when the program folder is copied (`name`,
  `*.ext`, or `.*` for hidden files).
- `environment.mode`: `private` gives the program its own Wine environment;
  `shared` uses the default one.
- `launch.env`: only `WINEDLLOVERRIDES`, `DOTNET_BUNDLE_EXTRACT_BASE_DIR`,
  `DXMT_CONFIG`, `MTLD3D_CONFIG`, `MTL_HUD_ENABLED` and the `HADRON_*` options
  listed in `Addon.swift` are accepted, and each value must have the shape
  `Addon.allowedValue` expects for its key (for example `HADRON_MEM_LIMIT_GB`
  is a plain number, `*_CONFIG` has no `log.`/`debug.` keys or paths).
- `launch.englishInput`: select an English keyboard layout before starting.

## Storage

- Library: `~/Library/Application Support/Alchemac/`
- Logs: `~/Library/Logs/Alchemac/`. Logs can contain personal data; redact them
  before sharing.
- Deleting moves files to the Trash.
- Each Wine environment runs from a private copy of the bundled runtime. Before a
  new session starts, the copy is checked against the signed app (entry list, sizes,
  change times, host scripts byte for byte); a changed copy is deleted and recreated.

## Building from source

`scripts/build-alchemac-app.py [--release]` builds the app (and with `--release`
the DMG). It needs Xcode command line tools, an llvm-mingw toolchain for the
small Windows helper, and a Hadron runtime built from Hadron 0.3.0
(commit `2faae2af7dbcd0b6448bea5c86c20c33548a792c`) with the patches in
`hadron/`, then patched with `tools/runtime/patch-locale-nls.py <runtime> <new-runtime>`
(Korean calendar era name in Wine's locale data). mtld3d's native `d3d9.dll` files (ARM64X and 32-bit) are rebuilt with the
patches `hadron/patches/mtld3d/0004-…`–`0006-…` (fixes needed by WPF hardware rendering) and `0007-…` (links the 32-bit one against llvm-mingw's CRT instead of the MSVC CRT) using
`tools/runtime/build-mtld3d-d3d9.sh` (no Wine tree needed) and installed with
`tools/runtime/patch-mtld3d-d3d9.py [--i386 <i386-d3d9.dll>] <runtime> <new-runtime> d3d9.dll <patch>...`. Wine's `win32u.so`
is rebuilt with `hadron/patches/wine/0030-…` (a window that a `WH_CBT` hook turns into a child is reparented
like on Windows) and installed with `tools/runtime/patch-wine-unix-lib.py <runtime> <new-runtime> win32u.so <patch>...`. See `hadron/README.md`. Place `wine-mono-11.3.0-x86.msi` (from
https://dl.winehq.org/wine/wine-mono/11.3.0/) and its `COPYING` in `work/wine-mono/`.

Before every launch the Windows helper (`prefix-profile.c`) prepares the environment's prefix:
Korean font fallbacks (GDI substitutes/links and DirectWrite replacements, only where
the font is absent and no entry exists). WPF hardware rendering is on by default again: 0.5.7 set
`Avalon.Graphics\DisableHWAcceleration=1`, and the helper removes that value once per environment
(marker `HKCU\Software\Alchemac\WpfHardwareRestored`) if it is still 1; a value set later is kept.

If the environment has no `Internet Settings\Connections\DefaultConnectionSettings` value, the helper writes a direct-connection one (proxy auto-detect off). Wine derives the WPAD host from the Mac's `<name>.local` host name, and on some networks `wpad.local` accepts the connection but never answers, which stalls the first .NET/WinHTTP request for 60 s; Windows does not search WPAD under `.local`. An existing value, such as a proxy the user configured, is left alone.

A Wine environment receives mtld3d's `d3d9.dll` only when it is created. On every run except `--check` the
helper (`refresh_d3d9` in `prefix-profile.c`, after the runtime's own migration and before the target starts)
replaces that file in `C:\windows\system32` (aarch64) and `C:\windows\syswow64` (i386) with the one in
`..\SharedSupport\runtime\dist\lib\hadron\d3d9` of the app, when it differs. Only a file that already contains
the "mtld3d" marker is replaced (copy to a temporary file, then `MoveFileEx`); Wine's builtin, a file a user put
there, or an absent file is never touched. Failures print `prefix-profile: d3d9 refresh failed (...)` and do not
stop the launch. The helper is an x86_64 PE, but x64 code on ARM64 Wine is not a WOW64 process, so
`system32` is not redirected for it.

The app also looks after leftovers: at launch it offers to stop Wine sessions an earlier run left behind (the
supervisor holds the environment's session lock; see `OrphanSessions` in `Maintenance.swift`), cleans stale
staging folders and old private runtime copies in the background (`StartupCleanup`), and "Wine 환경 > 환경 백업 정리…"
keeps only the newest migration snapshot of each environment (`Backups`).

## Updates

Alchemac checks GitHub for a newer release about once a day (the request is visible to GitHub) and offers it in a
dialog; **Alchemac ▸ 업데이트 확인…** checks on demand, and the automatic check is turned off in the settings window (⌘,). When the
installed build is covered by a delta, only the changed files are downloaded (usually a few MB instead of the whole
~1.2 GB disk image). Every update is verified before it replaces the app: the release's `update.json` must carry a
valid Ed25519 signature from the release signing key, and each file of the prepared copy must match the signed
manifest's SHA-256, followed by `codesign --verify`. The old app is kept in the Trash until the next launch. Updates
are never applied while programs are running, and an app that cannot replace itself where it is (for example opened
from the disk image) is pointed to the release page instead. `scripts/make-update-feed.py` builds the feed and
`tools/app/update-sign.swift` is the signing tool.

## License

Alchemac's own code is MIT licensed (`LICENSE`). The app bundles the Hadron
runtime (BSD-3-Clause, © 2026 David Andrews) and the components it contains,
including Wine (LGPL-2.1), FEX (MIT), DXMT, Mesa and FFmpeg, and Wine Mono, each
under its own license. All license texts are in the app under **도움말 ▸ 오픈소스 라이선스**.
Changes Alchemac makes to Hadron and FEX are published in `hadron/`.

Alchemac is an independent project. It is not affiliated with or endorsed by
Hadron, the Wine project, CodeWeavers, Microsoft or Apple. Windows programs and
games are not included and keep their own licenses.
