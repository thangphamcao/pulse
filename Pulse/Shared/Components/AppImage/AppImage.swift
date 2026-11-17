import SwiftUI

struct AppImage: View {

    let source: AppImageSource

    var body: some View {
        
        switch source {
        case .asset(let name):
            Image(name)
                .resizable()
                .scaledToFit()
            
        case .system(let name):
            Image(systemName: name)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
            
        case .remote(let url):
            AsyncImage(url: URL(string: url)) { phase in
                switch phase {
                case .empty:
                    ProgressView()
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFit()
                case .failure:
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundStyle(.red)
                @unknown default:
                    EmptyView()
                }
            }
        }
      }
}
