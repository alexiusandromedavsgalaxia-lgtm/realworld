import SwiftUI
import SceneKit

@main
struct REALWORLDApp: App {
    var body: some Scene {
        WindowGroup { GameView() }
    }
}

struct GameView: View {
    @State private var year = 1
    @State private var gold = 1200
    @State private var food = 800
    @State private var people = 120
    @State private var discovered = 3
    @State private var selected = "Valle del Alba"
    @State private var log = ["Año 1: nace tu civilización.", "Los cartógrafos solo conocen una pequeña región."]
    @State private var mode = 0
    @State private var tech = 0
    private let names = ["Valle del Alba", "Bosque de Eryn", "Costa de Bruma", "Montañas Grises", "Delta Esmeralda", "Tierras del Este", "Archipiélago Azul", "Desierto de Sahr", "Llanuras del Sur"]
    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading) {
                        Text("REALWORLD").font(.largeTitle.bold())
                        Text("DAWN OF NATIONS · AÑO \(year)").font(.caption).tracking(2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Picker("Vista", selection: $mode) {
                        Text("2D").tag(0); Text("3D").tag(1)
                    }.pickerStyle(.segmented).frame(width: 130)
                }
                HStack(spacing: 10) {
                    stat("TESORO", "\(gold) ◈"); stat("ALIMENTOS", "\(food)"); stat("POBLACIÓN", "\(people)"); stat("DESCUBIERTO", "\(discovered)/9")
                }
                Group {
                    if mode == 0 { Map2D(discovered: discovered, selected: $selected, names: names) }
                    else { Globe3D() }
                }.frame(maxWidth: .infinity).frame(height: 310).clipShape(RoundedRectangle(cornerRadius: 18))
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(selected).font(.headline)
                        Text(discovered > names.firstIndex(of: selected)! ? "Región cartografiada" : "Territorio desconocido").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Explorar · 100 ◈") { explore() }.buttonStyle(.borderedProminent).disabled(gold < 100 || discovered >= 9)
                }
                HStack {
                    action("Construir", "house.fill", cost: 150) { gold -= 150; people += 15; log.insert("Año \(year): se construye un asentamiento.", at: 0) }
                    action("Investigar", "flask.fill", cost: 200) { gold -= 200; tech += 1; log.insert("Año \(year): avance tecnológico \(tech).", at: 0) }
                    action("Diplomacia", "person.2.fill", cost: 80) { gold -= 80; log.insert("Año \(year): envías una embajada a Neravia.", at: 0) }
                    Button { nextYear() } label: { Label("Año +1", systemImage: "forward.fill").frame(maxWidth: .infinity) }.buttonStyle(.borderedProminent)
                }.font(.caption)
                VStack(alignment: .leading) {
                    Text("CRÓNICA").font(.caption.bold()).tracking(2)
                    ForEach(log.prefix(3), id: \.self) { Text("• \($0)").font(.caption).lineLimit(1) }
                }.frame(maxWidth: .infinity, alignment: .leading)
                Spacer(minLength: 0)
            }.padding().background(Color(red: 0.055, green: 0.08, blue: 0.11)).foregroundStyle(.white)
                .toolbar(.hidden, for: .navigationBar)
        }.preferredColorScheme(.dark)
    }
    func stat(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) { Text(title).font(.system(size: 8, weight: .bold)).foregroundStyle(.gray); Text(value).font(.system(size: 13, weight: .semibold)).lineLimit(1) }
            .frame(maxWidth: .infinity, alignment: .leading).padding(9).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10))
    }
    func action(_ title: String, _ icon: String, cost: Int, run: @escaping () -> Void) -> some View {
        Button(action: run) { VStack(spacing: 4) { Image(systemName: icon); Text(title); Text("\(cost) ◈").font(.system(size: 9)).foregroundStyle(.gray) }.frame(maxWidth: .infinity).padding(8).background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 10)) }.disabled(gold < cost).buttonStyle(.plain)
    }
    func explore() {
        guard discovered < 9 else { return }
        gold -= 100; discovered += 1
        let place = names[discovered - 1]
        log.insert("Año \(year): expedición descubre \(place).", at: 0)
        selected = place
    }
    func nextYear() {
        year += 1; food = max(0, food + 120 - people / 2); gold += 90 + tech * 15
        if food > 0 { people += 4 } else { people = max(10, people - 8) }
        log.insert("Año \(year): cosecha y recaudación anual completadas.", at: 0)
    }
}

struct Map2D: View {
    let discovered: Int
    @Binding var selected: String
    let names: [String]
    let colors: [Color] = [.init(red: 0.35, green: 0.52, blue: 0.39), .init(red: 0.2, green: 0.38, blue: 0.3), .init(red: 0.3, green: 0.48, blue: 0.58), .init(red: 0.42, green: 0.43, blue: 0.4), .init(red: 0.25, green: 0.48, blue: 0.4), .init(red: 0.48, green: 0.4, blue: 0.28), .init(red: 0.25, green: 0.4, blue: 0.55), .init(red: 0.58, green: 0.43, blue: 0.27), .init(red: 0.46, green: 0.5, blue: 0.34)]
    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(colors: [Color(red: 0.04, green: 0.18, blue: 0.25), Color(red: 0.08, green: 0.26, blue: 0.31)], startPoint: .top, endPoint: .bottom)
                ForEach(0..<9, id: \.self) { i in
                    let x = CGFloat([0.16,0.42,0.76,0.26,0.58,0.88,0.12,0.72,0.44][i]) * geo.size.width
                    let y = CGFloat([0.25,0.18,0.35,0.62,0.58,0.68,0.83,0.88,0.91][i]) * geo.size.height
                    Button { selected = names[i] } label: {
                        VStack(spacing: 2) {
                            Image(systemName: i < discovered ? "mountain.2.fill" : "questionmark").font(.title2)
                            Text(i < discovered ? names[i] : "???").font(.system(size: 9, weight: .semibold))
                        }.foregroundStyle(.white).padding(9).background(i < discovered ? colors[i] : .black.opacity(0.45), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected == names[i] ? .yellow : .white.opacity(0.2), lineWidth: selected == names[i] ? 2 : 1))
                    }.position(x: x, y: y)
                }
                VStack { HStack { Text("MAPA CONOCIDO").font(.caption.bold()).tracking(2); Spacer(); Image(systemName: "safari").foregroundStyle(.white.opacity(0.5)) }; Spacer(); HStack { Text("NORTE ↑").font(.system(size: 9)); Spacer(); Text("CARTOGRAFÍA REALWORLD").font(.system(size: 8)) } }.padding(14).foregroundStyle(.white.opacity(0.7)).allowsHitTesting(false)
            }
        }
    }
}

struct Globe3D: UIViewRepresentable {
    func makeUIView(context: Context) -> SCNView {
        let view = SCNView(); view.scene = SCNScene(); view.backgroundColor = UIColor(red: 0.035, green: 0.09, blue: 0.14, alpha: 1)
        let globe = SCNSphere(radius: 1.35); globe.segmentCount = 64
        let material = SCNMaterial(); material.diffuse.contents = UIColor(red: 0.18, green: 0.38, blue: 0.34, alpha: 1); material.specular.contents = UIColor.white; material.shininess = 0.35
        globe.materials = [material]
        let planet = SCNNode(geometry: globe); view.scene?.rootNode.addChildNode(planet)
        let grid = SCNSphere(radius: 1.365); let gm = SCNMaterial(); gm.diffuse.contents = UIColor.clear; gm.fillMode = .lines; gm.lightingModel = .constant; gm.emission.contents = UIColor(red: 0.55, green: 0.7, blue: 0.62, alpha: 0.3); grid.materials = [gm]; planet.addChildNode(SCNNode(geometry: grid))
        let light = SCNNode(); light.light = SCNLight(); light.light?.type = .omni; light.position = SCNVector3(3,3,5); view.scene?.rootNode.addChildNode(light)
        let camera = SCNNode(); camera.camera = SCNCamera(); camera.position = SCNVector3(0,0,4.4); view.scene?.rootNode.addChildNode(camera)
        planet.runAction(.repeatForever(.rotateBy(x: 0.08, y: 2 * .pi, z: 0, duration: 32)))
        view.allowsCameraControl = true; view.autoenablesDefaultLighting = true
        return view
    }
    func updateUIView(_ uiView: SCNView, context: Context) {}
}
