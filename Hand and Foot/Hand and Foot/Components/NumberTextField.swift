//
//  NumberTextField.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI
import Combine
import UIKit

class KeypadManager: ObservableObject {
    @Published var isVisible: Bool = false
    @Published var textValue: String = "0"
    var onTextChange: ((String) -> Void)?
    var onDismiss: (() -> Void)?
}

// Custom UITextField wrapper that suppresses the keyboard
struct NoKeyboardTextField: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var onFocusChange: (Bool) -> Void
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.placeholder = placeholder
        textField.keyboardType = .numberPad
        textField.textAlignment = .right
        textField.font = .systemFont(ofSize: 20, weight: .semibold)
        
        // Create an empty input view to suppress the keyboard
        textField.inputView = UIView()
        
        textField.delegate = context.coordinator
        textField.addTarget(context.coordinator, action: #selector(Coordinator.textFieldDidChange(_:)), for: .editingChanged)
        
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: NoKeyboardTextField
        
        init(_ parent: NoKeyboardTextField) {
            self.parent = parent
        }
        
        func textFieldDidBeginEditing(_ textField: UITextField) {
            parent.onFocusChange(true)
        }
        
        func textFieldDidEndEditing(_ textField: UITextField) {
            parent.onFocusChange(false)
        }
        
        @objc func textFieldDidChange(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
    }
}

struct NumberTextField: View {
    var title: String
    var subtitle: String?
    @Binding var value: Int
    @State private var isFocused: Bool = false
    @State private var textValue: String = "0"
    @EnvironmentObject private var keypadManager: KeypadManager
    @Environment(\.theme) private var theme
    @Environment(\.currentGameIndex) private var currentGameIndex
    
    private var backgroundColor: Color {
        if let gameIndex = currentGameIndex {
            return Theme.gameColor(for: gameIndex)
        }
        return theme.cardBackgroundColor
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    formattedTitle(title)
                        .font(.headline)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                NoKeyboardTextField(
                    text: $textValue,
                    placeholder: "0",
                    onFocusChange: { focused in
                        isFocused = focused
                        if focused {
                            keypadManager.textValue = textValue
                            keypadManager.onTextChange = { newValue in
                                textValue = newValue
                                if let intValue = Int(newValue) {
                                    value = intValue
                                } else if newValue.isEmpty || newValue == "-" {
                                    value = 0
                                }
                            }
                            keypadManager.onDismiss = {
                                // Dismiss the text field by resigning first responder
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                keypadManager.isVisible = true
                            }
                        } else {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                keypadManager.isVisible = false
                            }
                        }
                    }
                )
                .frame(width: 120)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(theme.textFieldBackgroundColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(borderColor, lineWidth: 1)
                )
                    .onChange(of: keypadManager.textValue) { oldValue, newValue in
                        if isFocused && textValue != newValue {
                            textValue = newValue
                        }
                    }
                    .onChange(of: textValue) { oldValue, newValue in
                        if isFocused {
                            keypadManager.textValue = newValue
                        }
                        if let intValue = Int(newValue) {
                            value = intValue
                        } else if newValue.isEmpty || newValue == "-" {
                            value = 0
                        }
                    }
                    .onChange(of: value) { oldValue, newValue in
                        let newText = "\(newValue)"
                        if textValue != newText {
                            textValue = newText
                            if isFocused {
                                keypadManager.textValue = newText
                            }
                        }
                    }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(backgroundColor)
                .shadow(color: theme.shadowColor, radius: 4, x: 0, y: 2)
        )
        .onAppear {
            textValue = "\(value)"
        }
    }
    
    private var borderColor: Color {
        isFocused ? theme.textFieldFocusedBorderColor : theme.textFieldBorderColor
    }
    
    @ViewBuilder
    private func formattedTitle(_ text: String) -> some View {
        if text.contains("Red") {
            let redRange = text.range(of: "Red")!
            let before = String(text[..<redRange.lowerBound])
            let after = String(text[redRange.upperBound...])
            Text(before) +
            Text("♥️♦️ Red").foregroundColor(.red) +
            Text(after)
        } else if text.contains("Black") {
            let blackRange = text.range(of: "Black")!
            let before = String(text[..<blackRange.lowerBound])
            let after = String(text[blackRange.upperBound...])
            Text(before) +
            Text("♣️♠️ Black") +
            Text(after)
        } else {
            Text(text)
        }
    }
}

