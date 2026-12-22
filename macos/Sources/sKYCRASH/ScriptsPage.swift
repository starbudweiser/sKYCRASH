// Vue « Scripts » : scripts cités par les logs, source reconstruite par pex autour des fonctions citées et risques
// relevés par `pex audit`. Sans pex : offre de téléchargement (facultatif), la provenance reste affichée.

import CrashCore
import SwiftUI

struct ScriptsPage: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick
        VStack(spacing: 0) {
            ShadexPageTitle(title: L("Scripts cités"),
                            subtitle: L("Source reconstruite et risques relevés par pex, pour chaque script que les logs citent")) {
                if let ev = model.selectedEvidence, ev.source != nil {
                    Button { model.openSource(ev) } label: { Text(L("Ouvrir la source…")).frame(maxWidth: .infinity) }
                        .buttonStyle(ShadexButtonStyle())
                }
                if model.auditReport == nil {
                    Button { model.runAudit() } label: { Text(L("Audit approfondi")).frame(maxWidth: .infinity) }
                        .buttonStyle(ShadexButtonStyle(.primary)).disabled(model.auditBusy)
                }
            }
            HStack(spacing: Shadex.gap) {
                ScriptListPanel(model: model).frame(width: 300)
                SourcePanel(model: model).frame(minWidth: 420)
                WhyPanel(model: model).frame(width: 380)
            }
            .padding([.horizontal, .bottom], Shadex.margin)
        }
    }
}

extension ScriptEvidence {
    var dotColor: Color {
        if provider == nil { return Socle.C.controlStrong }
        if warnings.contains(where: \.isError) { return Socle.C.danger }
        if !warnings.isEmpty || kind == .mismatch || kind == .nativeType { return Socle.C.warning }
        return source != nil ? Socle.C.success : Socle.C.controlStrong
    }

    var tag: String {
        if provider == nil { return L("absent") }
        if !warnings.isEmpty { return P(warnings.count, "{n} avert.", "{n} avert.") }
        return source != nil ? "0" : ""
    }

    var reasonLabel: String {
        switch kind {
        case .stack: return L("pile d'appels")
        case .mismatch: return L("type différent")
        case .unbound: return L("non lié")
        case .missing: return L("introuvable")
        case .nativeType: return L("natives non liées")
        case .spam: return L("erreurs répétées")
        }
    }

    var subtitle: String {
        if provider == nil { return reasonLabel + " · " + L("rien à lire") }
        if let f = functions.first { return reasonLabel + " · " + f + "()" }
        return reasonLabel + " · " + (provider.map { $0.archive.isEmpty ? L("fichier lâche") : $0.archive } ?? "")
    }
}

struct ScriptListPanel: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick
        VStack(alignment: .leading, spacing: 0) {
            ShadexPanelHeading(text: L("SCRIPTS") + " · \(model.evidence.count)")
            if model.evidence.isEmpty {
                Text(model.auditReport == nil ? L("Lancez un audit approfondi : les scripts cités par les logs apparaîtront ici.")
                     : L("Aucun script cité par les logs analysés."))
                    .font(.system(size: 13)).foregroundStyle(Socle.C.textMuted).multilineTextAlignment(.center)
                    .padding(20).frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 2) {
                        ForEach(model.evidence) { ev in
                            ScriptRow(ev: ev, selected: ev.id == model.selectedEvidence?.id) { model.selectedScript = ev.id }
                        }
                    }
                }
            }
        }
        .skPanel()
    }
}

struct ScriptRow: View {
    let ev: ScriptEvidence
    let selected: Bool
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                RoundedRectangle(cornerRadius: 3).fill(ev.dotColor).frame(width: 9, height: 9)
                    .overlay { RoundedRectangle(cornerRadius: 3).strokeBorder(Socle.C.borderStrong.opacity(0.6), lineWidth: 0.5) }
                VStack(alignment: .leading, spacing: 1) {
                    HStack(spacing: 6) {
                        Text(ev.name).font(.system(size: 13, weight: selected ? .semibold : .regular))
                            .foregroundStyle(selected ? Socle.C.textStrong : Socle.C.text).lineLimit(1).truncationMode(.middle)
                        Spacer(minLength: 4)
                        Text(ev.tag).font(.system(size: 10.5, weight: .medium)).foregroundStyle(Socle.C.textMuted).lineLimit(1).fixedSize()
                    }
                    Text(ev.subtitle).font(.system(size: 11)).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.tail)
                }
            }
            .padding(6)
            .background(selected ? Socle.C.surfaceSelected : (hover ? Socle.C.surfaceHover : .clear),
                        in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hover = $0 }
    }
}

// MARK: Source

struct SourcePanel: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick
        VStack(alignment: .leading, spacing: 0) {
            if !model.pexInstalled {
                PexOffer(model: model)
            } else if let p = model.evidenceProgress {
                ShadexWaitBlock(title: L("Lecture des scripts…"), detail: L("pex reconstruit la source et cherche les risques connus"), progress: p)
                Spacer()
            } else if let ev = model.selectedEvidence {
                header(ev)
                if let src = ev.source {
                    SourceCode(ev: ev, source: src, full: model.sourceFull)
                    Text(L("Les numéros de ligne du log renvoient à la source d'origine de l'auteur ; la source reconstruite est numérotée autrement, d'où le repérage par fonction."))
                        .font(.system(size: 11.5)).foregroundStyle(Socle.C.textMuted).padding(.top, 8)
                        .fixedSize(horizontal: false, vertical: true)
                } else {
                    empty(ev.provider == nil
                          ? L("Ce script n'existe ni dans le jeu, ni dans les mods, ni dans les archives : rien à reconstruire. Le mod qui le fournissait a sans doute été retiré.")
                          : (ev.error.map { L("pex n'a pas pu reconstruire ce script : {e}", ["e": $0]) } ?? L("Source indisponible.")))
                }
            } else {
                empty(L("Aucun script à afficher."))
            }
        }
        .skPanel()
    }

    private func header(_ ev: ScriptEvidence) -> some View {
        HStack(spacing: 8) {
            Text(ev.name + ".psc").font(.system(size: 14, weight: .bold)).foregroundStyle(Socle.C.textStrong).lineLimit(1).truncationMode(.middle)
            if let p = ev.provider {
                Chip(text: p.mod.isEmpty ? L("jeu (Data)") : ScriptOrigin.cleanModName(p.mod))
                Chip(text: p.archive.isEmpty ? L("fichier lâche") : p.archive)
            }
            Spacer(minLength: 8)
            if ev.source != nil, !ev.citedBlocks.isEmpty {
                ShadexSwitch(options: [(false, L("Fonction citée")), (true, L("Tout le script"))], selection: $model.sourceFull).fixedSize()
            }
        }
        .padding(.bottom, 8)
    }

    private func empty(_ text: String) -> some View {
        Text(text).font(.system(size: 13)).foregroundStyle(Socle.C.textMuted).multilineTextAlignment(.center)
            .padding(24).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct Chip: View {
    let text: String
    var body: some View {
        Text(text).font(.system(size: 11.5)).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.middle)
            .padding(.horizontal, 9).padding(.vertical, 2)
            .background(Socle.C.control, in: Capsule())
    }
}

/// Source Papyrus colorée, fonctions citées surlignées. Repliée : en-tête du script et fonctions citées seulement.
struct SourceCode: View {
    let ev: ScriptEvidence
    let source: String
    let full: Bool

    enum Item: Hashable { case line(Int), fold(Int, Int) }

    private var lines: [String] { source.components(separatedBy: "\n") }
    private var cited: [SourceBlock] { ev.citedBlocks }

    private func isCited(_ i: Int) -> Bool {
        if ev.kind == .mismatch && cited.isEmpty { return i == firstCode }
        return cited.contains { i >= $0.start && i <= $0.end }
    }
    private var firstCode: Int { lines.firstIndex { !$0.trimmingCharacters(in: .whitespaces).isEmpty } ?? 0 }

    private var items: [Item] {
        let ls = lines
        if full || cited.isEmpty { return ls.indices.map { .line($0) } }
        let head = (ev.blocks.first?.start ?? ls.count)
        var show = Set(0..<min(head, 12))
        for b in cited { show.formUnion(b.start...b.end) }
        var out: [Item] = [], hidden = 0
        for i in ls.indices {
            if show.contains(i) {
                if hidden > 0 { out.append(.fold(i, hidden)); hidden = 0 }
                out.append(.line(i))
            } else { hidden += 1 }
        }
        if hidden > 0 { out.append(.fold(ls.count, hidden)) }
        return out
    }

    var body: some View {
        let ls = lines
        GeometryReader { geo in
        ScrollView([.vertical, .horizontal]) {
            LazyVStack(alignment: .leading, spacing: 0) {
                ForEach(items, id: \.self) { item in
                    switch item {
                    case .line(let i):
                        HStack(spacing: 0) {
                            Rectangle().fill(isCited(i) ? Socle.C.warning : .clear).frame(width: 2)
                            Text("\(i + 1)").foregroundStyle(isCited(i) ? Socle.C.warning : Socle.C.textSubtle)
                                .frame(width: 44, alignment: .trailing).padding(.trailing, 12)
                            Text(Papyrus.color(ls[i])).fixedSize()
                            Spacer(minLength: 12)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(isCited(i) ? Shadex.mix(Socle.C.warning, 0.07, over: Socle.C.bgSunken) : .clear)
                    case .fold(_, let n):
                        HStack(spacing: 0) {
                            Color.clear.frame(width: 2)
                            Text("⋯").foregroundStyle(Socle.C.textSubtle).frame(width: 44, alignment: .trailing).padding(.trailing, 12)
                            Text("; " + P(n, "{n} ligne masquée", "{n} lignes masquées")).foregroundStyle(Socle.C.textSubtle)
                            Spacer(minLength: 12)
                        }
                    }
                }
            }
            .font(.system(size: 12, design: .monospaced))
            .lineSpacing(3)
            .padding(.vertical, 10)
            .textSelection(.enabled)
            .frame(minWidth: geo.size.width, minHeight: geo.size.height, alignment: .topLeading)
        }
        }
        .background(Socle.C.bgSunken, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}

enum Papyrus {
    static let keywords: Set<String> = ["scriptname", "extends", "function", "endfunction", "event", "endevent", "if", "elseif", "else",
        "endif", "while", "endwhile", "return", "property", "endproperty", "auto", "autoreadonly", "global", "native", "state",
        "endstate", "true", "false", "none", "import", "new", "as", "hidden", "conditional", "self", "parent", "length"]
    static let types: Set<String> = ["int", "float", "bool", "string", "var", "form", "actor", "objectreference", "quest", "alias",
        "referencealias", "locationalias", "activemagiceffect", "keyword", "location", "cell", "spell", "magiceffect", "miscobject",
        "armor", "weapon", "faction", "globalvariable", "message", "sound", "idle", "package", "perk", "race", "topic", "book", "potion"]

    /// Coloration légère : mots-clés, types, chaînes et commentaires (« ; »).
    static func color(_ line: String) -> AttributedString {
        var out = AttributedString()
        var code = line, comment = ""
        var inStr = false
        for (k, ch) in line.enumerated() {
            if ch == "\"" { inStr.toggle() }
            if ch == ";" && !inStr {
                code = String(line.prefix(k)); comment = String(line.dropFirst(k)); break
            }
        }
        var word = ""
        var str = false
        func flushWord() {
            guard !word.isEmpty else { return }
            var a = AttributedString(word)
            let w = word.lowercased()
            a.foregroundColor = keywords.contains(w) ? Color.readable("#c792ea") : (types.contains(w) ? Color.readable("#82aaff") : Socle.C.text)
            out += a
            word = ""
        }
        var strBuf = ""
        for ch in code {
            if str {
                strBuf.append(ch)
                if ch == "\"" { var a = AttributedString(strBuf); a.foregroundColor = Color.readable("#c3e88d"); out += a; strBuf = ""; str = false }
            } else if ch == "\"" {
                flushWord(); str = true; strBuf = "\""
            } else if ch.isLetter || ch.isNumber || ch == "_" {
                word.append(ch)
            } else {
                flushWord()
                var a = AttributedString(String(ch)); a.foregroundColor = Socle.C.text; out += a
            }
        }
        flushWord()
        if !strBuf.isEmpty { var a = AttributedString(strBuf); a.foregroundColor = Color.readable("#c3e88d"); out += a }
        if !comment.isEmpty { var a = AttributedString(comment); a.foregroundColor = Socle.C.textSubtle; out += a }
        return out
    }
}

// MARK: Offre de téléchargement

struct PexOffer: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Lire la source des scripts cités")).font(.system(size: 15, weight: .bold)).foregroundStyle(Socle.C.textStrong)
            Text(L("sKYCRASH peut reconstruire la source de ces scripts et y chercher les erreurs connues (boucle sans fin, appel sur un objet vide, minuterie jamais arrêtée). Il se sert pour cela de pex, un outil libre écrit par cecell."))
                .foregroundStyle(Socle.C.textMuted).fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 4) {
                bullet(L("Téléchargé depuis GitHub (2,6 Mo), empreinte vérifiée avant usage."))
                bullet(L("Facultatif : sans lui, sKYCRASH fonctionne comme avant."))
                bullet(L("Lecture seule : rien n'est modifié dans le jeu ni dans les mods."))
                bullet(L("Licence GPL-3.0, programme séparé. Se retire dans les réglages."))
            }
            if let p = model.pexProgress {
                ShadexWaitBlock(title: L("Téléchargement de pex…"), progress: p)
            }
            if !model.pexError.isEmpty {
                Text(model.pexError).foregroundStyle(Socle.C.dangerSoft).fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: 8) {
                Spacer()
                Button(L("Télécharger pex")) { model.installPex() }
                    .buttonStyle(ShadexButtonStyle(.primary)).disabled(model.pexProgress != nil)
            }
        }
        .font(.system(size: 13))
        .padding(18)
        .frame(maxWidth: 480)
        .background(Socle.C.surfaceRaised, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func bullet(_ t: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text("•").foregroundStyle(Socle.C.textMuted)
            Text(t).foregroundStyle(Socle.C.textMuted).fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: Pourquoi il est cité

struct WhyPanel: View {
    @Bindable var model: AppModel

    var body: some View {
        let _ = model.tick
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let ev = model.selectedEvidence {
                    ShadexPanelHeading(text: L("POURQUOI IL EST CITÉ"))
                    WhyFrame {
                        Text(L("{reason} · {n}×", ["reason": ev.reasonLabel, "n": max(ev.count, 1)]))
                            .font(.system(size: 11)).foregroundStyle(Socle.C.textMuted)
                        ForEach(Array(ev.logLines.enumerated()), id: \.offset) { _, l in
                            Text(l).font(.system(size: 11.5, design: .monospaced)).foregroundStyle(Socle.C.text)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    if ev.kind == .mismatch, let parent = ev.parentType {
                        Text(L("La source montre que ce script dérive de « {t} ». Le log dit qu'un plugin l'attache à un objet d'un autre type : plugin et scripts ne viennent pas de la même version du mod.", ["t": parent]))
                            .font(.system(size: 12.5)).foregroundStyle(Socle.C.text).fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 12)
                    }
                    if model.pexInstalled, ev.source != nil {
                        ShadexPanelHeading(text: L("CE QUE PEX RELÈVE") + " · \(ev.warnings.count)").padding(.top, 4)
                        if ev.warnings.isEmpty {
                            Text(L("Aucun risque connu de niveau avertissement dans ce script.")).font(.system(size: 12.5))
                                .foregroundStyle(Socle.C.textMuted).padding(.bottom, 8)
                        }
                        ForEach(Array(ev.warnings.enumerated()), id: \.offset) { i, w in
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                SeverityBadge(severity: w.isError ? SEV_CRIT : SEV_WARN, short: true)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(w.ruleLabel).fontWeight(.semibold).foregroundStyle(Socle.C.textStrong)
                                    if !w.function.isEmpty { Text(w.function + "()").font(.system(size: 11.5)).foregroundStyle(Socle.C.textMuted) }
                                    Text(w.message).font(.system(size: 12)).foregroundStyle(Socle.C.text).fixedSize(horizontal: false, vertical: true)
                                }
                            }
                            .font(.system(size: 13))
                            .padding(.vertical, 9)
                            .overlay(alignment: .top) { if i > 0 { Rectangle().fill(Socle.C.border).frame(height: 1) } }
                        }
                        Text(L("Messages de pex, en anglais. Le niveau « info » est masqué.")).font(.system(size: 11.5))
                            .foregroundStyle(Socle.C.textMuted).padding(.top, 4).padding(.bottom, 12)
                    }
                    ShadexPanelHeading(text: L("PROVENANCE"))
                    WhyFrame {
                        if let p = ev.provider {
                            Text(p.path).font(.system(size: 11.5, design: .monospaced)).foregroundStyle(Socle.C.text)
                                .lineLimit(3).truncationMode(.head)
                            Text(ScriptOrigin.label(p) + (ev.providerCount > 1
                                ? " · " + P(ev.providerCount, "{n} fournisseur : conflit possible", "{n} fournisseurs : conflit possible")
                                : " · " + L("seul fournisseur")))
                                .font(.system(size: 12)).foregroundStyle(Socle.C.textMuted).fixedSize(horizontal: false, vertical: true)
                        } else {
                            Text(L("Introuvable dans le jeu, les mods et les archives.")).font(.system(size: 12)).foregroundStyle(Socle.C.textMuted)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .skPanel()
    }
}

/// Cadre gris (surface relevée, rayon 10) du panneau de droite.
struct WhyFrame<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 4) { content }
            .textSelection(.enabled)
            .padding(.horizontal, 12).padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Socle.C.surfaceRaised, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .padding(.bottom, 10)
    }
}
