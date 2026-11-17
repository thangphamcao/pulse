//
//  SearchView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 25/7/26.
//

import SwiftUI

struct SearchView: View {
    
    @Binding var text: String
    
    var placeholder: LocalizedStringKey = "Search"
    
    var icon: String = "magnifyingglass"
    
    var autocorrection: Bool = false
    
    var autocapitalization: TextInputAutocapitalization = .never
    
    var keyboardType: UIKeyboardType = .default
    
    var submitLabel: SubmitLabel = .search
    
    var onSubmit: (() -> Void)? = nil
    
    var body: some View {
        HStack(spacing: 12) {
            
            Image(systemName: icon)
                .foregroundStyle(Color.theme.primary)

            TextField(placeholder, text: $text)
                .font(.body)
                .keyboardType(keyboardType)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled(!autocorrection)
                .submitLabel(submitLabel)
                .onSubmit {
                    onSubmit?()
                }
            
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.theme.primary)
                }
            }
        }
        .padding(.horizontal)
        .frame(height: 52)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.theme.card)
        )
    }
}
