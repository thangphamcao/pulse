import SwiftUI

struct SearchResultRow<Item>: View {
    
    let item: Item
    let showsDivider: Bool
    
    let title: (Item) -> String
    let subtitle: (Item) -> String
    
    var body: some View {
        VStack(spacing: 16) {
            
            HStack(spacing: 16) {
                
                Image(systemName: "mappin.and.ellipse")
                
                VStack(alignment: .leading) {
                    
                    Text(title(item))
                    
                    Text(subtitle(item))
                        .foregroundStyle(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "arrow.up.left")
            }
            
            if showsDivider {
                Divider()
                    .padding(.leading, 40)
            }
        }
    }
}
