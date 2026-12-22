// Preuves sur les scripts cités par les logs : source reconstruite par pex autour des fonctions citées, et risques
// relevés par `pex audit` (niveau « warning » et au-dessus). Rien sans pex ni dossier du jeu ; lecture seule du jeu.
// Les archives BSA sont décompilées et auditées en entier une fois, puis gardées en cache (clé : chemin, taille, date).

import CryptoKit
import Foundation

public struct PexWarning: Equatable {
    public var object: String
    public var function: String
    public var line: Int
    public var severity: String
    public var rule: String
    public var message: String

    /// Libellé traduit de la règle (le message de pex reste en anglais).
    public var ruleLabel: String {
        switch rule {
        case "loop-no-exit": return L("Boucle sans fin")
        case "loop-polls-without-wait": return L("Boucle d'attente sans pause")
        case "loop-polls-unbounded": return L("Boucle d'attente sans limite")
        case "update-never-unregistered": return L("Minuterie jamais arrêtée")
        case "update-interval-too-short": return L("Minuterie trop rapprochée")
        case "inventory-event-unfiltered": return L("Événement d'inventaire sans filtre")
        case "recursion-unconditional": return L("Appel récursif sans condition")
        case "none-deref-unchecked": return L("Appel possible sur un objet vide")
        case "array-none": return L("Tableau utilisé avant d'exister")
        case "array-index-off-by-one": return L("Tableau lu une case trop loin")
        case "gotostate-unknown": return L("Changement vers un état inconnu")
        case "condition-impossible": return L("Condition jamais vraie")
        case "condition-always-true": return L("Condition toujours vraie")
        case "code-unreachable": return L("Code jamais exécuté")
        case "property-unfilled": return L("Propriété jamais remplie")
        default: return rule
        }
    }
    public var isError: Bool { severity == "error" }
}

/// Bloc Function/Event de la source reconstruite (lignes comptées à partir de 0, fin incluse).
public struct SourceBlock: Equatable {
    public var name: String
    public var start: Int
    public var end: Int
}

public struct ScriptEvidence: Identifiable {
    public var id: String { name.lowercased() }
    public var name: String
    public var kind: ScriptQuery.Kind
    public var count: Int
    public var logLines: [String]
    /// Fonctions citées par les logs ou par l'audit, dans l'ordre.
    public var functions: [String]
    /// Fournisseur lu (fichier lâche de préférence : il l'emporte sur les archives), et nombre de fournisseurs.
    public var provider: ScriptProvider?
    public var providerCount: Int
    public var source: String?
    public var blocks: [SourceBlock] = []
    public var warnings: [PexWarning] = []
    /// Échec de pex pour ce script (message court), ou nil.
    public var error: String?

    public var lines: [String] { source.map { $0.components(separatedBy: "\n") } ?? [] }
    static let EXTENDS_RE = Rx(#"^\s*Scriptname\s+\w+\s+extends\s+(\w+)"#, i: true, m: true)
    /// Type dont dérive le script (« extends … » de la source reconstruite), ou nil.
    public var parentType: String? { source.flatMap { Self.EXTENDS_RE.search($0)?.group(1) } }
    /// Blocs des fonctions citées (insensible à la casse), dans l'ordre de la source.
    public var citedBlocks: [SourceBlock] {
        let want = Set(functions.map { $0.lowercased() })
        return blocks.filter { want.contains($0.name.lowercased()) }
    }
}

public enum ScriptEvidenceBuilder {
    static let BLOCK_RE = Rx(#"^\s*(?:[\w\[\]]+\s+)?(Function|Event)\s+(\w+)\s*\("#, i: true)
    static let END_RE = Rx(#"^\s*End(Function|Event)\b"#, i: true)
    static let NATIVE_RE = Rx(#"\)\s.*\bnative\b"#, i: true)

    /// Blocs Function/Event d'une source Papyrus (une fonction « native » tient sur une ligne).
    public static func blocks(_ source: String) -> [SourceBlock] {
        var out: [SourceBlock] = [], open: (String, Int)?
        for (i, l) in source.components(separatedBy: "\n").enumerated() {
            if open == nil, let m = BLOCK_RE.search(l) {
                if NATIVE_RE.test(l) { out.append(SourceBlock(name: m.group(2)!, start: i, end: i)) } else { open = (m.group(2)!, i) }
            } else if let o = open, END_RE.test(l) {
                out.append(SourceBlock(name: o.0, start: o.1, end: i))
                open = nil
            }
        }
        return out
    }

    /// Lignes JSON de `pex audit --json` → avertissements de niveau « warning » ou « error ».
    public static func parseAudit(_ jsonl: String) -> [PexWarning] {
        var out: [PexWarning] = []
        for line in jsonl.split(whereSeparator: \.isNewline) where line.hasPrefix("{") {
            guard let o = (try? JSONSerialization.jsonObject(with: Data(line.utf8))) as? [String: Any] else { continue }
            let sev = (o["severity"] as? String ?? "").lowercased()
            guard sev == "warning" || sev == "error" else { continue }
            out.append(PexWarning(object: o["object"] as? String ?? "", function: o["function"] as? String ?? "",
                                  line: o["line"] as? Int ?? 0, severity: sev, rule: o["rule"] as? String ?? "",
                                  message: o["message"] as? String ?? ""))
        }
        return out
    }

    /// Fournisseur à lire : un fichier lâche l'emporte sur une archive (règle du jeu) ; sinon le premier.
    public static func pick(_ ps: [ScriptProvider]) -> ScriptProvider? {
        ps.first { $0.archive.isEmpty && !$0.path.isEmpty } ?? ps.first { !$0.path.isEmpty }
    }

    static func key(_ path: String) -> String {
        let a = (try? FileManager.default.attributesOfItem(atPath: path)) ?? [:]
        let size = (a[.size] as? NSNumber)?.int64Value ?? 0
        let date = (a[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0
        let raw = "\(PexTool.version)|\(path)|\(size)|\(Int(date))"
        return SHA256.hash(data: Data(raw.utf8)).prefix(10).map { String(format: "%02x", $0) }.joined()
    }

    /// Source et audit d'une archive entière, calculés une fois : (dossier des .psc, lignes JSON de l'audit).
    static func archive(_ pex: String, _ bsa: String, _ data: String) -> (String, String)? {
        let dir = PyFS.join(PexTool.cacheDir, key(bsa)), src = PyFS.join(dir, "src"), audit = PyFS.join(dir, "audit.jsonl")
        let done = PyFS.join(dir, "ok")
        if !PyFS.isFile(done) {
            try? FileManager.default.removeItem(atPath: dir)
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            var args = ["decompile", bsa, "--out", src]
            if !data.isEmpty { args += ["--resolve", data] }
            _ = PexTool.runProcess(pex, args, timeout: 300)
            var aargs = ["audit", bsa, "--json"]
            if !data.isEmpty { aargs += ["--resolve", data] }
            let a = PexTool.runProcess(pex, aargs, timeout: 300)
            try? a.stdout.write(toFile: audit, atomically: true, encoding: .utf8)
            guard PyFS.isDir(src) else { return nil }
            FileManager.default.createFile(atPath: done, contents: Data())
        }
        return (src, PyFS.readText(audit) ?? "")
    }

    static func findPsc(_ dir: String, _ name: String) -> String? {
        let want = name.lowercased() + ".psc"
        return (PyFS.listdir(dir) ?? []).first { $0.lowercased() == want }.map { PyFS.join(dir, $0) }
    }

    /// Preuves pour les scripts cités (au plus `limit`), dans l'ordre : piles d'appels, types non liés, non liés,
    /// natives, bavards, puis introuvables. `progress` reçoit 0…1.
    public static func build(_ report: AuditReport, pex: String?, limit: Int = 12,
                             progress: (Double) -> Void = { _ in }) -> [ScriptEvidence] {
        let gdir = report.gameDir.isEmpty ? (report.extras.gameDirFound ?? "") : report.gameDir
        let data = gdir.isEmpty ? "" : (ScriptOrigin.child(gdir, "data") ?? "")
        let rank: [ScriptQuery.Kind: Int] = [.stack: 0, .mismatch: 1, .unbound: 2, .nativeType: 3, .spam: 4, .missing: 5]
        let queries = report.extras.scriptQueries.enumerated()
            .sorted { (rank[$0.1.kind] ?? 9, $0.0) < (rank[$1.1.kind] ?? 9, $1.0) }.map { $0.1 }
        var out: [ScriptEvidence] = []
        var tmp: String?
        defer { if let tmp { try? FileManager.default.removeItem(atPath: tmp) } }
        let todo = Array(queries.prefix(limit))
        for (i, q) in todo.enumerated() {
            progress(Double(i) / Double(max(todo.count, 1)))
            let ps = ScriptOrigin.providers(q.name, report.extras.scriptIndex)
            var ev = ScriptEvidence(name: q.name, kind: q.kind, count: q.count, logLines: q.logLines, functions: q.functions,
                                    provider: pick(ps), providerCount: ps.count)
            if let pex, let p = ev.provider {
                if p.archive.isEmpty {
                    let dir = tmp ?? PyFS.join(NSTemporaryDirectory(), "skycrash-psc-" + UUID().uuidString)
                    tmp = dir
                    try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
                    let outFile = PyFS.join(dir, q.name + ".psc")
                    var args = ["decompile", p.path, "--out", outFile]
                    if !data.isEmpty { args += ["--resolve", data] }
                    let r = PexTool.runProcess(pex, args, timeout: 60)
                    ev.source = PyFS.readText(outFile)
                    if ev.source == nil { ev.error = (r.stderr.isEmpty ? r.stdout : r.stderr).pyStrip.pyPrefix(300) }
                    var aargs = ["audit", p.path, "--json"]
                    if !data.isEmpty { aargs += ["--resolve", data] }
                    ev.warnings = parseAudit(PexTool.runProcess(pex, aargs, timeout: 60).stdout)
                } else if let (dir, audit) = archive(pex, p.path, data) {
                    ev.source = findPsc(dir, q.name).flatMap { PyFS.readText($0) }
                    if ev.source == nil { ev.error = L("script absent de la source reconstruite de {a}", ["a": p.archive]) }
                    ev.warnings = parseAudit(audit)
                } else {
                    ev.error = L("pex n'a pas pu lire {a}", ["a": p.archive])
                }
                ev.warnings = ev.warnings.filter { $0.object.lowercased() == q.name.lowercased() }
                if let s = ev.source {
                    ev.source = s.hasPrefix("\u{FEFF}") ? String(s.dropFirst()) : s
                    ev.blocks = blocks(ev.source!)
                }
                for w in ev.warnings where !w.function.isEmpty && !ev.functions.contains(where: { $0.lowercased() == w.function.lowercased() }) {
                    ev.functions.append(w.function)
                }
            }
            out.append(ev)
        }
        progress(1)
        // Scripts lisibles d'abord, introuvables ensuite (ordre de rang conservé dans chaque groupe)
        return out.filter { $0.provider != nil } + out.filter { $0.provider == nil }
    }
}
