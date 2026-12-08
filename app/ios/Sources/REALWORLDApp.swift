import SwiftUI
import SceneKit
import UIKit

@main
struct REALWORLDApp: App {
    @StateObject private var game = WorldGame()
    var body: some Scene {
        WindowGroup { RootView().environmentObject(game).preferredColorScheme(.dark) }
    }
}

struct Nation: Identifiable, Codable {
    var id: String
    var name: String
    var color: String
    var treasury: Int
    var population: Int
    var army: Int
    var technology: Int
    var relation: Int
    var attitude: String
    var isPlayer: Bool = false
}

struct Territory: Identifiable, Codable {
    var id: Int
    var name: String
    var biome: String
    var owner: String?
    var discovered: Bool
    var claimedBy: String?
    var level: Int
    var food: Int
    var income: Int
    var x: Int
    var y: Int
    var recognizedBy: [String]? = []
}

struct Chronicle: Identifiable, Codable {
    var id = UUID()
    var year: Int
    var text: String
}

@MainActor final class WorldGame: ObservableObject {
    @Published var year = 1
    @Published var gold = 1450
    @Published var food = 920
    @Published var population = 128
    @Published var army = 24
    @Published var science = 0
    @Published var technology = 1
    @Published var stability = 82
    @Published var selectedTab = 0
    @Published var selectedTerritory = 0
    @Published var selectedNation = "Neravia"
    @Published var nationName = "Axelia"
    @Published var capital = "Nova"
    @Published var government = "República"
    @Published var started = false
    @Published var territories: [Territory] = []
    @Published var nations: [Nation] = []
    @Published var chronicle: [Chronicle] = []
    @Published var treaties: [String] = []
    @Published var pendingSetup = true

    let biomes = ["Pradera", "Bosque", "Costa", "Montaña", "Delta", "Llanura", "Islas", "Desierto", "Lago", "Colinas", "Pantano", "Tundra", "Sabana", "Valle", "Acantilados", "Bosque boreal", "Estepa", "Marisma", "Meseta", "Arrecife", "Fiordo", "Cañón", "Selva", "Tierras altas", "Bahía"]
    let names = ["Valle del Alba","Bosque de Eryn","Costa de Bruma","Montañas Grises","Delta Esmeralda","Llanuras del Sur","Archipiélago Azul","Desierto de Sahr","Lago de Cristal","Colinas de Arven","Marisma Verde","Tundra del Norte","Sabana Dorada","Valle de los Vientos","Acantilados de Oria","Taiga de Nival","Estepa Roja","Marismas de Luma","Meseta Central","Arrecife de Nácar","Fiordos de Skeld","Cañón Carmesí","Selva de Umara","Tierras Altas","Bahía de Nácar"]
    init() { newWorld() }
    func newWorld() {
        territories = (0..<100).map { i in
            let owner:String? = i == 12 ? "Axelia" : i == 4 ? "Neravia" : i == 19 ? "Varkos" : i == 67 ? "Eldoria" : i == 83 ? "Sahr" : nil
            let known = [4,7,12,17,19,28,34,67,83].contains(i)
            return Territory(id:i, name:"\(names[i % names.count]) · \(String(format:"%02d",i+1))", biome:biomes[i % biomes.count], owner:owner, discovered:known, claimedBy:nil, level:owner == nil ? 0 : 2, food:35 + (i*17)%90, income:14 + (i*11)%34, x:i%10, y:i/10)
        }
        nations = [
            Nation(id:"Axelia",name:"Axelia",color:"gold",treasury:1450,population:128,army:24,technology:1,relation:0,attitude:"Tú",isPlayer:true),
            Nation(id:"Neravia",name:"Neravia",color:"blue",treasury:1100,population:190,army:36,technology:2,relation:12,attitude:"Prudente"),
            Nation(id:"Varkos",name:"Varkos",color:"red",treasury:980,population:155,army:52,technology:1,relation:-22,attitude:"Expansionista"),
            Nation(id:"Eldoria",name:"Eldoria",color:"green",treasury:1500,population:210,army:28,technology:3,relation:30,attitude:"Comerciante"),
            Nation(id:"Sahr",name:"Sahr",color:"orange",treasury:760,population:95,army:19,technology:1,relation:4,attitude:"Aislacionista")
        ]
        year=1; gold=1450; food=920; population=128; army=24; science=0; technology=1; stability=82
        chronicle=[Chronicle(year:1,text:"La civilización de Axelia nace alrededor de Nova."),Chronicle(year:1,text:"Los cartógrafos conocen unas pocas regiones. El resto del mundo permanece oculto.")]
        treaties=[]; selectedTerritory=12; selectedNation="Neravia"; started=false; pendingSetup=true
    }
    func begin(name:String, capitalName:String, governmentName:String) {
        nationName=name.isEmpty ? "Axelia" : name
        capital=capitalName.isEmpty ? "Nova" : capitalName
        government=governmentName
        if let i=nations.firstIndex(where:{$0.isPlayer}) { nations[i].id=nationName; nations[i].name=nationName }
        for i in territories.indices where territories[i].owner == "Axelia" { territories[i].owner=nationName }
        add("Se proclama \(government.lowercased()) de \(nationName). La capital es \(capital).")
        started=true; pendingSetup=false
    }
    var selected: Territory { territories.first(where:{$0.id == selectedTerritory}) ?? territories[12] }
    var playerTerritories: Int { territories.filter{$0.owner == nationName}.count }
    func add(_ message:String) { chronicle.insert(Chronicle(year:year,text:message),at:0); if chronicle.count > 80 { chronicle.removeLast() } }
    func spend(_ amount:Int) -> Bool { guard gold >= amount else { add("Fondos insuficientes: necesitas \(amount) ◈."); return false }; gold -= amount; return true }
    func explore() {
        guard spend(120) else { return }
        let candidates=territories.indices.filter{!territories[$0].discovered}
        guard let i=candidates.randomElement() else { add("Los mapas conocidos ya cubren todo el continente."); return }
        territories[i].discovered=true
        add("Una expedición cartográfica descubre \(territories[i].name), una región de \(territories[i].biome.lowercased()).")
    }
    func build() {
        guard selected.owner == nationName else { add("Solo puedes construir en territorio propio."); return }
        guard spend(180) else { return }
        territories[selectedTerritory].level += 1
        territories[selectedTerritory].income += 12
        territories[selectedTerritory].food += 8
        add("Obras en \(selected.name): mejora de infraestructura al nivel \(territories[selectedTerritory].level).")
    }
    func farm() {
        guard selected.owner == nationName else { add("Necesitas controlar la región para desarrollar agricultura."); return }
        guard spend(130) else { return }
        territories[selectedTerritory].food += 35
        add("Se amplían los cultivos de \(selected.name).")
    }
    func research() {
        guard spend(220) else { return }
        science += 1
        if science >= 3 { science=0; technology += 1; add("¡Salto tecnológico! Axelia alcanza el nivel \(technology).") }
        else { add("Investigación financiada. Progreso científico: \(science)/3.") }
    }
    func recruit() {
        guard spend(160) else { return }
        army += 10
        add("Se incorporan 10 unidades al ejército. Fuerza total: \(army).")
    }
    func claim() {
        guard selected.discovered, selected.owner == nil else { add("La región no está disponible para reclamar."); return }
        guard spend(260) else { return }
        territories[selectedTerritory].claimedBy=nationName
        add("Axelia registra una reclamación sobre \(selected.name). La soberanía aún no está reconocida.")
    }
    func settle() {
        guard selected.claimedBy == nationName, selected.owner == nil else { add("Primero necesitas una reclamación válida."); return }
        guard spend(420) else { return }
        territories[selectedTerritory].owner=nationName
        territories[selectedTerritory].claimedBy=nil
        population += 12
        add("Se funda un asentamiento en \(selected.name). El territorio queda bajo control de Axelia, pendiente de reconocimiento internacional.")
    }
    func diplomacy(_ action:String) {
        guard spend(action == "Embajada" ? 100 : action == "Pacto comercial" ? 180 : action == "Alianza" ? 400 : 240) else { return }
        guard let i=nations.firstIndex(where:{$0.name == selectedNation}), !nations[i].isPlayer else { add("Selecciona una nación extranjera."); return }
        switch action {
        case "Embajada": nations[i].relation=min(100,nations[i].relation+8); add("Axelia establece una embajada en \(selectedNation). Las relaciones mejoran.")
        case "Pacto comercial": nations[i].relation=min(100,nations[i].relation+14); gold += 90; treaties.append("Comercio · \(selectedNation)"); add("Entra en vigor un pacto comercial con \(selectedNation).")
        case "Alianza":
            guard nations[i].relation >= 25 else { add("\(selectedNation) rechaza la alianza: la confianza todavía es insuficiente."); return }
            nations[i].relation=min(100,nations[i].relation+15); treaties.append("Alianza · \(selectedNation)"); add("Axelia y \(selectedNation) firman una alianza.")
        default: nations[i].relation=min(100,nations[i].relation+22); treaties.append("No agresión · \(selectedNation)"); add("Se firma un pacto de no agresión con \(selectedNation).")
        }
    }
    func recognizeBorder() {
        guard selected.owner == nationName else { add("Solo puedes solicitar reconocimiento para un territorio bajo tu control."); return }
        guard let i=nations.firstIndex(where:{$0.name == selectedNation}), !nations[i].isPlayer else { add("Selecciona una nación extranjera."); return }
        guard nations[i].relation >= -10 else { add("\(selectedNation) rechaza reconocer la frontera por las tensiones diplomáticas."); return }
        var recognised=territories[selectedTerritory].recognizedBy ?? []
        guard !recognised.contains(selectedNation) else { add("\(selectedNation) ya reconoce esta frontera."); return }
        recognised.append(selectedNation);territories[selectedTerritory].recognizedBy=recognised
        nations[i].relation=min(100,nations[i].relation+4)
        add("\(selectedNation) reconoce oficialmente la soberanía de Axelia sobre \(selected.name).")
    }
    func breakTreaty() {
        let marker="· \(selectedNation)"
        guard let index=treaties.firstIndex(where:{$0.hasSuffix(marker)}) else { add("No hay ningún tratado vigente con \(selectedNation)."); return }
        let treaty=treaties.remove(at:index)
        if let i=nations.firstIndex(where:{$0.name==selectedNation}) { nations[i].relation=max(-100,nations[i].relation-24) }
        add("Axelia rompe el tratado \(treaty). Las relaciones bilaterales se deterioran.")
    }
    func declareWar() {
        guard let i=nations.firstIndex(where:{$0.name == selectedNation}), !nations[i].isPlayer else { return }
        guard spend(300) else { return }
        if army <= nations[i].army { stability=max(0,stability-18); nations[i].relation -= 35; add("La declaración de guerra contra \(selectedNation) provoca una crisis: su ejército es superior. Pierdes estabilidad.") }
        else {
            nations[i].relation -= 65
            let loss=max(3,nations[i].army/3); army=max(0,army-loss)
            let target=territories.indices.first(where:{territories[$0].owner == nil && territories[$0].discovered})
            if let t=target { territories[t].owner=nationName; add("Victoria militar frente a \(selectedNation). Axelia ocupa \(territories[t].name). La ocupación no equivale a reconocimiento legal.") }
            else { add("La campaña contra \(selectedNation) termina sin cambios territoriales.") }
        }
    }
    func nextYear() {
        year += 1
        let owned=territories.filter{$0.owner == nationName}
        let income=owned.reduce(0){$0+$1.income} + population/3 + technology*12
        let harvest=owned.reduce(0){$0+$1.food}
        gold += income; food=max(0,food+harvest-population/2)
        if food > 0 { population += max(2,playerTerritories*2) } else { population=max(20,population-12); stability=max(0,stability-10); add("La escasez de alimentos golpea a la población. La estabilidad cae.") }
        stability=min(100,stability+2)
        for i in nations.indices where !nations[i].isPlayer {
            nations[i].treasury += 65 + nations[i].technology*10
            nations[i].population += 2 + nations[i].technology
            let roll=Int.random(in:0...99)
            if roll < 18 {
                if let t=territories.indices.filter({!territories[$0].discovered}).randomElement() {
                    territories[t].discovered=true
                    add("Los exploradores de \(nations[i].name) cartografían \(territories[t].name).")
                    if nations[i].treasury > 900 { territories[t].owner=nations[i].name; nations[i].treasury -= 240; add("\(nations[i].name) establece una colonia en \(territories[t].name).") }
                }
            } else if roll < 34 {
                if let t=territories.indices.filter({territories[$0].owner == nil && territories[$0].discovered}).randomElement(), nations[i].treasury > 500 {
                    territories[t].owner=nations[i].name; nations[i].treasury -= 220
                    add("\(nations[i].name) funda un asentamiento en \(territories[t].name).")
                }
            } else if roll < 50 {
                nations[i].technology += 1; add("Los sabios de \(nations[i].name) logran un avance tecnológico.")
            } else if roll < 65 {
                nations[i].army += 3; add("\(nations[i].name) amplía sus fuerzas armadas.")
            } else if roll < 78 {
                nations[i].relation=min(100,nations[i].relation+2)
                add("La diplomacia de \(nations[i].name) busca mejorar sus relaciones con Axelia.")
            } else if roll < 90 {
                nations[i].relation=max(-100,nations[i].relation-3)
                add("Una disputa diplomática enfría las relaciones con \(nations[i].name).")
            }
        }
        let event=Int.random(in:0...4)
        switch event {
        case 0: food += 100; add("Año \(year): cosecha excepcional en las tierras de Axelia.")
        case 1: gold += 100; add("Año \(year): los mercaderes aportan ingresos extraordinarios.")
        case 2: stability=max(0,stability-4); add("Año \(year): una disputa interna reduce la estabilidad.")
        case 3: science += 1; add("Año \(year): una escuela de Nova impulsa la investigación.")
        default: add("Año \(year): las fronteras permanecen tensas y los diplomáticos siguen negociando.")
        }
        add("Balance anual: +\(income) ◈, +\(harvest) alimentos. \(playerTerritories) territorios bajo control.")
    }
    func save() {
        let data=try? JSONEncoder().encode(SaveState(year:year,gold:gold,food:food,population:population,army:army,science:science,technology:technology,stability:stability,nationName:nationName,capital:capital,government:government,territories:territories,nations:nations,chronicle:chronicle,treaties:treaties))
        UserDefaults.standard.set(data,forKey:"realworld.save.v1"); add("Partida guardada en este iPad.")
    }
    func load() {
        guard let data=UserDefaults.standard.data(forKey:"realworld.save.v1"), let s=try? JSONDecoder().decode(SaveState.self,from:data) else { add("No hay ninguna partida guardada."); return }
        year=s.year; gold=s.gold; food=s.food; population=s.population; army=s.army; science=s.science; technology=s.technology; stability=s.stability; nationName=s.nationName; capital=s.capital; government=s.government; territories=s.territories; nations=s.nations; chronicle=s.chronicle; treaties=s.treaties; started=true; pendingSetup=false; add("Partida recuperada.")
    }
}
struct SaveState: Codable {
    var year:Int; var gold:Int; var food:Int; var population:Int; var army:Int; var science:Int; var technology:Int; var stability:Int
    var nationName:String; var capital:String; var government:String; var territories:[Territory]; var nations:[Nation]; var chronicle:[Chronicle]; var treaties:[String]
}

struct RootView: View {
    @EnvironmentObject var g: WorldGame
    @StateObject private var advanced = AdvancedSystems()
    var body: some View {
        ZStack {
            Color(red:0.035,green:0.055,blue:0.075).ignoresSafeArea()
            if g.pendingSetup { SetupView() } else {
                VStack(spacing:0) {
                    HeaderView().environmentObject(advanced)
                    TabView(selection:$g.selectedTab) {
                        WorldView().tag(0).tabItem { Label("Mundo",systemImage:"map") }
                        EconomyView().tag(1).tabItem { Label("Economía",systemImage:"chart.line.uptrend.xyaxis") }
                        DiplomacyView().tag(2).tabItem { Label("Diplomacia",systemImage:"person.2") }
                        MilitaryView().tag(3).tabItem { Label("Ejército",systemImage:"shield.lefthalf.filled") }
                        ChronicleView().tag(4).tabItem { Label("Crónica",systemImage:"scroll") }
                        CouncilView().tag(5).tabItem { Label("Consejo",systemImage:"building.columns") }
                        ResearchView().tag(6).tabItem { Label("Ciencia",systemImage:"atom") }
                        TradeView().tag(7).tabItem { Label("Comercio",systemImage:"shippingbox") }
                        ObjectivesView().tag(8).tabItem { Label("Objetivos",systemImage:"target") }
                    }.environmentObject(advanced)
                    .tint(Color(red:0.85,green:0.72,blue:0.42))
                }
            }
        }
    }
}
struct HeaderView: View {
    @EnvironmentObject var g:WorldGame
    @EnvironmentObject var advanced:AdvancedSystems
    var body: some View {
        VStack(spacing:10) {
            HStack {
                VStack(alignment:.leading,spacing:2) {
                    Text("REALWORLD").font(.system(size:22,weight:.black,design:.rounded)).tracking(2)
                    Text("\(g.nationName.uppercased())  ·  AÑO \(g.year)").font(.system(size:10,weight:.bold)).tracking(2).foregroundStyle(.secondary)
                }
                Spacer()
                Button { g.save(); advanced.save() } label:{Image(systemName:"square.and.arrow.down").font(.title3).padding(10).background(.white.opacity(0.08),in:Circle())}
                Button { g.load(); advanced.restore() } label:{Image(systemName:"arrow.clockwise").font(.title3).padding(10).background(.white.opacity(0.08),in:Circle())}
            }
            HStack(spacing:7) {
                Metric(label:"TESORO",value:"\(g.gold)",symbol:"◈")
                Metric(label:"COMIDA",value:"\(g.food)",symbol:"✳")
                Metric(label:"POBLACIÓN",value:"\(g.population)",symbol:"♟")
                Metric(label:"EJÉRCITO",value:"\(g.army)",symbol:"⚔")
                Metric(label:"ESTABILIDAD",value:"\(g.stability)%",symbol:"◆")
            }
        }.padding(.horizontal,14).padding(.top,8).padding(.bottom,10).background(Color.white.opacity(0.035))
    }
}
struct Metric:View {
    let label:String;let value:String;let symbol:String
    var body:some View { VStack(alignment:.leading,spacing:3){Text(label).font(.system(size:8,weight:.bold)).foregroundStyle(.secondary);Text("\(symbol) \(value)").font(.system(size:13,weight:.bold,design:.rounded)).lineLimit(1).minimumScaleFactor(0.65)}.frame(maxWidth:.infinity,alignment:.leading).padding(8).background(.white.opacity(0.055),in:RoundedRectangle(cornerRadius:9)) }
}
struct SetupView:View {
    @EnvironmentObject var g:WorldGame
    @State private var name="Axelia";@State private var capital="Nova";@State private var government="República";@State private var terrain="Continente diverso"
    let governments=["Monarquía","República","Democracia","Dictadura","Consejo tribal"]
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:18) {
                Text("REALWORLD").font(.system(size:34,weight:.black,design:.rounded)).tracking(3)
                Text("DAWN OF NATIONS").font(.caption.bold()).tracking(4).foregroundStyle(.yellow)
                Text("Tu historia empieza aquí.").font(.title2.bold())
                Text("Funda un estado, explora territorios desconocidos y negocia con potencias que tienen sus propios intereses.")
                GroupBox("IDENTIDAD NACIONAL") {
                    VStack(alignment:.leading,spacing:12) {
                        TextField("Nombre del país",text:$name).textFieldStyle(.roundedBorder)
                        TextField("Capital",text:$capital).textFieldStyle(.roundedBorder)
                        Picker("Gobierno",selection:$government){ForEach(governments,id:\.self){Text($0)}}
                        Picker("Geografía inicial",selection:$terrain){Text("Continente diverso").tag("Continente diverso");Text("Costa e islas").tag("Costa e islas");Text("Montañas y valles").tag("Montañas y valles");Text("Bosques y ríos").tag("Bosques y ríos")}
                    }.padding(.vertical,5)
                }
                GroupBox("EL MUNDO") {
                    VStack(alignment:.leading,spacing:8) {
                        Label("100 regiones con biomas y recursos distintos",systemImage:"map")
                        Label("4 naciones rivales con economías e IA",systemImage:"person.3")
                        Label("Exploración, reclamaciones y colonización",systemImage:"safari")
                        Label("Diplomacia, tratados, conflictos y tecnología",systemImage:"globe.europe.africa")
                        Label("Guardado local de partidas",systemImage:"externaldrive")
                    }.frame(maxWidth:.infinity,alignment:.leading).padding(.vertical,5)
                }
                Button { g.begin(name:name,capitalName:capital,governmentName:government) } label:{Text("FUNDAR MI PAÍS  →").font(.headline).frame(maxWidth:.infinity).padding(15).background(Color.yellow.opacity(0.85),in:RoundedRectangle(cornerRadius:12)).foregroundStyle(.black)}
            }.padding(22)
        }
    }
}
struct WorldView:View {
    @EnvironmentObject var g:WorldGame
    @EnvironmentObject var advanced:AdvancedSystems
    @State private var globe=false
    var body:some View {
        ScrollView {
            VStack(alignment:.leading,spacing:12) {
                HStack { Text("CARTOGRAFÍA").font(.caption.bold()).tracking(3);Spacer();Picker("Vista",selection:$globe){Text("2D").tag(false);Text("3D").tag(true)}.pickerStyle(.segmented).frame(width:120) }
                if globe { GlobeView(territories:g.territories,selectedTerritory:$g.selectedTerritory).frame(height:330).clipShape(RoundedRectangle(cornerRadius:16)) }
                else { MapGrid().frame(height:540).clipShape(RoundedRectangle(cornerRadius:16)) }
                VStack(alignment:.leading,spacing:6) {
                    Text("REGIÓN SELECCIONADA").font(.caption.bold()).tracking(2).foregroundStyle(.secondary)
                    HStack { VStack(alignment:.leading,spacing:3){Text(g.selected.name).font(.title3.bold());Text("\(g.selected.biome) · Nivel \(g.selected.level)").font(.caption).foregroundStyle(.secondary)};Spacer();Text(g.selected.owner == g.nationName ? ((g.selected.recognizedBy?.isEmpty == false) ? "Soberanía reconocida" : "Control nacional") : (g.selected.owner ?? (g.selected.claimedBy == nil ? "Sin soberanía" : "Reclamado"))).font(.caption.bold()).padding(8).background(.white.opacity(0.08),in:Capsule()) }
                    Text(g.selected.discovered ? "Región cartografiada. Recursos estimados: \(g.selected.food) alimentos y \(g.selected.income) ◈ de ingreso potencial." : "Zona sin explorar. No se conocen sus recursos ni su situación política.").font(.caption).foregroundStyle(.secondary)
                    HStack { GameAction("Explorar","safari","120 ◈"){g.explore()};GameAction("Reclamar","flag","260 ◈"){g.claim()};GameAction("Colonizar","house","420 ◈"){g.settle()} }
                    HStack { GameAction("Construir","hammer","180 ◈"){g.build()};GameAction("Agricultura","leaf","130 ◈"){g.farm()} }
                }.padding(13).background(.white.opacity(0.045),in:RoundedRectangle(cornerRadius:14))
                Button { advanced.advance(game:g); g.nextYear() } label:{Label("TERMINAR AÑO  ·  SIMULAR EL MUNDO",systemImage:"forward.end.fill").font(.headline).frame(maxWidth:.infinity).padding(14).background(Color.yellow.opacity(0.85),in:RoundedRectangle(cornerRadius:12)).foregroundStyle(.black)}
            }.padding(14)
        }
    }
}
struct MapGrid:View {
    @EnvironmentObject var g:WorldGame
    let cols=Array(repeating:GridItem(.flexible(),spacing:4),count:8)
    var body:some View {
        ScrollView {
        LazyVGrid(columns:cols,spacing:4) {
            ForEach(g.territories) { t in
                Button { g.selectedTerritory=t.id } label:{
                    VStack(spacing:5) {
                        Image(systemName:icon(t)).font(.title2)
                        Text(t.discovered ? t.name : "???").font(.system(size:8,weight:.bold)).lineLimit(2).multilineTextAlignment(.center)
                        Text(t.owner == g.nationName ? "AX" : t.owner.map{String($0.prefix(3)).uppercased()} ?? (t.claimedBy == g.nationName ? "CLAIM" : "—")).font(.system(size:7,weight:.black))
                    }.foregroundStyle(.white).frame(maxWidth:.infinity).frame(height:59).background(color(t),in:RoundedRectangle(cornerRadius:7)).overlay(RoundedRectangle(cornerRadius:7).stroke(g.selectedTerritory == t.id ? .yellow : .white.opacity(0.12),lineWidth:g.selectedTerritory == t.id ? 2 : 1))
                }.buttonStyle(.plain)
            }
        }.padding(8)
        }.background(LinearGradient(colors:[Color(red:0.05,green:0.2,blue:0.25),Color(red:0.07,green:0.13,blue:0.17)],startPoint:.topLeading,endPoint:.bottomTrailing))
    }
    func icon(_ t:Territory)->String { guard t.discovered else{return "questionmark"};switch t.biome {case "Bosque","Selva","Bosque boreal":return "tree.fill";case "Montaña","Tierras altas":return "mountain.2.fill";case "Costa","Bahía","Arrecife","Fiordo","Islas":return "water.waves";case "Desierto","Cañón":return "sun.max.fill";default:return "leaf.fill"} }
    func color(_ t:Territory)->Color {
        if !t.discovered{return Color.black.opacity(0.48)}
        if t.owner == g.nationName{return Color(red:0.49,green:0.38,blue:0.17)}
        if t.claimedBy == g.nationName{return Color.yellow.opacity(0.65)}
        if let owner=t.owner { return owner=="Neravia" ? .blue.opacity(0.65) : owner=="Varkos" ? .red.opacity(0.65) : owner=="Eldoria" ? .green.opacity(0.65) : .orange.opacity(0.65) }
        return Color(red:0.22,green:0.34,blue:0.31)
    }
}
struct GlobeView:UIViewRepresentable {
    let territories:[Territory]
    @Binding var selectedTerritory:Int
    func makeCoordinator()->Coordinator { Coordinator(self) }
    final class Coordinator:NSObject {
        var parent:GlobeView
        init(_ parent:GlobeView){self.parent=parent}
        @objc func tapped(_ gesture:UITapGestureRecognizer) {
            guard let view=gesture.view as? SCNView else{return}
            let point=gesture.location(in:view)
            for hit in view.hitTest(point,options:nil) {
                if let name=hit.node.name, name.hasPrefix("territory_"), let id=Int(name.replacingOccurrences(of:"territory_",with:"")) { parent.selectedTerritory=id; return }
            }
        }
    }
    func makeUIView(context:Context)->SCNView {
        let v=SCNView();let scene=SCNScene();v.scene=scene;v.backgroundColor=UIColor(red:0.025,green:0.07,blue:0.12,alpha:1);v.allowsCameraControl=true;v.autoenablesDefaultLighting=true
        let root=scene.rootNode
        let tap=UITapGestureRecognizer(target:context.coordinator,action:#selector(Coordinator.tapped(_:)))
        v.addGestureRecognizer(tap)
        let sphere=SCNSphere(radius:1.35);sphere.segmentCount=72
        let mat=SCNMaterial();mat.diffuse.contents=UIColor(red:0.08,green:0.31,blue:0.29,alpha:1);mat.specular.contents=UIColor.white;mat.shininess=0.5;sphere.materials=[mat]
        let planet=SCNNode(geometry:sphere);root.addChildNode(planet)
        let wire=SCNSphere(radius:1.36);wire.segmentCount=36;let wm=SCNMaterial();wm.fillMode = .lines;wm.diffuse.contents=UIColor(red:0.55,green:0.76,blue:0.68,alpha:0.2);wm.emission.contents=UIColor(red:0.25,green:0.5,blue:0.43,alpha:0.35);wire.materials=[wm];planet.addChildNode(SCNNode(geometry:wire))
        let landColor=UIColor(red:0.31,green:0.49,blue:0.34,alpha:1)
        let plates:[(Float,Float,Float,Float,Float,Float)]=[(-0.62,0.28,1.36,0.42,0.23,0.17),(-0.15,0.62,1.36,0.31,0.16,0.12),(0.48,0.30,1.36,0.36,0.20,0.15),(0.78,-0.28,1.36,0.25,0.18,0.12),(-0.45,-0.48,1.36,0.32,0.20,0.13),(0.10,-0.10,1.36,0.28,0.16,0.12),(0.65,0.66,1.36,0.22,0.14,0.11)]
        for (lat,lon,r,sx,sy,sz) in plates {
            let land=SCNSphere(radius:1);land.segmentCount=28
            let lm=SCNMaterial();lm.diffuse.contents=landColor;lm.isDoubleSided=true;land.materials=[lm]
            let node=SCNNode(geometry:land);node.scale=SCNVector3(sx,sy,sz)
            node.position=SCNVector3(r*cos(lat)*sin(lon),r*sin(lat),r*cos(lat)*cos(lon))
            node.look(at:SCNVector3(0,0,0));planet.addChildNode(node)
        }
        for (i,t) in territories.enumerated() where t.discovered {
            let patch=SCNSphere(radius:t.id == selectedTerritory ? 0.19 : 0.12 + CGFloat(t.level)*0.018);patch.segmentCount=16
            let pm=SCNMaterial();pm.diffuse.contents=UIColor(red:0.72,green:0.62,blue:0.35,alpha:1);pm.emission.contents=UIColor(red:0.18,green:0.12,blue:0.04,alpha:0.35);patch.materials=[pm]
            let n=SCNNode(geometry:patch)
            n.name="territory_\\(t.id)"
            let lat=Double((t.id/10)-5)*0.20;let lon=Double((t.id%10)-5)*0.32
            let r=1.38
            n.position=SCNVector3(Float(r*cos(lat)*sin(lon)),Float(r*sin(lat)),Float(r*cos(lat)*cos(lon)))
            planet.addChildNode(n)
        }
        let light=SCNNode();light.light=SCNLight();light.light?.type = .omni;light.position=SCNVector3(3,3,5);root.addChildNode(light)
        let camera=SCNNode();camera.camera=SCNCamera();camera.position=SCNVector3(0,0,4.2);root.addChildNode(camera)
        planet.runAction(.repeatForever(.rotateBy(x:0.04,y:2 * .pi,z:0,duration:42)))
        return v
    }
    func updateUIView(_ uiView:SCNView,context:Context){context.coordinator.parent=self}
}
struct GameAction:View {
    let title:String;let icon:String;let cost:String;let action:()->Void
    init(_ title:String,_ icon:String,_ cost:String,_ action:@escaping()->Void){self.title=title;self.icon=icon;self.cost=cost;self.action=action}
    var body:some View { Button(action:action){VStack(spacing:4){Image(systemName:icon);Text(title).font(.system(size:10,weight:.bold));Text(cost).font(.system(size:9)).foregroundStyle(.secondary)}.frame(maxWidth:.infinity).padding(9).background(.white.opacity(0.07),in:RoundedRectangle(cornerRadius:9))}.buttonStyle(.plain) }
}
struct EconomyView:View {
    @EnvironmentObject var g:WorldGame
    var body:some View { ScrollView { VStack(alignment:.leading,spacing:14) {
        Text("ECONOMÍA NACIONAL").font(.caption.bold()).tracking(3)
        HStack { Metric(label:"TESORO",value:"\(g.gold)",symbol:"◈");Metric(label:"ALIMENTOS",value:"\(g.food)",symbol:"✳");Metric(label:"CIENCIA",value:"\(g.science)/3",symbol:"⚗") }
        GroupBox("PRODUCCIÓN") {
            VStack(alignment:.leading,spacing:10) {
                row("Territorios controlados","\(g.playerTerritories)")
                row("Ingresos base por año","+\(g.territories.filter{$0.owner == g.nationName}.reduce(0){$0+$1.income}) ◈")
                row("Población","\(g.population)")
                row("Nivel tecnológico","\(g.technology)")
                row("Estabilidad","\(g.stability)%")
            }.padding(.vertical,5)
        }
        GroupBox("INVERSIONES") {
            VStack(spacing:10) {
                GameAction("Investigación","flask","220 ◈"){g.research()}
                GameAction("Reclutar 10 unidades","person.3","160 ◈"){g.recruit()}
                Text("Cada inversión se descuenta inmediatamente. La investigación requiere tres proyectos para desbloquear un nivel tecnológico.").font(.caption).foregroundStyle(.secondary)
            }.padding(.vertical,5)
        }
        Text("La economía se actualiza al terminar cada año. Los ingresos dependen de los territorios, la población y la tecnología.").font(.caption).foregroundStyle(.secondary)
    }.padding(14)} }
    func row(_ a:String,_ b:String)->some View { HStack{Text(a);Spacer();Text(b).bold().monospacedDigit()}.font(.subheadline) }
}
struct DiplomacyView:View {
    @EnvironmentObject var g:WorldGame
    var body:some View { ScrollView { VStack(alignment:.leading,spacing:13) {
        Text("RELACIONES INTERNACIONALES").font(.caption.bold()).tracking(2)
        ForEach(g.nations.filter{!$0.isPlayer}) { n in
            Button { g.selectedNation=n.name } label:{
                HStack(spacing:12) {
                    Circle().fill(n.color=="red" ? .red : n.color=="blue" ? .blue : n.color=="green" ? .green : .orange).frame(width:13,height:13)
                    VStack(alignment:.leading,spacing:3){Text(n.name).font(.headline);Text("\(n.attitude) · Población \(n.population) · Ejército \(n.army)").font(.caption).foregroundStyle(.secondary)}
                    Spacer();Text(n.relation > 25 ? "Amistosa" : n.relation < -20 ? "Tensa" : "Neutral").font(.caption.bold()).foregroundStyle(n.relation < -20 ? .red : .green)
                }.padding(12).background(g.selectedNation == n.name ? .yellow.opacity(0.13) : .white.opacity(0.05),in:RoundedRectangle(cornerRadius:11)).overlay(RoundedRectangle(cornerRadius:11).stroke(g.selectedNation == n.name ? .yellow : .clear,lineWidth:1))
            }.buttonStyle(.plain)
        }
        GroupBox("ACCIONES CON \(g.selectedNation.uppercased())") {
            VStack(spacing:8) {
                GameAction("Abrir embajada","building.2","100 ◈"){g.diplomacy("Embajada")}
                GameAction("Pacto comercial","shippingbox","180 ◈"){g.diplomacy("Pacto comercial")}
                GameAction("No agresión","handshake","240 ◈"){g.diplomacy("No agresión")}
                GameAction("Alianza","person.3.sequence","400 ◈"){g.diplomacy("Alianza")}
                GameAction("Reconocer frontera","checkmark.seal","Gratis"){g.recognizeBorder()}
                GameAction("Romper tratado","xmark.seal","Coste diplomático"){g.breakTreaty()}
                GameAction("Declarar guerra","flag.slash","300 ◈"){g.declareWar()}
            }.padding(.vertical,5)
        }
        GroupBox("TRATADOS VIGENTES") { if g.treaties.isEmpty {Text("Aún no hay tratados firmados.").font(.caption).foregroundStyle(.secondary)} else {ForEach(g.treaties,id:\.self){Text("• \($0)").font(.caption)}} }
        Text("Los países rivales actúan de forma autónoma: amplían sus territorios, invierten en tecnología y refuerzan sus ejércitos al avanzar los años.").font(.caption).foregroundStyle(.secondary)
    }.padding(14)} }
}
struct MilitaryView:View {
    @EnvironmentObject var g:WorldGame
    var body:some View { ScrollView { VStack(alignment:.leading,spacing:14) {
        Text("DEFENSA Y FUERZAS ARMADAS").font(.caption.bold()).tracking(2)
        HStack { Metric(label:"UNIDADES",value:"\(g.army)",symbol:"⚔");Metric(label:"TECNOLOGÍA",value:"\(g.technology)",symbol:"✦");Metric(label:"ESTABILIDAD",value:"\(g.stability)%",symbol:"◆") }
        GroupBox("RECLUTAMIENTO") { VStack(alignment:.leading,spacing:9) {
            Text("Reclutar 10 unidades cuesta 160 ◈. Mantener un ejército grande refuerza tu posición, pero una guerra puede reducir tus fuerzas y tu estabilidad.")
            GameAction("Reclutar unidades","person.3.fill","160 ◈"){g.recruit()}
        }.padding(.vertical,5) }
        GroupBox("SITUACIÓN GEOPOLÍTICA") {
            ForEach(g.nations.filter{!$0.isPlayer}) { n in HStack {Text(n.name);Spacer();Text("Fuerza \(n.army)").bold();Text(n.army > g.army ? "Superior" : "Inferior").font(.caption).foregroundStyle(n.army > g.army ? .red : .green)}.font(.caption).padding(.vertical,4) }
        }
        Text("La ocupación militar representa control efectivo, no soberanía reconocida. Las reclamaciones y los tratados siguen teniendo efectos diplomáticos.").font(.caption).foregroundStyle(.secondary)
    }.padding(14)} }
}
struct ChronicleView:View {
    @EnvironmentObject var g:WorldGame
    var body:some View { ScrollView { VStack(alignment:.leading,spacing:12) {
        Text("CRÓNICA DEL MUNDO").font(.caption.bold()).tracking(3)
        ForEach(g.chronicle) { item in HStack(alignment:.top,spacing:10) {
            Text(String(format:"%03d",item.year)).font(.caption.monospaced().bold()).foregroundStyle(.yellow).frame(width:35,alignment:.leading)
            Text(item.text).font(.subheadline)
        }.padding(10).frame(maxWidth:.infinity,alignment:.leading).background(.white.opacity(0.045),in:RoundedRectangle(cornerRadius:9)) }
    }.padding(14)} }
}
