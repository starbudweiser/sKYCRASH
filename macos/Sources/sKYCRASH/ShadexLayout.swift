// MODÈLE (Socle) : modèle d'interface sHADEX en SwiftUI (Flat Mat sur les jetons Socle, 22/12/2026).
// Équivalent de components/ModeleShadex/shadex.css ; doc : README de Socle, section « Modèle d'interface sHADEX ».
// Dépend de Socle.swift (couleurs Socle.C, Text(branded:)) et de TitleBand.swift (WindowChrome, WindowDragArea).
// Mise en place :
//   1. fenêtre comme pour TitleBand : WindowChrome.apply(window), puis WindowChrome.placeButtons(window) aux mêmes moments ;
//   2. vue racine :
//        VStack(spacing: 0) {
//            ShadexBand(name: "cARNET", version: "1.2.0") { ShadexSwitch(…) } trailing: { Button("Réglages") {…} }
//            ShadexPageTitle(title: "Notes", subtitle: "12 notes") { Button("Nouvelle note") {…}.buttonStyle(ShadexButtonStyle(.primary)) }
//            HStack(spacing: Shadex.gap) { liste.shadexPanel().frame(width: 300) ; … }   // corps
//                .padding([.horizontal, .bottom], Shadex.margin)
//        }
//        .background(Socle.C.bg).ignoresSafeArea(.container, edges: .top)
//        .shadexSheet(isPresented: $reglages) { ShadexSheetContent(title: "Réglages de cARNET") { ShadexGroup { ShadexRow(…) } } }
//   3. grain mat (facultatif) : une image de bruit de 180 px en tuile sur chaque panneau,
//      .background(Image("grain").resizable(resizingMode: .tile).opacity(0.04)) ; voir components/ModeleShadex/grain-mat.js.
import AppKit
import SwiftUI

enum Shadex {
    static let bandHeight: CGFloat = 52
    /// Bord gauche du nom : les boutons de fenêtre du système occupent la place des feux de la maquette.
    static let nameX: CGFloat = 88
    static let margin: CGFloat = 14
    static let gap: CGFloat = 8
    static let panelRadius: CGFloat = 13
    static let controlRadius: CGFloat = 8
    /// Couleur de la lettre minuscule du nom dans la maquette (sHADEX) ; l'appli prend la sienne par Socle.brand.
    static let brandDark = Color(red: 0.659, green: 0.580, blue: 0.941)

    /// `color-mix(in srgb, top amount, base)` : teinte opaque qui suit le thème (bulle de l'utilisateur, bloc d'attente).
    static func mix(_ top: Color, _ amount: CGFloat, over base: Color) -> Color {
        Color(nsColor: NSColor(name: nil) { appearance in
            var out = NSColor(base)
            appearance.performAsCurrentDrawingAppearance {
                if let b = NSColor(base).usingColorSpace(.sRGB), let t = NSColor(top).usingColorSpace(.sRGB),
                   let m = b.blended(withFraction: amount, of: t) { out = m }
            }
            return out
        })
    }
}

// MARK: Bandeau

/// Bandeau de 52 px : nom et version à gauche, bascule de vues au centre, boutons (Thème, Réglages) à droite.
struct ShadexBand<Center: View, Trailing: View>: View {
    let name: String
    var version: String? = nil
    @ViewBuilder let center: Center
    @ViewBuilder let trailing: Trailing

    var body: some View {
        ZStack {
            HStack(spacing: 6) {
                Text(branded: name).font(.system(size: 19, weight: .bold)).foregroundStyle(Socle.C.textStrong).lineLimit(1)
                if let version {
                    Text(version).font(.system(size: 11)).monospacedDigit().foregroundStyle(Socle.C.textMuted).offset(y: 2)
                }
                Spacer(minLength: 0)
                HStack(spacing: 8) { trailing }
            }
            center
        }
        .padding(.leading, Shadex.nameX).padding(.trailing, 14)
        .frame(height: Shadex.bandHeight)
        .background(WindowDragArea())
        .background(Socle.C.surfaceRaised)
        .overlay(alignment: .bottom) { Rectangle().fill(Socle.C.border).frame(height: 1).allowsHitTesting(false) }
    }
}

/// Bascule de vues segmentée (fond en creux, choix actif sur `surfaceSelected`).
struct ShadexSwitch<Value: Hashable>: View {
    let options: [(Value, String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 2) {
            ForEach(options.indices, id: \.self) { i in
                let (value, label) = options[i]
                let on = value == selection
                Button { selection = value } label: {
                    Text(label).font(.system(size: 13, weight: on ? .semibold : .regular))
                        .foregroundStyle(on ? Socle.C.textStrong : Socle.C.textMuted)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .frame(minWidth: 104)
                        .background(on ? Socle.C.surfaceSelected : .clear, in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(3)
        .background(Socle.C.bgSunken, in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
    }
}

// MARK: Boutons

struct ShadexButtonStyle: ButtonStyle {
    enum Kind { case normal, primary, danger }
    var kind: Kind = .normal
    init(_ kind: Kind = .normal) { self.kind = kind }

    func makeBody(configuration: Configuration) -> some View {
        let (fill, ink): (Color, Color) = switch kind {
        case .normal: (configuration.isPressed ? Socle.C.controlPressed : Socle.C.control, Socle.C.text)
        case .primary: (configuration.isPressed ? Socle.C.accentFillPressed : Socle.C.accentFill, Socle.C.onAccentFill)
        case .danger: (Socle.C.dangerBg, Socle.C.dangerSoft)
        }
        return configuration.label.font(.system(size: 13)).lineLimit(1).foregroundStyle(ink)
            .padding(.horizontal, 14).padding(.vertical, 6).frame(minWidth: 92)
            .background(fill, in: RoundedRectangle(cornerRadius: Shadex.controlRadius, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

// MARK: Titre de page

/// Ligne de titre : h1 18 px, sous-titre discret qui s'efface faute de place, actions de la page à droite.
struct ShadexPageTitle<Actions: View>: View {
    let title: String
    var subtitle: String = ""
    @ViewBuilder let actions: Actions

    var body: some View {
        HStack(spacing: 8) {
            Text(branded: title).font(.system(size: 18, weight: .bold)).foregroundStyle(Socle.C.textStrong).lineLimit(1).fixedSize()
            Text(subtitle).font(.system(size: 13)).foregroundStyle(Socle.C.textMuted).lineLimit(1).truncationMode(.tail)
            Spacer(minLength: 8)
            HStack(spacing: 8) { actions }.fixedSize()
        }
        .padding(.horizontal, Shadex.margin).padding(.top, 12).padding(.bottom, 8)
        .frame(minHeight: 52)
    }
}

// MARK: Panneaux et liste

extension View {
    /// Panneau mat : `surface`, rayon 13, contour 1 px `border`, marges 12.
    func shadexPanel(padding: CGFloat = 12) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .background(Socle.C.surface, in: RoundedRectangle(cornerRadius: Shadex.panelRadius, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: Shadex.panelRadius, style: .continuous).strokeBorder(Socle.C.border, lineWidth: 1) }
    }
}

/// Titre de panneau : 11 px, 600, discret.
struct ShadexPanelHeading: View {
    let text: String
    var body: some View {
        Text(text).font(.system(size: 11, weight: .semibold)).foregroundStyle(Socle.C.textMuted).padding(.bottom, 8)
    }
}

/// Ligne de liste : pastille de couleur, nom sur une ligne, étiquette discrète à droite ; sélection par le fond.
struct ShadexListRow: View {
    let color: Color
    let name: String
    var tag: String = ""
    let selected: Bool
    let action: () -> Void
    @State private var hover = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 9, height: 9)
                Text(name).font(.system(size: 13, weight: selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Socle.C.textStrong : Socle.C.text).lineLimit(1).truncationMode(.tail)
                Spacer(minLength: 4)
                if !tag.isEmpty { Text(tag).font(.system(size: 10.5, weight: .medium)).foregroundStyle(Socle.C.textMuted).lineLimit(1) }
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

// MARK: Conversation façon Messages

/// Demande de l'utilisateur, à droite : `success` à 30 % sur `surface`, rayons 18/18/4/18.
struct ShadexUserBubble: View {
    let text: String
    var body: some View {
        Text(text).font(.system(size: 13)).foregroundStyle(Socle.C.textStrong)
            .padding(.horizontal, 12).padding(.vertical, 7)
            .background(Shadex.mix(Socle.C.success, 0.30, over: Socle.C.surface),
                        in: UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 18, bottomTrailingRadius: 4, topTrailingRadius: 18, style: .continuous))
            .frame(maxWidth: .infinity, alignment: .trailing)
            .padding(.leading, 60)
    }
}

/// Réponse, à gauche : `control`, rayons 18/18/18/4. `tint` colore le fond (bloc d'attente, d'erreur).
struct ShadexReplyBubble<Content: View>: View {
    var fill: Color = Socle.C.control
    @ViewBuilder let content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 4) { content }
            .font(.system(size: 13))
            .padding(.horizontal, 12).padding(.vertical, 10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: UnevenRoundedRectangle(topLeadingRadius: 18, bottomLeadingRadius: 4, bottomTrailingRadius: 18, topTrailingRadius: 18, style: .continuous))
            .padding(.trailing, 40)
    }
}

/// Bloc d'attente : fond `action` à 24 %, titre, étape, barre de progression (nil : durée inconnue, barre qui va et vient).
struct ShadexWaitBlock: View {
    let title: String
    var detail: String = ""
    var progress: Double? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ShadexReplyBubble(fill: Shadex.mix(Socle.C.action, 0.24, over: Socle.C.surface)) {
            Text(title).fontWeight(.bold).foregroundStyle(Socle.C.textStrong)
            if !detail.isEmpty { Text(detail).foregroundStyle(Socle.C.text) }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Socle.C.bgSunken)
                    if let progress {
                        Capsule().fill(Socle.C.action).frame(width: geo.size.width * min(max(progress, 0), 1))
                    } else if reduceMotion {
                        Capsule().fill(Socle.C.action.opacity(0.5))
                    } else {
                        TimelineView(.animation) { t in
                            let phase = t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1.4) / 1.4
                            Capsule().fill(Socle.C.action).frame(width: geo.size.width * 0.45)
                                .offset(x: geo.size.width * (-0.45 + 1.45 * phase))
                        }
                    }
                }
                .clipShape(Capsule())
            }
            .frame(height: 6).padding(.top, 6)
        }
    }
}

// MARK: Feuille de réglages

extension View {
    /// Feuille par-dessus la fenêtre, sous le bandeau : voile `scrim`, carte 660 px, rayon 13, ombre douce. Échap ou clic à côté : fermer.
    func shadexSheet<Sheet: View>(isPresented: Binding<Bool>, @ViewBuilder sheet: @escaping () -> Sheet) -> some View {
        overlay {
            if isPresented.wrappedValue {
                ZStack(alignment: .top) {
                    Socle.C.scrim.onTapGesture { isPresented.wrappedValue = false }
                    sheet()
                        .padding(20)
                        .frame(width: 660)
                        .background(Socle.C.surfaceRaised, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 13, style: .continuous).strokeBorder(Socle.C.borderStrong, lineWidth: 1) }
                        .shadow(color: .black.opacity(0.22), radius: 16, y: 12)
                        .padding(.top, 20)
                }
                .padding(.top, Shadex.bandHeight)
                .onExitCommand { isPresented.wrappedValue = false }
                .transition(.opacity)
            }
        }
    }
}

struct ShadexSheetContent<Content: View, Footer: View>: View {
    let title: String
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(branded: title).font(.system(size: 19, weight: .bold)).foregroundStyle(Socle.C.textStrong).padding(.bottom, 14)
            ScrollView { VStack(alignment: .leading, spacing: 0) { content } }.scrollBounceBehavior(.basedOnSize)
            HStack(spacing: 8) { Spacer(); footer }
        }
    }
}

/// Groupe de réglages : `surface`, contour 1 px, rayon 12, lignes séparées par un filet.
struct ShadexGroup<Content: View>: View {
    var heading: String? = nil
    @ViewBuilder let content: Content
    var body: some View {
        if let heading { ShadexPanelHeading(text: heading) }
        VStack(spacing: 0) { content }
            .background(Socle.C.surface, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Socle.C.border, lineWidth: 1) }
            .padding(.bottom, 12)
    }
}

/// Ligne de réglage : libellé (et explication), contrôle à droite ; 40 px au moins. `last` : sans filet en bas.
struct ShadexRow<Control: View>: View {
    let title: String
    var detail: String = ""
    var last = false
    @ViewBuilder let control: Control
    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.system(size: 13)).foregroundStyle(Socle.C.text)
                if !detail.isEmpty { Text(detail).font(.system(size: 12)).foregroundStyle(Socle.C.textMuted) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            control
        }
        .padding(.horizontal, 12).padding(.vertical, 6).frame(minHeight: 40)
        .overlay(alignment: .bottom) { if !last { Rectangle().fill(Socle.C.border).frame(height: 1) } }
    }
}

/// Interrupteur 38 × 22, vert (`success`) quand il est actif.
struct ShadexToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            Capsule().fill(configuration.isOn ? Socle.C.success : Socle.C.controlStrong)
                .frame(width: 38, height: 22)
                .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                    Circle().fill(Color(red: 0.953, green: 0.918, blue: 0.847)).frame(width: 18, height: 18).padding(2)
                }
                .animation(.spring(response: 0.25, dampingFraction: 1), value: configuration.isOn)
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}
