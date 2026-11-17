//
//  LookAroundScene.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 8/8/26.
//

import SwiftUI
import CoreLocation
import MapKit

struct LookAroundPreviewView: View {
    
    let item: MKMapItem
    
    @State var lookAroundScene: MKLookAroundScene?
    
    var body: some View {
        LookAroundPreview(initialScene: lookAroundScene)
            .overlay(alignment: .bottomTrailing){
                HStack {
                    Text("Test")
                }
            }
            .onAppear {
                getLookAroundScene()
            }
            .onChange(of: item) {
                getLookAroundScene()
            }
    }
}



extension LookAroundPreviewView {
    func getLookAroundScene() {
        lookAroundScene = nil
        Task {
            let request = MKLookAroundSceneRequest(mapItem: item)
            lookAroundScene = try? await request.scene
        }
    }
    
}

