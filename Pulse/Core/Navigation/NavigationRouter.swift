import SwiftUI

@MainActor
@Observable
final class NavigationRouter<Route: Hashable> {
    var path = NavigationPath()
    
    func setRoot(screen: Route) {
        path.removeLast(path.count)
        path.append(screen)
    }
    
    func navigate(screen: Route) {
        path.append(screen)
    }
    
    func goBack() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
    
    func popToRoot() {
        path = NavigationPath()
    }
    
    func goToLink(_ urlString: String) {
        guard let url = URL(string: urlString) else { return }
        UIApplication.shared.open(url)
    }
}
