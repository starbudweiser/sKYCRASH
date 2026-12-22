// pex (cecell, https://github.com/cecell/skqe-papyrus-tools, GPL-3.0-only) : décompilateur et auditeur de scripts
// Papyrus. Outil FACULTATIF, programme séparé appelé en sous-processus : aucune ligne de son code n'est reprise ici.
// Téléchargé sur accord de l'utilisateur depuis les releases GitHub, empreinte SHA-256 vérifiée contre SHA256SUMS.txt
// de la même release ET contre l'empreinte connue de cette version. Installé dans le dossier des données de l'appli.

import CryptoKit
import Foundation

public enum PexTool {
    public static let version = "0.99"
    public static let repoURL = "https://github.com/cecell/skqe-papyrus-tools"
    static let zipName = "pex-0.99-macos-arm64.zip"
    /// Empreinte du zip publiée dans SHA256SUMS.txt de la release v0.99 (vérifiée le 22/12/2026).
    static let knownZipSHA = "1554216308e3631ec47f78e1440a373c556a860c5c112cd3c4239edc4cf2626c"
    static var releaseBase: String { "\(repoURL)/releases/download/v\(version)/" }

    /// Dossier d'installation : <données de l'appli>/tools/pex (SKYCRASH_PEX_DIR pour les essais).
    public static var installDir: String {
        if let o = ProcessInfo.processInfo.environment["SKYCRASH_PEX_DIR"], !o.isEmpty { return o }
        return PyFS.join(AppPaths.appDir, "tools/pex")
    }
    /// Cache des sources décompilées et des audits (archives entières, par empreinte de chemin, taille et date).
    public static var cacheDir: String { PyFS.join(installDir, "cache") }

    /// Exécutable installé, ou nil (sKYCRASH fonctionne alors comme avant, sans source ni audit).
    public static var executable: String? {
        let p = PyFS.join(installDir, "pex")
        return FileManager.default.isExecutableFile(atPath: p) ? p : nil
    }
    public static var isInstalled: Bool { executable != nil }

    public enum Failure: Error, CustomStringConvertible {
        case download(String), checksum, unpack(String), run(String)
        public var description: String {
            switch self {
            case .download(let m): return L("Téléchargement impossible : {m}", ["m": m])
            case .checksum: return L("L'empreinte du fichier téléchargé ne correspond pas à celle publiée : fichier rejeté.")
            case .unpack(let m): return L("Décompression impossible : {m}", ["m": m])
            case .run(let m): return m
            }
        }
    }

    public static func sha256(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }

    /// Empreinte de `file` dans un SHA256SUMS.txt (« <hex>  <nom> » par ligne).
    public static func publishedSHA(_ sums: String, file: String) -> String? {
        for line in sums.split(whereSeparator: \.isNewline) {
            let parts = line.split(separator: " ", omittingEmptySubsequences: true)
            if parts.count >= 2, parts.last.map({ $0.trimmingCharacters(in: CharacterSet(charactersIn: "*")) }) == file {
                return String(parts[0]).lowercased()
            }
        }
        return nil
    }

    /// Le zip est-il celui de la release ? Il doit avoir l'empreinte publiée, et celle-ci doit être l'empreinte connue.
    public static func verify(zip: Data, sums: String) -> Bool {
        guard let published = publishedSHA(sums, file: zipName) else { return false }
        return published == knownZipSHA && sha256(zip) == published
    }

    /// Télécharge, vérifie puis installe pex. `progress` reçoit 0…1 (thread quelconque).
    public static func install(progress: @escaping @Sendable (Double) -> Void = { _ in }) async throws {
        func get(_ url: String) async throws -> Data {
            do {
                let (data, resp) = try await URLSession.shared.data(from: URL(string: url)!)
                guard let h = resp as? HTTPURLResponse, h.statusCode == 200 else {
                    throw Failure.download("HTTP \((resp as? HTTPURLResponse)?.statusCode ?? 0)")
                }
                return data
            } catch let f as Failure { throw f } catch { throw Failure.download(error.localizedDescription) }
        }
        progress(0.05)
        let sums = String(decoding: try await get(releaseBase + "SHA256SUMS.txt"), as: UTF8.self)
        progress(0.15)
        let zip = try await get(releaseBase + zipName)
        progress(0.8)
        guard verify(zip: zip, sums: sums) else { throw Failure.checksum }
        try unpack(zip)
        progress(1)
    }

    /// Installe pex depuis un zip déjà vérifié : décompression à part, puis remplacement de l'installation.
    static func unpack(_ zip: Data) throws {
        let fm = FileManager.default
        let work = PyFS.join(NSTemporaryDirectory(), "skycrash-pex-" + UUID().uuidString)
        defer { try? fm.removeItem(atPath: work) }
        try fm.createDirectory(atPath: work, withIntermediateDirectories: true)
        let zpath = PyFS.join(work, zipName)
        try zip.write(to: URL(fileURLWithPath: zpath))
        let out = PyFS.join(work, "x")
        let r = runProcess("/usr/bin/ditto", ["-x", "-k", zpath, out], timeout: 60)
        guard r.status == 0 else { throw Failure.unpack(r.stderr.pyPrefix(200)) }
        guard let bin = findFile(named: "pex", under: out) else { throw Failure.unpack(L("exécutable absent du zip")) }
        let dir = PyFS.dirname(bin)
        try? fm.removeItem(atPath: installDir)
        try fm.createDirectory(atPath: installDir, withIntermediateDirectories: true)
        for name in ["pex", "LICENSE", "README.md", "THIRD_PARTY_NOTICES.md", "LICENSES"] {
            let src = PyFS.join(dir, name)
            if fm.fileExists(atPath: src) { try fm.copyItem(atPath: src, toPath: PyFS.join(installDir, name)) }
        }
        let exe = PyFS.join(installDir, "pex")
        try fm.setAttributes([.posixPermissions: 0o755], ofItemAtPath: exe)
        _ = runProcess("/usr/bin/xattr", ["-d", "com.apple.quarantine", exe], timeout: 10)
    }

    static func findFile(named name: String, under root: String) -> String? {
        guard let e = FileManager.default.enumerator(atPath: root) else { return nil }
        for case let rel as String in e where PyFS.basename(rel) == name { return PyFS.join(root, rel) }
        return nil
    }

    /// Retire pex et son cache (les fichiers du jeu ne sont jamais touchés).
    public static func remove() {
        try? FileManager.default.removeItem(atPath: installDir)
    }

    // MARK: sous-processus

    public struct Output { public var status: Int32; public var stdout: String; public var stderr: String }

    /// Lance `exe args` sans shell, sortie lue en continu (pas de blocage sur un gros audit), arrêt après `timeout` s.
    public static func runProcess(_ exe: String, _ args: [String], timeout: TimeInterval = 120) -> Output {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: exe)
        p.arguments = args
        let out = Pipe(), err = Pipe()
        p.standardOutput = out
        p.standardError = err
        p.standardInput = FileHandle.nullDevice
        let lock = NSLock()
        var o = Data(), e = Data()
        out.fileHandleForReading.readabilityHandler = { h in let d = h.availableData; lock.lock(); o.append(d); lock.unlock() }
        err.fileHandleForReading.readabilityHandler = { h in let d = h.availableData; lock.lock(); e.append(d); lock.unlock() }
        do { try p.run() } catch {
            return Output(status: -1, stdout: "", stderr: error.localizedDescription)
        }
        let deadline = Date().addingTimeInterval(timeout)
        while p.isRunning && Date() < deadline { Thread.sleep(forTimeInterval: 0.02) }
        if p.isRunning { p.terminate(); p.waitUntilExit() }
        out.fileHandleForReading.readabilityHandler = nil
        err.fileHandleForReading.readabilityHandler = nil
        let restO = out.fileHandleForReading.readDataToEndOfFile(), restE = err.fileHandleForReading.readDataToEndOfFile()
        lock.lock(); o.append(restO); e.append(restE); lock.unlock()
        return Output(status: p.terminationStatus, stdout: String(decoding: o, as: UTF8.self), stderr: String(decoding: e, as: UTF8.self))
    }
}
