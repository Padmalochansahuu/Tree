# Family Tree Design App 🌳

A powerful, cross-platform Family Tree application built with Flutter. This project demonstrates a complex, interactive UI built entirely using native Flutter state management (`setState`), focusing on performance, responsiveness, and ease of use.

## ✨ Key Features

### 🌳 Dynamic Tree Visualization
- **Interactive Canvas:** Smooth **Zoom & Pan** capabilities (`InteractiveViewer`) to navigate large family trees.
- **Smart Layout:** Custom recursive algorithm (`TreeLayoutHelper`) that automatically positions nodes and prevents overlaps.
- **Visual Connections:** Elegant custom-painted lines connecting parents, spouses, and children.

### 👨‍👩‍👧‍👦 Comprehensive Relationship Management
- **Complete Family Support:** Add **Parents, Children, Spouses, and Siblings** with ease.
- **Context-Aware Actions:** The "Add Relative" menu intelligently adapts based on the selected member (e.g., "Add Parent" is only available for the root).
- **Unlimited Generations:** The tree scales dynamically to support "N" number of generations.
- **Reciprocal Linking:** Automatically links spouses (Husband ↔ Wife) to ensure data consistency.

### 🎨 Modern & Responsive UI
- **Material 3 Design:** Clean, modern aesthetic with a polished color palette.
- **Optimized Member Cards:** Compact design (180x80) ensuring names are readable without cluttering the view.
- **Mobile-First Experience:**
  - **Screen Rotation:** Dedicated toggle for Portrait/Landscape modes on mobile devices.
  - **Onboarding:** User-friendly introduction guide for first-time users.
- **Web Support:** Fully optimized for web browsers.

### 💾 Data Persistence & Sharing
- **JSON Import/Export:** Save your tree structure to a JSON file and restore it on any device (Web & Mobile support).
- **Image Export:** Capture high-quality PNG screenshots of your entire family tree to share with others.

### 🔍 Smart Tools
- **Search & Highlight:** Instantly find family members by name with visual highlighting.
- **Safe Deletion:** Robust confirmation dialogs prevent accidental deletion of members and their descendants.

## 🛠️ Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Native `setState` (No external state management libraries used).
- **Key Packages:**
  - `file_saver` & `file_picker`: For cross-platform file import/export.
  - `screenshot`: For capturing the tree visualization.
  - `shared_preferences`: For persisting onboarding state.
  - `uuid`: For generating unique IDs.
  - `share_plus`: For sharing files on mobile.

## 🚀 Getting Started

1.  **Prerequisites:** Ensure you have Flutter installed on your machine.
2.  **Clone the Repository:**
    ```bash
    git clone <repository-url>
    cd tree
    ```
3.  **Install Dependencies:**
    ```bash
    flutter pub get
    ```
4.  **Run the App:**
    ```bash
    flutter run
    ```

## 📂 Project Structure

```
lib/
├── core/
│   ├── constants/      # App colors and static strings
│   └── theme/          # App theme configuration
├── data/
│   └── models/         # FamilyMember data model
├── presentation/
│   ├── screens/        # HomeScreen, OnboardingScreen, SplashScreen
│   └── widgets/        # MemberCard, TreeView, AddMemberDialog
├── utils/
│   └── tree_layout_helper.dart # Core logic for calculating tree node positions
└── main.dart           # Entry point
```

## 💡 Usage Guide

- **Adding Members:** Tap the **+** button on any member card to open the context menu. Select the relationship type (Spouse, Child, Sibling, etc.).
- **Editing:** Tap directly on a member's card to edit their details (Name, Gender, Relation) or delete them.
- **Navigation:** Use two fingers to pinch-zoom or drag to pan across the canvas.
- **Exporting:** Use the menu in the top-right corner to Export JSON (backup) or Export Image (share).
- **Rotation (Mobile):** Tap the rotation icon in the app bar to switch between Portrait and Landscape views.

---
Built with ❤️ using Flutter.
