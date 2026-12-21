import Foundation

let base = "https://cabinet.example.test:8443/agent-courriel"
let cabinet = Cabinet(base + "/mobile?vue=file")!
precondition(cabinet.base == base)
precondition(cabinet.initial.absoluteString == base + "/mobile?vue=file")
for route in Cabinet.routes { precondition(cabinet.allows(URL(string: base + route))) }
for path in ["/appareil-distant", "/connexion/appareil"] {
    let url = base + path + "?jeton=" + String(repeating: "A", count: 43)
    let link = Cabinet(url)!
    precondition(link.base == base)
    precondition(link.initial.absoluteString == url)
    precondition(link.allows(link.initial))
}
precondition(Cabinet("https://cabinet.test/")?.base == "https://cabinet.test")
for value in ["http://cabinet.test","file:///tmp","https://a@b.test","https://cabinet.test/#x",base+"?jeton=x",base+"/appareil-distant?jeton=x",base+"/../d",base+"//d"] {
    precondition(Cabinet(value) == nil)
}
for value in [base+"x",base+"/../autre",base+"/%2e%2e/autre",base.replacingOccurrences(of: ":8443",with: ""),base.replacingOccurrences(of: "https:",with: "http:"),base.replacingOccurrences(of: "cabinet.", with:"autre."),"mailto:test@example.test"] {
    precondition(!cabinet.allows(URL(string: value)))
}
print("OK 31 contrôles de navigation")
