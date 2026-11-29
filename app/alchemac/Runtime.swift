import Foundation

enum AlchemacRuntime {
    static var root: URL { Bundle.main.bundleURL.appendingPathComponent("Contents/SharedSupport/runtime", isDirectory: true) }
    static var appVersion: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "?" }
    /// Builds made for this Mac only; release builds leave the key out.
    static var isDevelopment: Bool { Bundle.main.object(forInfoDictionaryKey: "AlchemacDevelopmentBuild") as? Bool ?? false }
    /// Alchemac's own license and every bundled component's license and notice.
    static var licenses: URL { Bundle.main.resourceURL!.appendingPathComponent("Licenses", isDirectory: true) }
    static var buildID: String {
        (try? String(contentsOf: root.appendingPathComponent("BUILD-ID"), encoding: .utf8))?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? "알 수 없음"
    }

    static func configure(_ process: Process, launcher: Launcher, store: LauncherStore, runtime: URL = root, resources: URL? = nil) throws {
        let exe = try store.executable(launcher)
        guard FileManager.default.fileExists(atPath: exe.path) else {
            throw AlchemacError.message("등록된 실행 파일을 찾을 수 없습니다. 프로그램 폴더를 확인해 주세요.")
        }
        // A program imported with an add-on runs only with that recipe's settings.
        var settings: [String: String] = [:]
        if let id = launcher.addon {
            guard let addon = store.addon(id) else {
                throw AlchemacError.message("‘\(launcher.name)’은(는) ‘\(id)’ 애드온 설정으로 실행해야 합니다. 애드온 메뉴에서 애드온을 설치해 주세요.")
            }
            settings = addon.launchEnvironment
        }
        try prepare(process, session: "alchemac-" + launcher.id, target: try store.windowsExecutable(launcher),
                    workdir: try store.game(launcher), prefix: try store.prefix(launcher), logs: launcher.id,
                    settings: settings, mode: launcher.scaled ? "--launch-scaled" : "--launch",
                    // A size set by hand in launchers.json wins; otherwise the environment's display choice decides.
                    displayMode: try launcher.displayMode ?? store.environmentDisplayMode(prefix: store.prefix(launcher)),
                    store: store, runtime: runtime, resources: resources)
    }

    /// Imports a .reg file into a Wine prefix of this library with Wine's regedit.
    static func configureRegistry(_ process: Process, prefix: URL, script: URL, store: LauncherStore, runtime: URL = root, resources: URL? = nil) throws {
        guard store.contains(prefix), !script.path.contains("\"") else { throw AlchemacError.message("설정 파일을 적용할 수 없습니다.") }
        try prepare(process, session: "alchemac-registry", target: "regedit.exe /S \"" + windows(script) + "\"",
                    workdir: prefix.appendingPathComponent("drive_c", isDirectory: true), prefix: prefix, logs: "registry",
                    settings: [:], mode: "--command", store: store, runtime: runtime, resources: resources)
    }

    /// Runs an installer from wherever it was downloaded; `environment` (nil: shared) receives the install.
    static func configureInstaller(_ process: Process, setup: URL, environment: String? = nil, store: LauncherStore, runtime: URL = root, resources: URL? = nil) throws {
        let file = setup.standardizedFileURL
        guard file.pathExtension.lowercased() == "exe", !file.path.contains("\""),
              FileManager.default.fileExists(atPath: file.path) else {
            throw AlchemacError.message("설치 파일(.exe)을 선택해 주세요.")
        }
        guard environment.map(Launcher.validEnvironment) ?? true else { throw AlchemacError.message("Wine 환경 이름이 올바르지 않습니다.") }
        try prepare(process, session: "alchemac-setup", target: windows(file), workdir: file.deletingLastPathComponent(),
                    prefix: store.prefix(environment: environment), logs: "setup", settings: [:], mode: "--setup",
                    store: store, runtime: runtime, resources: resources)
    }

    /// Runs another EXE, such as a patch or a tool for the program, in that program's Wine environment.
    static func configureTool(_ process: Process, tool: URL, for launcher: Launcher, store: LauncherStore, runtime: URL = root, resources: URL? = nil) throws {
        let file = tool.standardizedFileURL
        guard file.pathExtension.lowercased() == "exe", !file.path.contains("\""),
              FileManager.default.fileExists(atPath: file.path) else {
            throw AlchemacError.message("실행할 Windows 프로그램(.exe)을 선택해 주세요.")
        }
        try prepare(process, session: "alchemac-" + launcher.id, target: windows(file), workdir: file.deletingLastPathComponent(),
                    prefix: try store.prefix(launcher), logs: launcher.id,
                    settings: launcher.addon.flatMap(store.addon)?.launchEnvironment ?? [:], mode: "--setup",
                    store: store, runtime: runtime, resources: resources)
    }

    /// Runs another EXE inside the program's running session, which `session-attach` joins.
    static func configureAttachedTool(_ process: Process, tool: URL, for launcher: Launcher, store: LauncherStore, runtime: URL = root, resources: URL? = nil) throws {
        try configureTool(process, tool: tool, for: launcher, store: store, runtime: runtime, resources: resources)
        let assets = resources ?? runtime.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Resources")
        let script = assets.appendingPathComponent("session-attach")
        guard FileManager.default.isExecutableFile(atPath: script.path) else {
            throw AlchemacError.message("앱의 런타임이 누락됐습니다. 앱을 다시 설치해 주세요.")
        }
        process.executableURL = script
    }

    /// Runs a program's registered Windows uninstaller in the program's own environment.
    static func configureUninstall(_ process: Process, launcher: Launcher, command: String, store: LauncherStore, runtime: URL = root, resources: URL? = nil) throws {
        guard launcher.kind == .installed, !command.isEmpty, command.count <= 2048,
              !command.unicodeScalars.contains(where: { $0.properties.generalCategory == .control }) else {
            throw AlchemacError.message("제거 명령을 실행할 수 없습니다.")
        }
        let prefix = try store.prefix(launcher)
        try prepare(process, session: "alchemac-" + launcher.id, target: command, workdir: prefix.appendingPathComponent("drive_c", isDirectory: true),
                    prefix: prefix, logs: launcher.id, settings: [:], mode: "--command", store: store, runtime: runtime, resources: resources)
    }

    private static func prepare(_ process: Process, session: String, target: String, workdir: URL, prefix: URL, logs name: String,
                                settings: [String: String], mode: String = "--launch", displayMode: String? = nil, store: LauncherStore, runtime: URL, resources: URL?) throws {
        let fm = FileManager.default
        let script = runtime.appendingPathComponent("scripts/standalone-run")
        let assets = resources ?? runtime.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Resources")
        let profile = assets.appendingPathComponent("prefix-profile.exe")
        let font = assets.appendingPathComponent("Fonts/NanumGothic-Regular.ttf")
        try store.requireLocal(store.support)
        try store.requireLocal(prefix)
        guard fm.isExecutableFile(atPath: script.path), fm.fileExists(atPath: runtime.appendingPathComponent("BUILD-ID").path) else {
            throw AlchemacError.message("앱의 런타임이 누락됐습니다. 앱을 다시 설치해 주세요.")
        }
        guard fm.fileExists(atPath: profile.path), fm.fileExists(atPath: font.path) else {
            throw AlchemacError.message("한글 글꼴 준비 파일이 누락됐습니다. 앱을 다시 설치해 주세요.")
        }
        // No filesystem change here: the caller may still refuse a busy environment. `beforeLaunch` does the rest.
        let logs = store.logs.appendingPathComponent(name, isDirectory: true)
        process.executableURL = script
        // Prepare this locked prefix, then start the program as a child.
        // standalone-run waits for the whole Wine session, not just this helper.
        process.arguments = [session, profile.path, mode, windows(font), target]
        if let displayMode {
            guard DisplayModeSpec.parse(displayMode) != nil else { throw AlchemacError.message("화면 모드 설정이 올바르지 않습니다. 예: 1960x1274") }
            process.arguments! += ["--display-mode", displayMode]
        }
        // A new environment has no drive_c yet; the launch directory must exist, HADRON_WORKDIR may still name it.
        process.currentDirectoryURL = fm.fileExists(atPath: workdir.path) ? workdir : prefix.deletingLastPathComponent()
        // No inherited host tokens, Wine/CrossOver state, DYLD injection or shell evaluation.
        var environment = [
            "HOME": fm.homeDirectoryForCurrentUser.path, "USER": NSUserName(),
            "PATH": "/usr/bin:/bin:/usr/sbin:/sbin", "TMPDIR": NSTemporaryDirectory(),
            "LANG": "ko_KR.UTF-8", "LC_ALL": "ko_KR.UTF-8", "WINEDEBUG": "-all",
            "WINEPREFIX": prefix.path, "HADRON_SUPPORT": store.support.path,
            "HADRON_LOGS": logs.path, "HADRON_WORKDIR": workdir.path, "HADRON_APP_NAME": "Alchemac Runtime"
        ]
        // Add-on settings are limited to Addon.allowedEnvironment, shaped by Addon.allowedValue (also for add-ons installed by older versions) and never replace Alchemac's own keys.
        for (key, value) in settings where Addon.allowedEnvironment.contains(key) && Addon.allowedValue(key, value) && environment[key] == nil { environment[key] = value }
        process.environment = environment
    }

    /// Filesystem work a configured process needs, run by the session controller only after it has accepted
    /// the launch (the Wine environment is not busy). mtld3d's d3d9.dll in the prefix is refreshed by
    /// prefix-profile.exe in the same run, after the runtime's own migration.
    static func beforeLaunch(_ process: Process) throws {
        guard let prefixPath = process.environment?["WINEPREFIX"], let logsPath = process.environment?["HADRON_LOGS"] else { return }
        let fm = FileManager.default
        let prefix = URL(fileURLWithPath: prefixPath)
        // standalone-run creates an absent prefix next to itself, so its parent must exist.
        try fm.createDirectory(at: prefix.deletingLastPathComponent(), withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        try fm.createDirectory(at: URL(fileURLWithPath: logsPath, isDirectory: true), withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
        markGameBundles(process: process)
    }

    // MARK: Game Mode

    private static let lsregister = "/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"

    /// The Dock bundles `play` writes for this environment: `<scope>/apps/<id>/<name>.app`.
    static func gameBundles(process: Process) -> [URL] {
        guard let support = process.environment?["HADRON_SUPPORT"], let prefix = process.environment?["WINEPREFIX"],
              let scope = OrphanSessions.scopeDirectory(support: URL(fileURLWithPath: support, isDirectory: true), prefix: URL(fileURLWithPath: prefix, isDirectory: true)) else { return [] }
        let fm = FileManager.default
        let apps = scope.appendingPathComponent("apps", isDirectory: true)
        var found: [URL] = []
        for id in (try? fm.contentsOfDirectory(atPath: apps.path)) ?? [] {
            let folder = apps.appendingPathComponent(id, isDirectory: true)
            for name in (try? fm.contentsOfDirectory(atPath: folder.path)) ?? [] where name.hasSuffix(".app") {
                found.append(folder.appendingPathComponent(name, isDirectory: true))
            }
        }
        return found
    }

    /// Adds the games category to one bundle's Info.plist and registers the bundle with LaunchServices. Only files inside
    /// `scope` are touched, and no path component below it may be a link. Returns whether the plist was changed.
    @discardableResult
    static func markAsGame(bundle: URL, scope: URL) -> Bool {
        func isPlain(_ path: String, directory: Bool) -> Bool {
            var info = stat()
            guard lstat(path, &info) == 0 else { return false }
            return directory ? (info.st_mode & S_IFMT) == S_IFDIR : (info.st_mode & S_IFMT) == S_IFREG
        }
        guard let root = realpath(scope.path, nil) else { return false }
        defer { free(root) }
        let rootPath = String(cString: root)
        let plist = bundle.appendingPathComponent("Contents/Info.plist")
        // standardizedFileURL would shorten /private/var and /private/tmp, so resolve the parent folders with realpath.
        guard let parent = realpath(plist.deletingLastPathComponent().path, nil) else { return false }
        defer { free(parent) }
        let parts = String(cString: parent) + "/" + plist.lastPathComponent
        guard parts.hasPrefix(rootPath + "/") else { return false }
        // Every folder between the scope and the file, then the file, must be real (not a link).
        var walk = rootPath
        let relative = parts.dropFirst(rootPath.count + 1).split(separator: "/").map(String.init)
        for (index, part) in relative.enumerated() {
            walk += "/" + part
            guard isPlain(walk, directory: index < relative.count - 1) else { return false }
        }
        guard let data = FileManager.default.contents(atPath: plist.path) else { return false }
        guard case .changed(let output) = GameModeCategory.updated(plist: data) else { return false }
        let mode = (try? FileManager.default.attributesOfItem(atPath: plist.path)[.posixPermissions] as? Int) ?? 0o644
        do { try output.write(to: plist, options: .atomic) } catch { return false }
        try? FileManager.default.setAttributes([.posixPermissions: mode], ofItemAtPath: plist.path)
        // Best effort: a failed registration only means Game Mode starts with the next launch.
        let register = Process()
        register.executableURL = URL(fileURLWithPath: lsregister)
        register.arguments = ["-f", bundle.path]
        register.standardOutput = FileHandle.nullDevice
        register.standardError = FileHandle.nullDevice
        do { try register.run(); register.waitUntilExit() } catch { NSLog("Alchemac: lsregister failed: \(error)") }
        return true
    }

    /// Before the launch: bundles an earlier run left behind get the category at once.
    static func markGameBundles(process: Process) {
        guard let support = process.environment?["HADRON_SUPPORT"], let prefix = process.environment?["WINEPREFIX"],
              let scope = OrphanSessions.scopeDirectory(support: URL(fileURLWithPath: support, isDirectory: true), prefix: URL(fileURLWithPath: prefix, isDirectory: true)) else { return }
        for bundle in gameBundles(process: process) { markAsGame(bundle: bundle, scope: scope) }
    }

    /// After the start: `play` writes the bundle on the first run (or after a runtime change), so look again for a while.
    /// A change made this late only reaches the next launch, since the game window already exists.
    static func markGameBundlesLater(process: Process, seconds: Int) {
        DispatchQueue.global(qos: .utility).async {
            for _ in 0..<(seconds * 2) {
                Thread.sleep(forTimeInterval: 0.5)
                guard process.isRunning else { return }
                markGameBundles(process: process)
            }
        }
    }

    static func windows(_ path: URL) -> String { "Z:" + path.path.replacingOccurrences(of: "/", with: "\\") }
}
