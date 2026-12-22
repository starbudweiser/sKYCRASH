// Interface façon sHADEX (modèle Socle « Modèle d'interface sHADEX », maquette dev/docs/maquettes/maquettes.html validée le 22/12) :
// bandeau de 52 px avec la bascule Rapport / Scripts, titre de page et ses actions, trois panneaux mats (logs, rapport,
// assistant en bulles), réglages en feuille par-dessus la fenêtre, grain mat sur les panneaux.

import AppKit
import CrashCore
import SwiftUI
import UniformTypeIdentifiers

let WINDOW_SIZE = CGSize(width: 1400, height: 950)

extension Color {
    init(hex: String) {
        let h = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        let v = UInt32(h, radix: 16) ?? 0
        self.init(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }

    /// Couleur vive lisible dans les deux thèmes : telle quelle en sombre, assombrie de moitié en sable.
    static func readable(_ hex: String) -> Color {
        let base = NSColor(Color(hex: hex))
        return Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .aqua]) == .aqua ? (base.blended(withFraction: 0.5, of: .black) ?? base) : base
        })
    }
}

// MARK: Grain mat (effet sHADEX « grain-mat » : force 9, motif de 180 px, immobile)

enum Grain {
    /// Tuile de bruit calculée une fois par thème : pixels noirs ou blancs, opacité |v − 0,5| × 2 × force.
    static func tile(light: Bool) -> CGImage {
        if let c = cache[light] { return c }
        let size = 180, force = 9.0 * (light ? 1.33 : 1)
        var px = [UInt8](repeating: 0, count: size * size * 4)
        var seed: UInt64 = 0x5EED_6A41
        for i in stride(from: 0, to: px.count, by: 4) {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            let v = Double(seed >> 11) / Double(1 << 53)
            let a = UInt8(min(255, (abs(v - 0.5) * 2 * force).rounded()))
            let shade: UInt8 = v > 0.5 ? a : 0  // prémultiplié : blanc = a, noir = 0
            px[i] = shade; px[i + 1] = shade; px[i + 2] = shade; px[i + 3] = a
        }
        let ctx = CGContext(data: &px, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size * 4,
                            space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        let img = ctx.makeImage()!
        cache[light] = img
        return img
    }
    nonisolated(unsafe) private static var cache: [Bool: CGImage] = [:]
}

struct GrainLayer: View {
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        Image(decorative: Grain.tile(light: scheme == .light), scale: 1)
            .resizable(resizingMode: .tile)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Panneau mat du modèle sHADEX, avec le grain.
    func skPanel(padding: CGFloat = 12) -> some View {
        shadexPanel(padding: padding)
            .overlay { GrainLayer().clipShape(RoundedRectangle(cornerRadius: Shadex.panelRadius, style: .continuous)) }
    }
}

// MARK: Fenêtre

struct ContentView: View {
    @Bindable var model: AppModel
    @State private var dropTargeted = false

    private var version: String { Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "" }

    var body: some View {
        let _ = model.tick
        VStack(spacing: 0) {
            ShadexBand(name: APP_NAME, version: version.isEmpty ? nil : version) {
                ShadexSwitch(options: [(AppModel.MainView.report, L("Rapport")), (.scripts, scriptsLabel)], selection: $model.view)
            } trailing: {
                Button(model.isLight ? "☾ " + L("Sombre") : "☀ " + L("Sable")) { model.toggleTheme() }
                    .buttonStyle(ShadexButtonStyle())
                Button(L("Réglages")) { model.showSettings = true }
                    .buttonStyle(ShadexButtonStyle())
                    .help(L("Langue, dossiers de logs, IA, base de connaissances (⌘,)"))
            }
            switch model.view {
            case .report: ReportPage(model: model)
            case .scripts: ScriptsPage(model: model)
            }
        }
        .background(Socle.C.bg)
        .ignoresSafeArea(.container, edges: .top)
        .overlay {
            if dropTargeted {
                RoundedRectangle(cornerRadius: Shadex.panelRadius).stroke(Socle.C.accent, style: StrokeStyle(lineWidth: 2, dash: [8, 6]))
                    .padding(6).allowsHitTesting(false)
            }
        }
        .onDrop(of: [.fileURL], isTargeted: $dropTargeted) { providers in
            guard let p = providers.first else { return false }
            _ = p.loadObject(ofClass: URL.self) { url, _ in
                if let url { DispatchQueue.main.async { model.scanFile(url.path) } }
            }
            return true
        }
        .shadexSheet(isPresented: $model.showSettings) { SettingsView(model: model) }
        .sheet(isPresented: Binding(get: { model.viewingLog != nil }, set: { if !$0 { model.viewingLog = nil } })) {
            if let v = model.viewingLog { LogViewerSheet(path: v.path, name: v.name) { model.viewingLog = nil } }
        }
    }

    private var scriptsLabel: String {
        model.evidence.isEmpty ? L("Scripts") : L("Scripts") + " · \(model.evidence.count)"
    }
}

// MARK: Vue Rapport

struct ReportPage: View {
    @Bindable var model: AppModel

    // Titre court : le verdict est déjà dans la carte du rapport ; l'installation se résume à la bouteille (chemin complet en infobulle).
    private var title: String { model.auditShown && model.auditReport != nil ? L("Audit") : L("Rapport") }
    private var subtitle: String {
        guard model.auditShown, let r = model.auditReport else { return L("Analyse rapide des logs des dossiers configurés") }
        return r.gameDir.isEmpty ? L("Installation non localisée : indiquez le dossier du jeu dans les réglages.")
            : L("Installation : {dir}", ["dir": Self.shortInstall(r.gameDir)])
    }

    /// « …/Crossover/Skyrim NextGen/drive_c/… » → « Skyrim NextGen » ; sinon le nom du dossier du jeu.
    static func shortInstall(_ path: String) -> String {
        let parts = path.split(separator: "/").map(String.init)
        if let i = parts.firstIndex(where: { $0.lowercased() == "drive_c" }), i > 0 { return parts[i - 1] }
        return parts.last ?? path
    }

    var body: some View {
        let _ = model.tick  // redessin au changement de langue
        VStack(spacing: 0) {
            ShadexPageTitle(title: title, subtitle: subtitle) {
                // Boutons d'un même groupe de taille égale : chacun prend la largeur du plus long (groupe en fixedSize)
                Button { model.selectLogFile() } label: { Text(L("Fichier…")).frame(maxWidth: .infinity) }
                    .buttonStyle(ShadexButtonStyle())
                Button { model.analyzeLogs() } label: { Text(L("Analyser les logs")).frame(maxWidth: .infinity) }
                    .buttonStyle(ShadexButtonStyle())
                Button { model.runAudit() } label: { Text(L("Audit approfondi")).frame(maxWidth: .infinity) }
                    .buttonStyle(ShadexButtonStyle(.primary)).disabled(model.auditBusy)
            }
            .help(model.auditShown ? (model.auditReport?.gameDir ?? "") : "")
            HStack(spacing: Shadex.gap) {
                LogsPanel(model: model).frame(width: 300)
                ReportPanel(model: model).frame(minWidth: 420)
                ChatPanel(model: model).frame(width: 400)
            }
            .padding([.horizontal, .bottom], Shadex.margin)
        }
    }
}

struct LogsPanel: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick  // redessin au changement de langue
        VStack(alignment: .leading, spacing: 0) {
            ShadexPanelHeading(text: L("LOGS") + " · \(model.logRows.count)")
            if model.logRows.isEmpty {
                VStack(spacing: 12) {
                    Text(L("Aucun log trouvé dans les dossiers configurés.")).font(.system(size: 13)).foregroundStyle(Socle.C.textMuted)
                        .multilineTextAlignment(.center)
                    Button(L("Réglages…")) { model.showSettings = true }.buttonStyle(ShadexButtonStyle())
                }
                .padding(20)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(model.logRows) { row in LogRowView(row: row) { model.openLog(row) } }
                    }
                }
            }
            VStack(spacing: 6) {
                Button { model.exportDiagnostic() } label: { Text(L("Exporter le diagnostic…")).frame(maxWidth: .infinity) }
                    .buttonStyle(ShadexButtonStyle()).disabled(model.exportBusy)
                    .help(L("Un seul fichier avec tout le contexte du plantage, à transmettre (⌘E)"))
                Button { model.purgeAllLogs() } label: { Text(L("Purger les logs")).frame(maxWidth: .infinity) }
                    .buttonStyle(ShadexButtonStyle(.danger))
                    .help(L("Supprime les .log / .log0 des répertoires configurés"))
            }
            .padding(.top, 10)
        }
        .skPanel()
    }
}

struct LogRowView: View {
    let row: LogRow
    let open: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: open) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                RoundedRectangle(cornerRadius: 3).fill(row.isError ? Socle.C.danger : Socle.C.success).frame(width: 9, height: 9)
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(row.name).font(.system(size: 13)).foregroundStyle(Socle.C.text).lineLimit(1).truncationMode(.middle)
                        Spacer(minLength: 4)
                        if !row.when.isEmpty {
                            Text(row.when).font(.system(size: 10.5, weight: .medium)).monospacedDigit()
                                .foregroundStyle(Socle.C.textMuted).lineLimit(1).fixedSize()
                        }
                    }
                    Text([row.game, PyFS.basename(row.folder)].filter { !$0.isEmpty }.joined(separator: " · "))
                        .font(.system(size: 11)).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.middle)
                }
            }
            .padding(6)
            .background(hover ? Socle.C.surfaceHover : .clear, in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
        .help(row.path)
    }
}

/// Pastille de niveau (CRITIQUE, AVERTISSEMENT, INFO).
struct SeverityBadge: View {
    let severity: Int
    var short = false
    var body: some View {
        let (bg, fg): (Color, Color) = switch severity {
        case SEV_CRIT: (Socle.C.dangerBg, Socle.C.dangerSoft)
        case SEV_WARN: (Socle.C.warningBg, Socle.C.warningSoft)
        default: (Socle.C.successBg, Socle.C.successSoft)
        }
        Text(short && severity == SEV_WARN ? L("AVERT.") : sevLabel(severity))
            .font(.system(size: 10.5, weight: .bold)).foregroundStyle(fg).lineLimit(1).fixedSize()
            .padding(.horizontal, 7).padding(.vertical, 1)
            .background(bg, in: Capsule())
    }
}

struct ReportPanel: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick  // redessin au changement de langue
        VStack(alignment: .leading, spacing: 0) {
            if model.auditBusy {
                ShadexWaitBlock(title: L("Audit en cours…"), detail: L("Logs, installation, sauvegarde, puis les scripts cités"))
                    .padding(.bottom, 12)
            }
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if model.auditShown, let r = model.auditReport { audit(r) } else if !model.auditBusy {
                        Text(model.reportText).font(.system(size: 13, design: .monospaced))
                            .frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .skPanel()
    }

    @ViewBuilder private func audit(_ r: AuditReport) -> some View {
        let crash = !r.analysed.isEmpty && r.suspects.first != nil
        VStack(alignment: .leading, spacing: 2) {
            Text(r.verdict.prefix(1).uppercased() + r.verdict.dropFirst()).font(.system(size: 14, weight: .bold)).foregroundStyle(Socle.C.textStrong)
            Text(P(r.analysed.count, "{n} log analysé", "{n} logs analysés")).font(.system(size: 13)).foregroundStyle(Socle.C.textMuted)
        }
        .padding(12).frame(maxWidth: .infinity, alignment: .leading)
        .background(crash ? Shadex.mix(Socle.C.danger, 0.14, over: Socle.C.surface) : Socle.C.surfaceRaised,
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.bottom, 12)

        if !r.suspects.isEmpty {
            ShadexPanelHeading(text: L("Suspects classés").uppercased())
            VStack(spacing: 2) {
                ForEach(Array(r.suspects.enumerated()), id: \.offset) { i, s in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(i + 1)").monospacedDigit().foregroundStyle(Socle.C.textMuted).frame(width: 14, alignment: .leading)
                        (Text(s.name).fontWeight(.semibold).foregroundColor(i == 0 ? Socle.C.danger : Socle.C.textStrong)
                         + Text(s.reasons.isEmpty ? "" : "  · " + s.reasons.prefix(2).joined(separator: " ; ")).font(.system(size: 12))
                            .foregroundColor(Socle.C.textMuted))
                            .frame(maxWidth: .infinity, alignment: .leading).textSelection(.enabled)
                        Text(L("score {score}", ["score": s.score])).font(.system(size: 11.5)).monospacedDigit()
                            .foregroundStyle(Socle.C.textMuted).fixedSize()
                    }
                    .font(.system(size: 13))
                    .padding(.horizontal, 8).padding(.vertical, 6)
                    .background(i == 0 ? Socle.C.control : .clear, in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
                }
            }
            .padding(.bottom, 14)
        }
        ShadexPanelHeading(text: L("Constats").uppercased())
        ForEach(Array(r.findings.stableSorted(by: { $0.severity > $1.severity }).enumerated()), id: \.offset) { _, f in
            FindingCard(finding: f, scripts: f.category == "script" && !model.evidence.isEmpty) { model.view = .scripts }
        }
    }
}

struct FindingCard: View {
    let finding: Finding
    let scripts: Bool
    let showScripts: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                SeverityBadge(severity: finding.severity)
                Text(finding.title).fontWeight(.semibold).foregroundStyle(Socle.C.textStrong)
                    .frame(maxWidth: .infinity, alignment: .leading).layoutPriority(1)
                if !finding.source.isEmpty {
                    Text(finding.source).font(.system(size: 11.5)).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.middle)
                        .frame(minWidth: 60, maxWidth: 170, alignment: .trailing).help(finding.source)
                }
            }
            if !finding.detail.isEmpty { Text(finding.detail).foregroundStyle(Socle.C.textMuted) }
            ForEach(Array(finding.evidence.prefix(2).enumerated()), id: \.offset) { _, e in
                Text(e.pyPrefix(220)).font(.system(size: 12, design: .monospaced)).foregroundStyle(Socle.C.textMuted)
            }
            if !finding.suggestion.isEmpty {
                Text(L("Piste : {s}", ["s": finding.suggestion])).foregroundStyle(Socle.C.accentText)
            }
            if scripts {
                Button(L("Voir la source et l'audit des scripts cités") + " →", action: showScripts)
                    .buttonStyle(.plain).fontWeight(.semibold).foregroundStyle(Socle.C.accentText).padding(.top, 2)
            }
        }
        .font(.system(size: 13))
        .textSelection(.enabled)
        .padding(.horizontal, 12).padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Socle.C.surfaceRaised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .padding(.bottom, 6)
    }
}

// MARK: Assistant IA

struct ChatPanel: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick  // redessin au changement de langue
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                ShadexPanelHeading(text: L("Assistant IA").uppercased())
                Spacer(minLength: 4)
                if let p = model.kbProgress {
                    ProgressView(value: p).progressViewStyle(.linear).tint(Socle.C.action).frame(width: 90).padding(.bottom, 8)
                    Text("\(Int((p * 100).rounded())) %").font(.system(size: 11)).monospacedDigit().foregroundStyle(Socle.C.textMuted).padding(.bottom, 8)
                } else {
                    Text(model.kbStatus).font(.system(size: 11)).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.tail)
                        .help(model.kbTooltip).padding(.bottom, 8)
                }
            }
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 10) {
                        if model.chat.isEmpty && model.thinkingStep == nil {
                            Text(L("Posez une question sur le dernier crash…")).font(.system(size: 13)).foregroundStyle(Socle.C.textMuted)
                        }
                        ForEach(model.chat) { entry in
                            switch entry.who {
                            case .user: ShadexUserBubble(text: entry.text).textSelection(.enabled)
                            case .assistant: ShadexReplyBubble { AIAnswerView(answer: entry.text) }
                            case .error:
                                ShadexReplyBubble(fill: Socle.C.dangerBg) {
                                    Text(L("Erreur")).fontWeight(.bold).foregroundStyle(Socle.C.textStrong)
                                    Text(entry.text).foregroundStyle(Socle.C.text).textSelection(.enabled)
                                }
                            }
                        }
                        if model.thinkingStep != nil {
                            ShadexWaitBlock(title: L("Assistant réfléchit"), detail: L("Lecture du rapport et des logs"))
                        }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(2)
                }
                .onChange(of: model.chat.count) { withAnimation { proxy.scrollTo("end", anchor: .bottom) } }
                .onChange(of: model.thinkingStep == nil) { withAnimation { proxy.scrollTo("end", anchor: .bottom) } }
            }
            HStack(spacing: 8) {
                TextField(L("Votre question…"), text: $model.chatInput)
                    .textFieldStyle(.plain).font(.system(size: 13))
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(Socle.C.bgSunken, in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
                    .onSubmit { model.sendChat() }
                Button(L("Envoyer")) { model.sendChat() }.buttonStyle(ShadexButtonStyle(.primary)).disabled(model.chatBusy)
            }
            .padding(.top, 10)
            Button { model.explainCrash() } label: { Text(L("Expliquer le crash")).frame(maxWidth: .infinity) }
                .buttonStyle(ShadexButtonStyle()).disabled(model.chatBusy).padding(.top, 8)
        }
        .skPanel()
    }
}

/// Réponse de l'IA : sections colorées (VERDICT, CAUSE…), listes, sans icônes (AIFormat).
struct AIAnswerView: View {
    let answer: String

    private func inline(_ text: String, base: Color = Socle.C.text) -> AttributedString {
        var out = AttributedString()
        for part in AIFormat.inlines(text) {
            switch part {
            case .plain(let s): var a = Socle.branded(s); a.foregroundColor = base; out += a
            case .bold(let s):
                var a = AttributedString(s); a.foregroundColor = Socle.C.textStrong; a.inlinePresentationIntent = .stronglyEmphasized; out += a
            case .code(let s):
                var a = AttributedString(s); a.foregroundColor = Color.readable("#fbbf24"); a.font = .system(size: 12.5, design: .monospaced); out += a
            }
        }
        return out
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(AIFormat.parse(answer).enumerated()), id: \.offset) { i, block in
                switch block {
                case .label(let key, let rest):
                    Text(label(key, rest, Color.readable(AIFormat.PALETTE[key] ?? AIFormat.MUTED)))
                        .padding(.top, i == 0 ? 0 : 8).textSelection(.enabled)
                case .numbered(let accent, let num, let text):
                    Text(marker("\(num).", accent) + AttributedString(" ") + inline(text)).padding(.leading, 6).textSelection(.enabled)
                case .bullet(let accent, let text):
                    Text(marker("–", accent) + AttributedString(" ") + inline(text)).padding(.leading, 6).textSelection(.enabled)
                case .plain(let t):
                    Text(inline(t)).textSelection(.enabled)
                }
            }
        }
        .font(.system(size: 13))
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func marker(_ s: String, _ accent: String) -> AttributedString {
        var a = AttributedString(s); a.foregroundColor = Color.readable(accent); a.inlinePresentationIntent = .stronglyEmphasized; return a
    }

    private func label(_ key: String, _ rest: String, _ color: Color) -> AttributedString {
        var head = AttributedString(L(AIFormat.TITLES[key] ?? key))
        head.foregroundColor = color
        head.inlinePresentationIntent = .stronglyEmphasized
        head.font = .system(size: 11.5, weight: .bold)
        head.kern = 0.5
        guard !rest.isEmpty else { return head }
        if key == "confiance" {
            var r = AttributedString(rest.pyStrip("* "))
            r.foregroundColor = Color.readable(AIFormat.levelColor(rest, default: AIFormat.PALETTE[key]!))
            r.inlinePresentationIntent = .stronglyEmphasized
            return head + AttributedString("  ") + r
        }
        return head + AttributedString("  ") + inline(rest)
    }
}

// MARK: Lecture d'un log

/// Fenêtre de lecture d'un log (900 × 650), texte monospace sélectionnable.
struct LogViewerSheet: View {
    let path: String
    let name: String
    let close: () -> Void
    @State private var text = ""

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L("Lecture : {name}", ["name": name])).font(.system(size: 15, weight: .bold)).foregroundStyle(Socle.C.textStrong)
                Spacer()
                Button(L("Fermer"), action: close).buttonStyle(ShadexButtonStyle()).keyboardShortcut(.cancelAction)
            }
            .padding(12)
            PlainTextView(text: text).background(Socle.C.bgSunken)
        }
        .frame(width: 900, height: 650)
        .background(Socle.C.surfaceRaised)
        .task {
            let p = path
            text = await Task.detached { Config.readLines(p).joined(separator: "\n") }.value
        }
    }
}

/// Zone de texte AppKit (lecture seule) : reste fluide sur les journaux de plusieurs Mo.
struct PlainTextView: NSViewRepresentable {
    let text: String
    func makeNSView(context: Context) -> NSScrollView {
        let sv = NSTextView.scrollableTextView()
        let tv = sv.documentView as! NSTextView
        tv.isEditable = false
        tv.isSelectable = true
        tv.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
        tv.textColor = NSColor(Socle.C.text)
        tv.drawsBackground = false
        tv.textContainerInset = NSSize(width: 10, height: 10)
        sv.drawsBackground = false
        return sv
    }
    func updateNSView(_ sv: NSScrollView, context: Context) {
        guard let tv = sv.documentView as? NSTextView, tv.string != text else { return }
        tv.string = text
        tv.textColor = NSColor(Socle.C.text)
        tv.font = .monospacedSystemFont(ofSize: 13, weight: .regular)
    }
}
