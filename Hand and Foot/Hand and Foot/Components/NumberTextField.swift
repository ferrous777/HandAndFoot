//
//  NumberTextField.swift
//  Hand and Foot
//
//  Created by ChatGPT on 12/2/25.
//

import SwiftUI
import UIKit

/// Shared state for the on-screen number keypad that replaces the system keyboard.
@Observable
final class KeypadManager {
    var isVisible: Bool = false
    var textValue: String = "0"
    /// The field the keypad is currently typing into, so a field losing focus
    /// can never hide a keypad that another field has just opened.
    @ObservationIgnored var activeFieldID: UUID?
    @ObservationIgnored var onTextChange: ((String) -> Void)?
    @ObservationIgnored var onDismiss: (() -> Void)?
}

/// A text field whose padding is part of its own touch area, so a tap anywhere
/// in the visible box gives it focus.
final class PaddedTextField: UITextField {
    static let inset = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)

    override func textRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: Self.inset)
    }

    override func editingRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: Self.inset)
    }

    override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        bounds.inset(by: Self.inset)
    }

    /// Called whenever the field takes focus, however that came about.
    var onBecameFirstResponder: (() -> Void)?

    @discardableResult
    override func becomeFirstResponder() -> Bool {
        let became = super.becomeFirstResponder()
        if became {
            onBecameFirstResponder?()
        }
        return became
    }

    override var intrinsicContentSize: CGSize {
        var size = super.intrinsicContentSize
        size.height = max(44, size.height + Self.inset.top + Self.inset.bottom)
        return size
    }
}

// Custom UITextField wrapper that suppresses the system keyboard; the app shows its own keypad.
struct NoKeyboardTextField: UIViewRepresentable {
    @Binding var text: String
    var placeholder: String
    var onFocusChange: (Bool) -> Void

    func makeUIView(context: Context) -> PaddedTextField {
        let textField = PaddedTextField()
        textField.placeholder = placeholder
        textField.keyboardType = .numberPad
        textField.textAlignment = .right
        textField.font = .systemFont(ofSize: 20, weight: .semibold)
        textField.setContentHuggingPriority(.defaultLow, for: .horizontal)

        // An empty input view suppresses the system keyboard, and clearing the
        // assistant bar keeps the iPad shortcuts strip from appearing instead.
        textField.inputView = UIView()
        textField.inputAssistantItem.leadingBarButtonGroups = []
        textField.inputAssistantItem.trailingBarButtonGroups = []

        textField.delegate = context.coordinator
        textField.addTarget(context.coordinator, action: #selector(Coordinator.textFieldDidChange(_:)), for: .editingChanged)
        // A touch on a field that already has focus sends no "began editing" event,
        // so report focus again on every touch to bring the keypad back.
        textField.addTarget(context.coordinator, action: #selector(Coordinator.textFieldTouched(_:)), for: [.touchDown, .touchUpInside])
        // Text selection gestures can swallow the control events when the tap lands on
        // the existing value, so a tap recognizer that runs alongside them reports it too.
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.textFieldTapped(_:)))
        tap.cancelsTouchesInView = false
        tap.delegate = context.coordinator
        textField.addGestureRecognizer(tap)
        let coordinator = context.coordinator
        textField.onBecameFirstResponder = { [weak coordinator] in
            coordinator?.parent.onFocusChange(true)
        }

        return textField
    }

    func updateUIView(_ uiView: PaddedTextField, context: Context) {
        // Keep the coordinator pointing at the current view value so its callbacks are never stale.
        context.coordinator.parent = self
        if uiView.text != text {
            uiView.text = text
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    final class Coordinator: NSObject, UITextFieldDelegate, UIGestureRecognizerDelegate {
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

        @objc func textFieldTouched(_ textField: UITextField) {
            if textField.isFirstResponder {
                parent.onFocusChange(true)
            }
        }

        @objc func textFieldTapped(_ recognizer: UITapGestureRecognizer) {
            guard recognizer.state == .ended, let textField = recognizer.view as? UITextField else { return }
            if textField.isFirstResponder {
                parent.onFocusChange(true)
            } else {
                textField.becomeFirstResponder()
            }
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }
    }
}

struct NumberTextField: View {
    var title: String
    var subtitle: String?
    @Binding var value: Int
    @State private var isFocused: Bool = false
    @State private var textValue: String = "0"
    @State private var fieldID = UUID()
    @Environment(KeypadManager.self) private var keypadManager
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
                            keypadManager.activeFieldID = fieldID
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
                        } else if keypadManager.activeFieldID == fieldID {
                            keypadManager.activeFieldID = nil
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                keypadManager.isVisible = false
                            }
                        }
                    }
                )
                .frame(width: 144)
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

