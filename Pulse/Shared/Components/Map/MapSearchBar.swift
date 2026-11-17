//
//  MapSearchBar.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 17/7/26.
//

import SwiftUI

struct MapSearchBar: View {
    
    let destination: String
    let onTap: () -> Void

    
    var body: some View {
        VStack(spacing: 8) {
            
            if !destination.isEmpty {
                sourceField
                
                Divider()
            }
            Button(action: onTap) {
                destinationField
            }.foregroundStyle(.primary)
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(radius: 5)
        
    }
}

extension MapSearchBar {
    private var sourceField: some View {
        HStack(spacing: 16) {
            
            Image(systemName: "circle.fill")
                .foregroundStyle(Color.theme.primary)
            
            Text("Your current location")
                .foregroundStyle(.primary)
                .font(.body)
            
            Spacer()
        }
    }
    
    private var destinationField: some View {
        HStack(spacing: 16) {
            
            Image(systemName: destination.isEmpty ? "magnifyingglass" : "mappin.circle.fill")
                .foregroundStyle(destination.isEmpty ? Color.theme.primary : .red)
            
            Text(destination.isEmpty ? "Search your destination..." : destination)
                .foregroundStyle(destination.isEmpty ? .secondary : .primary)
                .font(.body)
            
            Spacer()
        }
    }
}


#Preview {
    MapSearchBar(
        destination: ""
    ) {
        //        router.push(.searchDestination)
    }
}
