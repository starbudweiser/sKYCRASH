import XCTest
@testable import CrashCore

final class ScriptEvidenceTests: TempDirCase {
    let papyrus = """
    [11/17/2026 - 05:31:46PM] error: Cannot call GetItemCount() on a None object, aborting function call
    stack:
    \t[ (00000014)].Actor.GetItemCount() - "<native>" Line ?
    \t<unknown self>.dmn_skyshardsfunctions.getConfiguratorCount() - "DMN_SkyshardsFunctions.psc" Line 201
    \t<unknown self>.dmn_skyshardsfunctions.hasConfigurator() - "DMN_SkyshardsFunctions.psc" Line 221
    \t[alias Player on quest DMN_SkyshardsUpdater (FE0D784B)].DMN_SkyshardsPlayerAlias.OnPlayerLoadGame() - "DMN_SkyshardsPlayerAlias.psc" Line 25
    [11/17/2026 - 05:31:47PM] FISHING: Checking for updates.
    [11/28/2026 - 03:05:07AM] error: Unable to bind script DefaultOnReadSetQuestStage (DefaultOnReadSetQuestStage->ReferenceAlias->Alias) to  (472E91DF) because their base types do not match
    [10/08/2026 - 01:59:44PM] error: Native function IsContainerEmpty in empty state could find no matching function on linked type ObjectReference. Function will not be bound.
    """

    func testStackAndMismatchQueries() {
        let p = write("Logs/Script/Papyrus.0.log", papyrus)
        let r = AuditReport()
        Audit.auditPapyrus(p, Config.readLines(p), r, Scores())
        let q = Dictionary(uniqueKeysWithValues: r.extras.scriptQueries.map { ($0.name, $0) })
        XCTAssertEqual(q["DMN_SkyshardsFunctions"]?.kind, .stack)
        XCTAssertEqual(q["DMN_SkyshardsFunctions"]?.functions, ["getConfiguratorCount", "hasConfigurator"])
        XCTAssertEqual(q["DMN_SkyshardsFunctions"]?.count, 1)
        XCTAssertTrue(q["DMN_SkyshardsFunctions"]?.logLines.first?.contains("Line 201") == true)
        XCTAssertNil(q["DMN_SkyshardsPlayerAlias"], "seul le premier cadre non natif est le fautif")
        XCTAssertEqual(q["DefaultOnReadSetQuestStage"]?.kind, .mismatch)
        XCTAssertEqual(q["ObjectReference"]?.kind, .nativeType)
        XCTAssertEqual(q["ObjectReference"]?.functions, ["IsContainerEmpty"])
    }

    func testBlocks() {
        let src = """
        Scriptname X extends Quest
        Int Function Count(Actor a) Global
            Return 1
        EndFunction
        Function Native1() native
        Event OnInit()
        EndEvent
        """
        XCTAssertEqual(ScriptEvidenceBuilder.blocks(src), [
            SourceBlock(name: "Count", start: 1, end: 3), SourceBlock(name: "Native1", start: 4, end: 4),
            SourceBlock(name: "OnInit", start: 5, end: 6)])
    }

    func testParseAuditKeepsWarningsOnly() {
        let j = """
        {"file":"a.pex","object":"A","state":"","function":"OnUpdate","ip":1,"line":70,"severity":"warning","rule":"none-deref-unchecked","message":"m"}
        {"file":"a.pex","object":"A","state":"","function":"p","ip":0,"line":0,"severity":"info","rule":"property-unused","message":"i"}
        {"file":"a.pex","object":"A","state":"","function":"F","ip":0,"line":3,"severity":"error","rule":"loop-no-exit","message":"e"}
        audit: 3 findings
        """
        let w = ScriptEvidenceBuilder.parseAudit(j)
        XCTAssertEqual(w.map(\.rule), ["none-deref-unchecked", "loop-no-exit"])
        XCTAssertEqual(w[0].ruleLabel, "Appel possible sur un objet vide")
    }

    func testPickPrefersLoose() {
        let a = ScriptProvider(mod: "", archive: "x.bsa", path: "/x.bsa"), l = ScriptProvider(mod: "M", archive: "", path: "/s/a.pex")
        XCTAssertEqual(ScriptEvidenceBuilder.pick([a, l])?.path, "/s/a.pex")
        XCTAssertEqual(ScriptEvidenceBuilder.pick([a])?.path, "/x.bsa")
        XCTAssertNil(ScriptEvidenceBuilder.pick([]))
    }

    func testChecksum() {
        let zip = Data("faux zip".utf8)
        let sums = "\(PexTool.sha256(zip))  \(PexTool.zipName)\nabc  pex.exe\n"
        XCTAssertEqual(PexTool.publishedSHA(sums, file: PexTool.zipName), PexTool.sha256(zip))
        XCTAssertFalse(PexTool.verify(zip: zip, sums: sums), "empreinte publiée différente de l'empreinte connue : refus")
        let good = "\(PexTool.knownZipSHA)  \(PexTool.zipName)\n"
        XCTAssertFalse(PexTool.verify(zip: zip, sums: good), "zip altéré : refus")
        XCTAssertNil(PexTool.publishedSHA("", file: PexTool.zipName))
    }

    func testNoPexMeansNoSource() {
        let r = AuditReport()
        r.extras.scriptQueries = [ScriptQuery(name: "A", kind: .stack, functions: ["F"])]
        r.extras.scriptIndex = ["a": [ScriptProvider(mod: "", archive: "", path: "/nulle/part/A.pex")]]
        let ev = ScriptEvidenceBuilder.build(r, pex: nil)
        XCTAssertEqual(ev.count, 1)
        XCTAssertNil(ev[0].source)
        XCTAssertEqual(ev[0].provider?.path, "/nulle/part/A.pex")
    }

    /// Essai réel, seulement si SKYCRASH_REAL_PEX=<pex> et SKYCRASH_REAL_GAME=<dossier du jeu> sont donnés (lecture seule).
    func testRealGame() throws {
        let env = ProcessInfo.processInfo.environment
        guard let pex = env["SKYCRASH_REAL_PEX"], let game = env["SKYCRASH_REAL_GAME"] else { throw XCTSkip("essai réel non demandé") }
        setenv("SKYCRASH_PEX_DIR", PyFS.join(tmp, "pexdir"), 1)
        defer { unsetenv("SKYCRASH_PEX_DIR") }
        let p = write("Papyrus.0.log", papyrus)
        let r = AuditReport()
        Audit.auditPapyrus(p, Config.readLines(p), r, Scores())
        r.gameDir = game
        r.extras.scriptIndex = ScriptOrigin.buildIndex(game)
        let t0 = Date()
        let ev = ScriptEvidenceBuilder.build(r, pex: pex)
        let d = ev.first { $0.name == "DefaultOnReadSetQuestStage" }!
        XCTAssertTrue(d.source?.contains("extends ReferenceAlias") == true, d.error ?? "")
        let o = ev.first { $0.name == "ObjectReference" }!
        XCTAssertFalse(o.citedBlocks.isEmpty, "IsContainerEmpty doit être retrouvée dans ObjectReference")
        print("essai réel :", ev.map { "\($0.name) src=\($0.source != nil) blocs=\($0.citedBlocks.count) avert=\($0.warnings.count)" },
              String(format: "%.1f s", Date().timeIntervalSince(t0)))
    }
}
