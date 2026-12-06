# Hand and Foot App Coding Rules

## SwiftUI Best Practices

### Avoid Inline Conditional Logic in Views
- **Do NOT** use inline ternary operators (`? :`) for conditional styling or values directly in view body code
- **DO** use computed properties or private state variables to manage conditional options
- This improves readability, maintainability, and makes the code easier to test

**Bad Example:**
```swift
.background(RoundedRectangle(...).fill(isDisabled ? Color.gray : Color.accentColor))
```

**Good Example:**
```swift
private var backgroundColor: Color {
    isDisabled ? Color.gray : Color.accentColor
}

.background(RoundedRectangle(...).fill(backgroundColor))
```

### Component Design
- Keep components focused and reusable
- Use computed properties for derived values
- Prefer explicit state management over inline conditionals





