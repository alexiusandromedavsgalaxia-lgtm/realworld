import SwiftUI

struct Policy: Identifiable, Codable {
    var id: String
    var title: String
    var detail: String
    var cost: Int
    var stability: Int
    var growth: Int
    var active: Bool
}
struct Research: Identifiable, Codable {
    var id: String
    var title: String
    var detail: String
    var cost: Int
    var unlocked: Bool
    var completed: Bool
}
struct TradeRoute: Identifiable, Codable {
    var id: String
    var partner: String
    var good: String
    var yearlyGold: Int
    var yearlyFood: Int
    var active: Bool
}
struct Objective: Identifiable, Codable {
    var id: String
    var title: String
    var detail: String
    var target: Int
    var progress: Int
    var reward: Int
    var completed: Bool
}

@MainActor final class AdvancedSystems: ObservableObject {
    @Published var taxRate = 12
    @Published var budgetScience = 25
    @Published var budgetInfrastructure = 25
    @Published var budgetWelfare = 25
    @Published var budgetDefense = 25
    @Published var policies: [Policy] = [
        Policy(id:"schools",title:"Educación pública",detail:"Mejora el crecimiento científico anual.",cost:180,stability:3,growth:0,active:false),
        Policy(id:"roads",title:"Red de caminos",detail:"Aumenta los ingresos de los territorios desarrollados.",cost:220,stability:1,growth:2,active:false),
        Policy(id:"granaries",title:"Graneros estatales",detail:"Reduce el riesgo de crisis alimentarias.",cost:160,stability:4,growth:1,active:false),
        Policy(id:"civic",title:"Carta de derechos",detail:"Refuerza la legitimidad y la estabilidad.",cost:200,stability:8,growth:0,active:false)
    ]
    @Published var research: [Research] = [
        Research(id:"agriculture",title:"Agricultura avanzada",detail:"Mejora el rendimiento de alimentos.",cost:2,unlocked:true,completed:false),
        Research(id:"navigation",title:"Navegación oceánica",detail:"Permite expediciones más eficientes.",cost:2,unlocked:true,completed:false),
        Research(id:"administration",title:"Administración civil",detail:"Aumenta los ingresos fiscales.",cost:3,unlocked:true,completed:false),
        Research(id:"engineering",title:"Ingeniería",detail:"Desbloquea infraestructuras avanzadas.",cost:4,unlocked:false,completed:false),
        Research(id:"medicine",title:"Medicina pública",detail:"Mejora el crecimiento y la resiliencia.",cost:4,unlocked:false,completed:false),
        Research(id:"cartography",title:"Cartografía científica",detail:"Amplía el alcance de exploración.",cost:5,unlocked:false,completed:false),
        Research(id:"industry",title:"Industria mecanizada",detail:"Multiplica la producción económica.",cost:6,unlocked:false,completed:false)
    ]
    @Published var routes: [TradeRoute] = []
    @Published var objectives: [Objective] = [
        Objective(id:"firstcolony",title:"Más allá de Nova",detail:"Funda un segundo territorio.",target:2,progress:1,reward:250,completed:false),
        Objective(id:"science",title:"La era del conocimiento",detail:"Alcanza tecnología de nivel 3.",target:3,progress:1,reward:300,completed:false),
        Objective(id:"diplomat",title:"Voz internacional",detail:"Firma dos acuerdos diplomáticos.",target:2,progress:0,reward:220,completed:false),
        Objective(id:"population",title:"Una nación próspera",detail:"Alcanza 200 habitantes.",target:200,progress:128,reward:350,completed:false)
    ]
    @Published var policiesLog: [String] = []
    @Published var eventChoices: [String] = []
    @Published var lastBudgetMessage = "El presupuesto está equilibrado."
    @Published var completedProjects = 0

    func setBudget(_ science:Int,_ infrastructure:Int,_ welfare:Int,_ defense:Int) {
        budgetScience=science; budgetInfrastructure=infrastructure; budgetWelfare=welfare; budgetDefense=defense
        let total=science+infrastructure+welfare+defense
        lastBudgetMessage = total == 100 ? "Presupuesto equilibrado: 100% asignado." : "El presupuesto suma \(total)%. Ajusta las partidas hasta llegar al 100%."
    }
    func enact(_ id:String, game:WorldGame) {
        guard let i=policies.firstIndex(where:{$0.id==id}), !policies[i].active else{return}
        guard game.gold >= policies[i].cost else {game.add("No hay fondos suficientes para aprobar \(policies[i].title).");return}
        game.gold -= policies[i].cost; policies[i].active=true
        game.stability=min(100,game.stability+policies[i].stability)
        policiesLog.insert(policies[i].title,at:0)
        game.add("El Consejo aprueba: \(policies[i].title). \(policies[i].detail)")
    }
    func completeResearch(_ id:String,game:WorldGame) {
        guard let i=research.firstIndex(where:{$0.id==id}), research[i].unlocked, !research[i].completed else{return}
        guard game.science >= research[i].cost else {game.add("Falta ciencia para investigar \(research[i].title).");return}
        game.science -= research[i].cost; research[i].completed=true; completedProjects += 1
        game.add("Investigación completada: \(research[i].title).")
        if id=="agriculture" { game.food += 140 }
        if id=="administration" { game.gold += 180 }
        if id=="medicine" { game.population += 18 }
        if id=="engineering" { game.territories.indices.filter{game.territories[$0].owner == game.nationName}.forEach{game.territories[$0].income += 8} }
        if id=="industry" { game.gold += 260 }
        if id=="navigation" { game.territories.indices.filter{!game.territories[$0].discovered}.prefix(2).forEach{game.territories[$0].discovered=true} }
        if id=="cartography" { game.territories.indices.filter{!game.territories[$0].discovered}.prefix(3).forEach{game.territories[$0].discovered=true} }
        if id=="agriculture" || id=="navigation" { unlock("engineering") }
        if id=="administration" || id=="engineering" { unlock("medicine") }
        if id=="medicine" || id=="cartography" { unlock("industry") }
        if id=="engineering" { unlock("cartography") }
    }
    func unlock(_ id:String) { if let i=research.firstIndex(where:{$0.id==id}) { research[i].unlocked=true } }
    func openTrade(partner:String,game:WorldGame) {
        guard !routes.contains(where:{$0.partner==partner && $0.active}) else {game.add("Ya existe una ruta comercial activa con \(partner).");return}
        guard game.gold >= 150 else {game.add("Necesitas 150 ◈ para organizar la ruta comercial.");return}
        game.gold -= 150
        let route=TradeRoute(id:UUID().uuidString,partner:partner,good:"Intercambio general",yearlyGold:55,yearlyFood:35,active:true)
        routes.append(route);game.add("Se abre una ruta comercial con \(partner).")
        if let i=game.nations.firstIndex(where:{$0.name==partner}) {game.nations[i].relation=min(100,game.nations[i].relation+10)}
    }
    func closeTrade(_ id:String,game:WorldGame) {
        guard let i=routes.firstIndex(where:{$0.id==id}) else{return}
        routes[i].active=false;game.add("Se cierra la ruta comercial con \(routes[i].partner).")
    }
    func restore() {
        guard let data=UserDefaults.standard.data(forKey:"realworld.advanced.v1"), let saved=try? JSONDecoder().decode(AdvancedSave.self,from:data) else { return }
        taxRate=saved.taxRate;budgetScience=saved.budgetScience;budgetInfrastructure=saved.budgetInfrastructure;budgetWelfare=saved.budgetWelfare;budgetDefense=saved.budgetDefense
        policies=saved.policies;research=saved.research;routes=saved.routes;objectives=saved.objectives;policiesLog=saved.policiesLog
    }
    func save() {
        let saved=AdvancedSave(taxRate:taxRate,budgetScience:budgetScience,budgetInfrastructure:budgetInfrastructure,budgetWelfare:budgetWelfare,budgetDefense:budgetDefense,policies:policies,research:research,routes:routes,objectives:objectives,policiesLog:policiesLog)
        UserDefaults.standard.set(try? JSONEncoder().encode(saved),forKey:"realworld.advanced.v1")
    }
    func advance(game:WorldGame) {
        let total=budgetScience+budgetInfrastructure+budgetWelfare+budgetDefense
        if total == 100 {
            game.gold += budgetInfrastructure/5
            game.science += budgetScience/25
            game.stability=min(100,game.stability+budgetWelfare/25)
            game.army += budgetDefense/50
        } else { game.stability=max(0,game.stability-2);game.add("El presupuesto no suma 100%. La administración pierde eficiencia.") }
        game.gold += max(0,(taxRate-10)*game.population/30)
        for route in routes where route.active {game.gold += route.yearlyGold;game.food += route.yearlyFood}
        for i in objectives.indices where !objectives[i].completed {
            switch objectives[i].id {
            case "firstcolony": objectives[i].progress=game.playerTerritories
            case "science": objectives[i].progress=game.technology
            case "diplomat": objectives[i].progress=game.treaties.count
            case "population": objectives[i].progress=game.population
            default: break
            }
            if objectives[i].progress >= objectives[i].target {
                objectives[i].completed=true;game.gold += objectives[i].reward
                game.add("Objetivo completado: \(objectives[i].title). Recompensa: \(objectives[i].reward) ◈.")
            }
        }
        save()
    }
}
struct AdvancedSave:Codable {
    var taxRate:Int;var budgetScience:Int;var budgetInfrastructure:Int;var budgetWelfare:Int;var budgetDefense:Int
    var policies:[Policy];var research:[Research];var routes:[TradeRoute];var objectives:[Objective];var policiesLog:[String]
}

struct CouncilView:View {
    @EnvironmentObject var g:WorldGame
    @EnvironmentObject var a:AdvancedSystems
    var total:Int {a.budgetScience+a.budgetInfrastructure+a.budgetWelfare+a.budgetDefense}
    var body:some View {
        ScrollView { VStack(alignment:.leading,spacing:15) {
            Text("CONSEJO DE ESTADO").font(.caption.bold()).tracking(3)
            Text("Gobierno de \(g.nationName)").font(.title2.bold())
            GroupBox("POLÍTICA FISCAL") {
                VStack(alignment:.leading,spacing:9) {
                    HStack {Text("Tipo impositivo");Spacer();Text("\(a.taxRate)%").bold()}
                    Slider(value:Binding(get:{Double(a.taxRate)},set:{a.taxRate=Int($0)}),in:5...25,step:1).tint(.yellow)
                    Text("Un impuesto mayor aumenta la recaudación, pero puede tensionar la estabilidad si se mantiene demasiado alto.").font(.caption).foregroundStyle(.secondary)
                }.padding(.vertical,5)
            }
            GroupBox("PRESUPUESTO ANUAL · \(total)%") {
                VStack(spacing:12) {
                    budgetRow("Ciencia",a.budgetScience){a.setBudget($0,a.budgetInfrastructure,a.budgetWelfare,a.budgetDefense)}
                    budgetRow("Infraestructura",a.budgetInfrastructure){a.setBudget(a.budgetScience,$0,a.budgetWelfare,a.budgetDefense)}
                    budgetRow("Bienestar",a.budgetWelfare){a.setBudget(a.budgetScience,a.budgetInfrastructure,$0,a.budgetDefense)}
                    budgetRow("Defensa",a.budgetDefense){a.setBudget(a.budgetScience,a.budgetInfrastructure,a.budgetWelfare,$0)}
                    Text(a.lastBudgetMessage).font(.caption).foregroundStyle(total==100 ? .green : .orange)
                    Button("REPARTO EQUILIBRADO") {a.setBudget(25,25,25,25)}.font(.caption.bold())
                }.padding(.vertical,5)
            }
            GroupBox("REFORMAS") {
                ForEach(a.policies) { p in
                    VStack(alignment:.leading,spacing:6) {
                        HStack {Text(p.title).bold();Spacer();Text(p.active ? "APROBADA" : "\(p.cost) ◈").font(.caption.bold()).foregroundStyle(p.active ? .green : .secondary)}
                        Text(p.detail).font(.caption).foregroundStyle(.secondary)
                        if !p.active {Button("Aprobar reforma"){a.enact(p.id,game:g)}.font(.caption.bold())}
                    }.padding(.vertical,6)
                    Divider()
                }
            }
        }.padding(14)}
    }
    func budgetRow(_ title:String,_ value:Int,_ change:@escaping(Int)->Void)->some View {
        VStack(alignment:.leading,spacing:3){HStack{Text(title);Spacer();Text("\(value)%").monospacedDigit().bold()};Slider(value:Binding(get:{Double(value)},set:{change(Int($0))}),in:0...100,step:5).tint(.yellow)}.font(.subheadline)
    }
}
struct ResearchView:View {
    @EnvironmentObject var g:WorldGame
    @EnvironmentObject var a:AdvancedSystems
    var body:some View {
        ScrollView {VStack(alignment:.leading,spacing:13) {
            Text("ÁRBOL TECNOLÓGICO").font(.caption.bold()).tracking(3)
            HStack {Text("Ciencia disponible");Spacer();Text("\(g.science) ⚗").bold()}
            ForEach(a.research) { r in
                VStack(alignment:.leading,spacing:7) {
                    HStack {Text(r.title).font(.headline);Spacer();Text(r.completed ? "COMPLETADA" : r.unlocked ? "\(r.cost) ⚗" : "BLOQUEADA").font(.caption.bold()).foregroundStyle(r.completed ? .green : .secondary)}
                    Text(r.detail).font(.caption).foregroundStyle(.secondary)
                    if r.unlocked && !r.completed {Button("Investigar"){a.completeResearch(r.id,game:g)}.font(.caption.bold())}
                }.padding(12).frame(maxWidth:.infinity,alignment:.leading).background(.white.opacity(0.05),in:RoundedRectangle(cornerRadius:11))
            }
        }.padding(14)}
    }
}
struct TradeView:View {
    @EnvironmentObject var g:WorldGame
    @EnvironmentObject var a:AdvancedSystems
    var body:some View {
        ScrollView {VStack(alignment:.leading,spacing:13) {
            Text("COMERCIO INTERNACIONAL").font(.caption.bold()).tracking(3)
            Text("Las rutas comerciales aportan ingresos y alimentos cada año, y mejoran las relaciones bilaterales.").font(.caption).foregroundStyle(.secondary)
            ForEach(g.nations.filter{!$0.isPlayer}) { n in
                HStack {
                    VStack(alignment:.leading,spacing:3){Text(n.name).bold();Text("Relación diplomática: \(n.relation)").font(.caption).foregroundStyle(.secondary)}
                    Spacer()
                    if a.routes.contains(where:{$0.partner==n.name && $0.active}) {Text("RUTA ACTIVA").font(.caption.bold()).foregroundStyle(.green)}
                    else {Button("Abrir · 150 ◈"){a.openTrade(partner:n.name,game:g)}.font(.caption.bold())}
                }.padding(12).background(.white.opacity(0.05),in:RoundedRectangle(cornerRadius:10))
            }
            GroupBox("RUTAS EN FUNCIONAMIENTO") {
                if a.routes.filter({$0.active}).isEmpty {Text("Todavía no hay rutas comerciales.").font(.caption).foregroundStyle(.secondary)}
                ForEach(a.routes.filter{$0.active}) { r in
                    HStack {VStack(alignment:.leading){Text(r.partner).bold();Text("+\(r.yearlyGold) ◈ · +\(r.yearlyFood) comida/año").font(.caption).foregroundStyle(.secondary)};Spacer();Button("Cerrar"){a.closeTrade(r.id,game:g)}.font(.caption)}
                }
            }
        }.padding(14)}
    }
}
struct ObjectivesView:View {
    @EnvironmentObject var a:AdvancedSystems
    var body:some View {
        ScrollView {VStack(alignment:.leading,spacing:13) {
            Text("OBJETIVOS NACIONALES").font(.caption.bold()).tracking(3)
            ForEach(a.objectives) { o in
                VStack(alignment:.leading,spacing:6) {
                    HStack {Text(o.title).bold();Spacer();Text(o.completed ? "LOGRADO" : "\(o.progress)/\(o.target)").font(.caption.bold()).foregroundStyle(o.completed ? .green : .secondary)}
                    Text(o.detail).font(.caption).foregroundStyle(.secondary)
                    ProgressView(value:Double(min(o.progress,o.target)),total:Double(o.target)).tint(.yellow)
                    Text("Recompensa: \(o.reward) ◈").font(.caption2).foregroundStyle(.secondary)
                }.padding(12).background(.white.opacity(0.05),in:RoundedRectangle(cornerRadius:10))
            }
        }.padding(14)}
    }
}
