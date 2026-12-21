import Foundation

struct Cabinet {
    static let routes = ["/mobile?vue=file", "/dossiers", "/courriels", "/echeances", "/aujourdhui", "/assistant", "/mes-taches"]
    let base: String
    let host: String
    let port: Int
    let prefix: String
    let initial: URL

    init?(_ raw: String) {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard s.count <= 600, !s.contains("%"), !s.contains("\\"),
              let c = URLComponents(string: s), c.scheme?.lowercased() == "https",
              let h = c.host?.lowercased(), c.user == nil, c.password == nil, c.fragment == nil,
              h.range(of: "^[a-z0-9][a-z0-9.-]*[a-z0-9]$", options: .regularExpression) != nil,
              !h.contains(".."), (1...65535).contains(c.port ?? 443) else { return nil }
        var p = c.path
        if p.hasSuffix("/") { p.removeLast() }
        guard p.range(of: "^(/[A-Za-z0-9_~-][A-Za-z0-9_.~-]*)*$", options: .regularExpression) != nil else { return nil }
        let origin = "https://" + h + ((c.port ?? 443) == 443 ? "" : ":\(c.port!)")
        var suffix = Self.routes[0]
        if let route = ["/connexion/appareil", "/appareil-distant"].first(where: { p.hasSuffix($0) }) {
            guard let query = c.percentEncodedQuery,
                  query.range(of: "^jeton=[A-Za-z0-9_-]{43}$", options: .regularExpression) != nil else { return nil }
            p.removeLast(route.count)
            suffix = route + "?" + query
        } else {
            guard c.query == nil || (p.hasSuffix("/mobile") && c.query == "vue=file") else { return nil }
            if let route = ["/mobile", "/connexion", "/aujourdhui"].first(where: { p.hasSuffix($0) }) {
                p.removeLast(route.count)
            }
        }
        guard let target = URL(string: origin + p + suffix) else { return nil }
        base = origin + p
        host = h
        port = c.port ?? 443
        prefix = p
        initial = target
    }

    func allows(_ target: URL?) -> Bool {
        guard let target, let c = URLComponents(url: target, resolvingAgainstBaseURL: false),
              c.scheme?.lowercased() == "https", c.host?.lowercased() == host,
              (c.port ?? 443) == port, c.user == nil, c.password == nil else { return false }
        let path = c.path
        guard !path.contains("\\"), !path.contains("//"), !path.split(separator: "/").contains(where: { $0 == "." || $0 == ".." }) else { return false }
        return path == prefix || path.hasPrefix(prefix + "/")
    }
}
