# MockKit
 
Swift macro that generates random test data for your models.
 
Add `@Mockable` to a struct or an enum and get as many random objects as you need.
 
```swift
import MockKit
 
@Mockable
struct User {
    let id: UUID
    var name: String
    @MockValue(18...80) var age: Int
    @MockPhone(.ukraine) var phone: String
}
 
let user = User.mock() // one random user
let users = User.mocks(20) // 20 random users
```
 
## Features
 
- **`@Mockable`** for structs and enums - adds `mock()` and `mocks(_:)`.
- **Random values for every field**, including nested `@Mockable` types.
- **Enums** — picks random case and generates random associated value if it exists.
- **`@MockValue`** — pick a value from a range or a list.
- **`@MockCount`** — set how many items an array has.
- **`@MockCase`** — change first letter case of a string.
- **`@MockPhone`** — phone numbers for Ukraine, USA, Romania and France.
- **`@MockImage`** — gives links to the existing images in the resources.
- **Supported types:** `Int`, `Double`, `Float`, `CGFloat`, `Bool`, `String`, `Date`, `UUID`, `URL`, `Array`, `Set`, `Dictionary`, `Optional`.
## Requirements
 
- Swift 6.2 or later
- Xcode 26 or later
- iOS 13+ / macOS 12+
## Installation
 
### Xcode
 
1. **File → Add Package Dependencies…**
2. Paste the repository URL:
```
https://github.com/orturg/MockKit.git
```
3. Add the **MockKit** library to your target.
4. On the first build, Xcode asks to trust the macro — click **Trust & Enable**.
### Package.swift
 
```swift
dependencies: [
    .package(url: "link", from: "1.0.0")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: ["MockKit"]
    )
]
```
 
## Usage
 
### Basic
 
```swift
import MockKit
 
@Mockable
struct Product {
    let id: UUID
    var title: String
    var price: Double
    var inStock: Bool
    var tags: [String]
    var discount: Int?
}
 
let product = Product.mock()
let products = Product.mocks(50)
```
 
Generated values:
 
| Type | Value |
|---|---|
| `Int`, `Double`, `Float`, `CGFloat` | 0..`<`1000 |
| `Bool` | `true` or `false` |
| `String` | random capitalized word |
| `Date` | between 1970 and 2033 |
| `UUID` | new UUID |
| `URL` | `https://www.google.com` |
| `Optional` | `nil` or value |
| `Array` | 0...5 items |
| `Set` | 0...5 items |
| `Dictionary` | 1...5 pairs |
 
### Enums
 
```swift
@Mockable
enum Role {
    case admin, editor, viewer
}
 
@Mockable
enum Payment {
    case paid(amount: Double)
    case pending
}
 
Role.mock() // .editor
Payment.mock() // .paid(amount: 425.7)
```
 
### Nested models
 
Any `@Mockable` type can be used as a field of another one:
 
```swift
@Mockable
struct Team {
    var name: String
    var lead: User
    var members: [User]
    var role: Role
}
```
 
### `@MockValue` - closed range or list
 
```swift
@MockValue(18...80) var age: Int
@MockValue(0.0...5.0) var rating: Double
@MockValue(["Kyiv", "Lviv", "Odesa"]) var city: String
```
 
Optional field with `@MockValue` is never `nil`.
 
### `@MockCount` — number of items
 
```swift
@MockCount(10...20) var messages: [String]
@MockCount(3...3) var photos: [URL]
@MockCount(1...4) @MockValue(["Admin", "Editor", "Viewer"]) var role: [String]
```
 
Works only with arrays.
 
### `@MockCase` - letter case
 
```swift
@MockCase(.uppercased) var code: String // "QWERTZ"
@MockCase(.lowercased) var login: String // "dshjbcdbhjsu"
@MockCase(.capitalized) @MockValue(["kyiv", "lviv"]) var city: String // "Kyiv"
```
 
Works only with `String` and `String?`.
 
### `@MockPhone` — phone numbers
 
```swift
@MockPhone(.ukraine) var phone: String // "+380482915736"
@MockPhone(.usa) var usPhone: String // "+14150392718"
@MockPhone(.romania) var workPhone: String? // "+40739104582" or nil
@MockPhone(.france) var frenchPhone: String // "+33612904857"
```
 
Works only with `String` and `String?`. Can't be combined with `@MockCase` or `@MockValue`.

### `@MockImage` — photos

```swift
@MockImage var avatar: URL // always a photo
@MockImage var cover: URL? // a photo or nil
@MockCount(3...6) @MockImage var gallery: [URL] // 3–6 photos
```

Returns links to the images from resources
 
## Limitations
 
- Works only with structs and enums.
- Struct must have default initializer or the same initializer written by your own. Or put your own initializers in the extension.
- `static`, computed, `let` fields with a value (`let version = 1`) are skipped.
- Data is different every time.
